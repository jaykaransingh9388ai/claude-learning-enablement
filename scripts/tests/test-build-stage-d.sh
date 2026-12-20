#!/usr/bin/env bash
# Claude Learning Hub: tests for the stage-d, stage-d-rollback, stage-d-tests and stage-d-verify actions of
# scripts/build-dev-sql.sh (the last two added by T-1).
# File-level tests only: NO database is started or contacted. They prove how the files are assembled
# (byte for byte), not what PostgreSQL or Supabase would do with them.
# It works on a temporary copy of the working tree, so the real dev-run/ folder is never touched.
# Usage: scripts/tests/test-build-stage-d.sh        Exit 0 only if every case passes.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; src_root="$(cd "$here/../.." && pwd)"
REF="efvgqmkjscwwmosathan"; PROD="mxnwudtbfzytphxkcsvv"
work="$(mktemp -d)"; trap 'rm -rf -- "$work"' EXIT
pass=0; fail=0
ok()  { pass=$((pass + 1)); echo "PASS  $1"; }
bad() { fail=$((fail + 1)); echo "FAIL  $1"; }
check() { local name="$1"; shift; if "$@"; then ok "$name"; else bad "$name"; fi; }

# A copy of the working tree (with its .git, so the header's source commit is the same), without dev-run.
copy() { local dst="$1"; mkdir -p "$dst"; (cd "$src_root" && tar --exclude=./dev-run --exclude=./node_modules -cf - .) | (cd "$dst" && tar -xf -); }
R="$work/repo"; copy "$R"
B="$R/scripts/build-dev-sql.sh"
SD="$R/supabase/stage-d"; MIG="$R/supabase/migrations/202612110001_phase2_security_hardening.sql"
RB="$R/supabase/rollback/202612110001_phase2_security_hardening_down.sql"
RS="$R/supabase/dev/02_restrict_initial_schema_privileges.sql"
GUARD_SRC="$R/supabase/dev/01_assert_development_project.sql"

# Independent re-implementation of the composition (python), used to check the builder byte for byte.
expect() { # expect <action> <opt1> <opt2> <header-file> -> expected file on stdout
  python3 -I - "$@" "$R" "$REF" <<'PY'
import sys, re, pathlib
action, o1, o2, header_file, root, ref = sys.argv[1:7]
R = pathlib.Path(root); sd = R / 'supabase/stage-d'
rd = lambda p: pathlib.Path(p).read_text()
guard = rd(R / 'supabase/dev/01_assert_development_project.sql').replace('REPLACE_WITH_DEV_PROJECT_REF', ref)
guard = guard.rstrip('\n')  # $(...) in bash drops trailing newlines
header = rd(header_file).rstrip('\n')
def strip_txn(text):
    lines = text.split('\n')
    if lines and lines[-1] == '': lines = lines[:-1]
    b = [i for i, l in enumerate(lines) if re.fullmatch(r'begin;\s*', l)]
    c = [i for i, l in enumerate(lines) if re.fullmatch(r'commit;\s*', l)]
    assert len(b) == 1 and len(c) == 1 and b[0] < c[0]
    assert all(not l.strip() for l in lines[c[0] + 1:])
    keep = lines[:b[0]] + lines[b[0] + 1:c[0]]
    return '\n'.join(keep) + '\n'
if action == 'stage-d':
    parts = [sd / '10_preflight_stage_c_state.sql', R / 'supabase/migrations/202612110001_phase2_security_hardening.sql',
             sd / '20_restrict_future_object_defaults.sql',
             sd / ('21_opt1_yes_apply.sql' if o1 == 'yes' else '21_opt1_no.sql')]
    if o2 == 'yes': parts.append(sd / '22_opt2_yes_apply.sql')
    parts.append(sd / '30_postcheck_stage_d_state.sql')
    if o1 == 'yes': parts.append(sd / '41_assert_opt1_applied.sql')
    parts.append(sd / ('42_assert_opt2_applied.sql' if o2 == 'yes' else '42_assert_opt2_declined.sql'))
else:
    parts = [sd / '30_postcheck_stage_d_state.sql', sd / '50_rollback_refuse_if_data.sql']
    if o1 == 'yes': parts.append(sd / '41_assert_opt1_applied.sql')
    parts.append(sd / ('42_assert_opt2_applied.sql' if o2 == 'yes' else '42_assert_opt2_declined.sql'))
    parts.append('BODY')
    parts.append(R / 'supabase/dev/02_restrict_initial_schema_privileges.sql')
    parts.append(sd / '52_rollback_restore_c3_function_privileges.sql')
    if o2 == 'yes': parts.append(sd / '53_rollback_reset_opt2.sql')
    parts += [sd / '10_preflight_stage_c_state.sql', sd / '54_assert_future_defaults_restricted.sql']
    if o1 == 'yes': parts.append(sd / '41_assert_opt1_applied.sql')
texts = [strip_txn(rd(R / 'supabase/rollback/202612110001_phase2_security_hardening_down.sql')) if p == 'BODY' else rd(p) for p in parts]
sys.stdout.write(header + '\n\nbegin;\n\n' + guard + '\n\n' + '\n\n'.join(texts) + '\n\ncommit;\n')
PY
}

build() { (cd "$R" && "$B" "$@") >"$work/out.txt" 2>"$work/err.txt"; echo $?; }
file_for() { echo "$R/dev-run/$1-opt1$2-opt2$3-$REF.sql"; }

echo "== 1. Build all four option combinations, migration and rollback"
for a in stage-d stage-d-rollback; do for o1 in yes no; do for o2 in yes no; do
  rc="$(build "$a" "$REF" "--opt1=$o1" "--opt2=$o2")"
  check "$a opt1=$o1 opt2=$o2 builds (exit 0)" test "$rc" = 0
  f="$(file_for "$a" "$o1" "$o2")"
  # Header = the first comment lines up to the first blank line.
  awk 'NF == 0 { exit } { print }' "$f" > "$work/hdr"
  expect "$a" "$o1" "$o2" "$work/hdr" > "$work/exp.sql"
  check "$a opt1=$o1 opt2=$o2 is byte-identical to the independent composition" cmp -s "$f" "$work/exp.sql"
  check "$a opt1=$o1 opt2=$o2 header names the action and both options" \
    grep -q -F -- "scripts/build-dev-sql.sh $a --opt1=$o1 --opt2=$o2 for DEVELOPMENT project $REF" "$f"
  check "$a opt1=$o1 opt2=$o2 has exactly one 'begin;' and one 'commit;'" \
    test "$(grep -c -E '^begin;[[:space:]]*$' "$f")$(grep -c -E '^commit;[[:space:]]*$' "$f")" = 11
  check "$a opt1=$o1 opt2=$o2 ends with 'commit;'" test "$(tail -n 1 "$f")" = "commit;"
  check "$a opt1=$o1 opt2=$o2 has no 'rollback;' line and no placeholder" \
    bash -c "! grep -q -E '^rollback;' '$f' && ! grep -q REPLACE_WITH '$f'"
  check "$a opt1=$o1 opt2=$o2 guard comes right after 'begin;' with this reference" \
    bash -c "awk 'f { print; exit } /^begin;\$/ { getline; f=1 }' '$f' | grep -q . && grep -q \"v_expected_ref constant text := '$REF'\" '$f' || grep -q '$REF' '$f'"
  check "$a opt1=$o1 opt2=$o2 contains no CASCADE in DROP/TRUNCATE/REVOKE" \
    bash -c "! grep -v -E '^[[:space:]]*--' '$f' | tr '\n' ' ' | grep -q -i -E '(drop|truncate|revoke)[^;]*[[:space:]]cascade([[:space:];]|\$)'"
done; done; done

contains() { python3 -I -c 'import sys; sys.exit(0 if open(sys.argv[2]).read() in open(sys.argv[1]).read() else 1)' "$1" "$2"; }
lacks_text() { ! grep -q -F -- "$2" "$1"; }

echo "== 2. Unchanged sources are included verbatim"
for o1 in yes no; do for o2 in yes no; do
  f="$(file_for stage-d $o1 $o2)"; g="$(file_for stage-d-rollback $o1 $o2)"
  check "stage-d $o1/$o2 contains the Phase 2 migration unchanged" contains "$f" "$MIG"
  check "stage-d $o1/$o2 contains the Stage C state check" contains "$f" "$SD/10_preflight_stage_c_state.sql"
  check "stage-d $o1/$o2: Stage C state check comes before Phase 2, defaults after" \
    python3 -I -c 'import sys; t=open(sys.argv[1]).read(); a=t.index(open(sys.argv[2]).read()); b=t.index(open(sys.argv[3]).read()); c=t.index(open(sys.argv[4]).read()); sys.exit(0 if a<b<c else 1)' \
    "$f" "$SD/10_preflight_stage_c_state.sql" "$MIG" "$SD/20_restrict_future_object_defaults.sql"
  check "rollback $o1/$o2 contains the dev/02 restriction unchanged" contains "$g" "$RS"
  check "rollback $o1/$o2 contains the rollback body (everything but begin;/commit;) unchanged" \
    bash -c "grep -v -E '^(begin|commit);[[:space:]]*\$' '$RB' > '$work/rbbody' && python3 -I -c 'import sys; sys.exit(0 if open(sys.argv[2]).read().rstrip(\"\\n\") in open(sys.argv[1]).read() else 1)' '$g' '$work/rbbody'"
  check "rollback $o1/$o2: Stage D check, then data check, then body, then restriction, then Stage C check" \
    python3 -I -c 'import sys; t=open(sys.argv[1]).read(); idx=[t.index(open(p).read()) for p in sys.argv[2:5]] + [t.index("-- 0. Report what this rollback will discard"), t.index(open(sys.argv[5]).read()), t.rindex(open(sys.argv[6]).read())]; sys.exit(0 if idx[0]<idx[1]<idx[3]<idx[4]<idx[5] and idx[2]<idx[3] else 1)' \
    "$g" "$SD/30_postcheck_stage_d_state.sql" "$SD/50_rollback_refuse_if_data.sql" "$SD/42_assert_opt2_$([[ $o2 == yes ]] && echo applied || echo declined).sql" "$RS" "$SD/10_preflight_stage_c_state.sql"
done; done

echo "== 3. Options are applied and checked only when approved"
OPT1_STMT="alter default privileges for role postgres revoke execute on functions from public;"
OPT2_STMT="alter function public.set_updated_at() set search_path = '';"
for o2 in yes no; do
  check "opt1=yes/opt2=$o2: role-wide statement and its check present" \
    bash -c "grep -q -F -- \"$OPT1_STMT\" '$(file_for stage-d yes $o2)' && grep -q 'STOP (D-OPT-1 check)' '$(file_for stage-d yes $o2)'"
  check "opt1=no/opt2=$o2: no role-wide statement and no D-OPT-1 assertion" \
    bash -c "! grep -q -F -- \"$OPT1_STMT\" '$(file_for stage-d no $o2)' && ! grep -q 'D-OPT-1 check' '$(file_for stage-d no $o2)' && ! grep -q 'defaclnamespace = 0' '$(file_for stage-d no $o2)'"
  check "rollback opt1=no/opt2=$o2: no D-OPT-1 assertion" lacks_text "$(file_for stage-d-rollback no $o2)" "D-OPT-1 check"
  check "rollback opt1=yes/opt2=$o2: D-OPT-1 checked before and after (2 times)" \
    test "$(grep -c 'STOP (D-OPT-1 check)' "$(file_for stage-d-rollback yes $o2)")" = 2
done
for o1 in yes no; do
  check "opt2=yes/opt1=$o1: pin statement and 'applied' check, no 'declined' check" \
    bash -c "grep -q -F -- \"$OPT2_STMT\" '$(file_for stage-d $o1 yes)' && grep -q 'STOP (D-OPT-2 check)' '$(file_for stage-d $o1 yes)' && ! grep -q 'D-OPT-2 declined check' '$(file_for stage-d $o1 yes)'"
  check "opt2=no/opt1=$o1: no pin statement, 'declined' check present" \
    bash -c "! grep -q -F -- \"$OPT2_STMT\" '$(file_for stage-d $o1 no)' && grep -q 'D-OPT-2 declined check' '$(file_for stage-d $o1 no)' && ! grep -q 'STOP (D-OPT-2 check)' '$(file_for stage-d $o1 no)'"
  check "rollback opt2=yes/opt1=$o1: resets search_path" grep -q -F "alter function public.set_updated_at() reset search_path;" "$(file_for stage-d-rollback $o1 yes)"
  check "rollback opt2=no/opt1=$o1: does not touch set_updated_at search_path" lacks_text "$(file_for stage-d-rollback $o1 no)" "reset search_path"
done
for f in "$R"/dev-run/stage-d-opt1*; do
  check "$(basename "$f"): mandatory future-object defaults present" \
    grep -q -F "alter default privileges for role postgres in schema public revoke all on tables from anon, authenticated;" "$f"
  check "$(basename "$f"): no statement re-grants future-object defaults" \
    bash -c "! grep -v -E '^[[:space:]]*--' '$f' | grep -q -i -E 'alter default privileges.*grant'"
done
for f in "$R"/dev-run/stage-d-rollback-opt1*; do
  check "$(basename "$f"): no alter default privileges at all (defaults preserved)" \
    bash -c "! grep -v -E '^[[:space:]]*--' '$f' | grep -q -i 'alter default privileges'"
done

echo "== 4. Refusals"
rc="$(build stage-d "$PROD" --opt1=yes --opt2=yes)"; check "production reference refused (exit 3)" test "$rc" = 3
rc="$(build stage-d-rollback "$PROD" --opt1=no --opt2=no)"; check "production reference refused for rollback (exit 3)" test "$rc" = 3
rc="$(build stage-d "$REF")"; check "stage-d without options refused (exit 2)" test "$rc" = 2
rc="$(build stage-d "$REF" --opt1=yes)"; check "stage-d with one option refused (exit 2)" test "$rc" = 2
rc="$(build stage-d "$REF" --opt1=yes --opt1=no)"; check "duplicate option refused (exit 2)" test "$rc" = 2
rc="$(build stage-d "$REF" --opt1=maybe --opt2=no)"; check "bad option value refused (exit 2)" test "$rc" = 2
rc="$(build stage-d "$REF" --opt1=yes --opt2=no --opt3=no)"; check "extra option refused (exit 2)" test "$rc" = 2
rc="$(build stage-d "$REF" --opt2=yes --opt1=yes)"; check "same build refused when it already exists, options in any order (exit 5)" test "$rc" = 5
rc="$(build phase2 "$REF" --opt1=yes --opt2=yes)"; check "options on another action refused (exit 2)" test "$rc" = 2
before="$(sha256sum "$(file_for stage-d no no)")"
rc="$(build stage-d "$REF" --opt1=no --opt2=no)"
check "existing file never overwritten (exit 5, unchanged)" bash -c "test '$rc' = 5 && test \"\$(sha256sum '$(file_for stage-d no no)')\" = '$before'"
check "no temporary files left behind" bash -c "! ls -A '$R/dev-run' | grep -q '^\\.'"

echo "== 5. Fail-closed source checks (on doctored copies)"
D="$work/doctored"
doctor() { rm -rf "$D"; copy "$D"; }
doctor; printf 'begin;\n' >> "$D/supabase/rollback/202612110001_phase2_security_hardening_down.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-rollback "$REF" --opt1=no --opt2=no) >/dev/null 2>&1; echo $?)"
check "rollback source with a second 'begin;' refused (exit 4)" test "$rc" = 4
doctor; printf 'select 1;\n' >> "$D/supabase/rollback/202612110001_phase2_security_hardening_down.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-rollback "$REF" --opt1=no --opt2=no) >/dev/null 2>&1; echo $?)"
check "rollback source with a statement after 'commit;' refused (exit 4)" test "$rc" = 4
doctor; printf 'commit;\n' >> "$D/supabase/stage-d/20_restrict_future_object_defaults.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d "$REF" --opt1=no --opt2=no) >/dev/null 2>&1; echo $?)"
check "a part with its own 'commit;' refused (exit 4)" test "$rc" = 4
doctor; printf 'drop table public.courses\n  cascade;\n' >> "$D/supabase/stage-d/20_restrict_future_object_defaults.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d "$REF" --opt1=no --opt2=no) >/dev/null 2>&1; echo $?)"
check "CASCADE anywhere in a DROP refused (exit 4)" test "$rc" = 4
doctor; rm "$D/supabase/stage-d/41_assert_opt1_applied.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d "$REF" --opt1=yes --opt2=no) >/dev/null 2>&1; echo $?)"
check "missing part refused (exit 4)" test "$rc" = 4
check "nothing written after any refusal" bash -c "! ls '$D/dev-run' 2>/dev/null | grep -q ."

BASE="8c68b86f8cf2"  # the v4.4 sources commit (register STAGE_D_HASH_REGISTER_V4_4.md)
echo "== 6. Existing actions are unchanged: byte-identical output to the v4.4 builder (commit $BASE)"
# T-1 must not change any file the builder already produced. The old builder is taken from the pinned v4.4
# sources commit (not HEAD, which after T-1 holds the new builder). Line 1 names the source commit (and
# '+uncommitted' when the working tree differs from HEAD), which legitimately differs between the two
# trees, so it is compared with only that "(sources: ...)" field removed; every other byte is compared as is.
O="$work/old"; copy "$O"; git -C "$src_root" show "$BASE:scripts/build-dev-sql.sh" > "$O/scripts/build-dev-sql.sh"
check "old builder taken from $BASE has the v4.4 register hash" \
  test "$(sha256sum < "$O/scripts/build-dev-sql.sh" | cut -d' ' -f1)" = "fd1fc2d3becd4bf7f6688c50283052bf6b21214e28ad3b184e166ec38abd29a4"
nosrc() { head -n 1 "$1" | sed -E 's/ \(sources: commit [0-9a-f]{12}(\+uncommitted)?\)\.$//'; }
same_as_old() { # same_as_old <name-in-dev-run> <label>
  check "$2: lines 2+ identical to the v4.4 builder's" cmp -s <(tail -n +2 "$O/dev-run/$1") <(tail -n +2 "$R/dev-run/$1")
  check "$2: line 1 identical apart from the source-commit field" cmp -s <(nosrc "$O/dev-run/$1") <(nosrc "$R/dev-run/$1")
}
for a in mark check initial-schema initial-schema-down phase2 tests rollback; do
  (cd "$O" && scripts/build-dev-sql.sh "$a" "$REF") >/dev/null 2>&1
  (cd "$R" && "$B" "$a" "$REF") >/dev/null 2>&1
  same_as_old "$a-$REF.sql" "$a"
done
for a in stage-d stage-d-rollback; do for o1 in yes no; do for o2 in yes no; do
  (cd "$O" && scripts/build-dev-sql.sh "$a" "$REF" "--opt1=$o1" "--opt2=$o2") >/dev/null 2>&1
  n="$(basename "$(file_for "$a" "$o1" "$o2")")"
  same_as_old "$n" "$a opt1=$o1 opt2=$o2"
  check "$a opt1=$o1 opt2=$o2: lines 2+ identical to the committed v4.4 generated file" \
    cmp -s <(tail -n +2 "$R/supabase/stage-d/generated/$n") <(tail -n +2 "$R/dev-run/$n")
  check "$a opt1=$o1 opt2=$o2: committed v4.4 generated file line 1 names sources commit $BASE" \
    grep -q -F "(sources: commit $BASE)." <(head -n 1 "$R/supabase/stage-d/generated/$n")
done; done; done
check "the v4.4 builder knows neither new action" \
  bash -c "! grep -q -E 'stage-d-(tests|verify)' '$O/scripts/build-dev-sql.sh'"

echo "== 7. stage-d-tests (T-1): the role tests, guarded, ending in ROLLBACK"
TS="$R/supabase/tests/stage_d_role_tests.sql"
TF="$R/dev-run/stage-d-tests-$REF.sql"
rc="$(build stage-d-tests "$REF")"; check "stage-d-tests builds (exit 0)" test "$rc" = 0
awk 'NF == 0 { exit } { print }' "$TF" > "$work/thdr"
python3 -I - "$TS" "$GUARD_SRC" "$REF" "$work/thdr" > "$work/texp.sql" <<'PY2'
import sys, re
ts, gs, ref, hf = sys.argv[1:5]
text = open(ts).read(); guard = open(gs).read().replace('REPLACE_WITH_DEV_PROJECT_REF', ref).rstrip('\n')
header = open(hf).read().rstrip('\n')
lines = text.split('\n')
i = next(k for k, l in enumerate(lines) if re.fullmatch(r'begin;\s*', l))
pre = '\n'.join(lines[:i + 1]) + '\n'; post = '\n'.join(lines[i + 1:])
sys.stdout.write(header + '\n\n' + pre + '\n' + guard + '\n\n' + post)
PY2
check "stage-d-tests is byte-identical to the independent composition" cmp -s "$TF" "$work/texp.sql"
check "stage-d-tests header names the action and the reference" \
  grep -q -F -- "scripts/build-dev-sql.sh stage-d-tests for DEVELOPMENT project $REF (sources: " "$TF"
check "stage-d-tests header says it ends in ROLLBACK" grep -q -F "The tests end in ROLLBACK: nothing is kept." "$TF"
check "stage-d-tests: exactly one 'begin;', one 'rollback;', no 'commit;' line" \
  test "$(grep -c -E '^begin;[[:space:]]*$' "$TF")$(grep -c -E '^rollback;[[:space:]]*$' "$TF")$(grep -c -i -E '^[[:space:]]*commit[[:space:]]*;' "$TF")" = 110
check "stage-d-tests: last non-blank line is 'rollback;'" test "$(grep -v -E '^[[:space:]]*$' "$TF" | tail -n 1)" = "rollback;"
check "stage-d-tests: the guard is the first thing after 'begin;'" \
  bash -c "awk '/^begin;\$/ { getline; getline; print; exit }' '$TF' | grep -q -F -- \"\$(head -n 1 '$GUARD_SRC')\""
check "stage-d-tests: guard carries this reference, no placeholder" \
  bash -c "grep -q -F \"'$REF'\" '$TF' && ! grep -q REPLACE_WITH '$TF'"
check "stage-d-tests: the role tests after 'begin;' are included verbatim" \
  bash -c "sed '1,/^begin;\$/d' '$TS' > '$work/tbody' && python3 -I -c 'import sys; sys.exit(0 if open(sys.argv[2]).read() in open(sys.argv[1]).read() else 1)' '$TF' '$work/tbody'"
check "stage-d-tests: the role tests' own header comment is kept (before 'begin;')" \
  bash -c "sed -n '1,/^begin;\$/p' '$TS' > '$work/tpre' && python3 -I -c 'import sys; sys.exit(0 if open(sys.argv[2]).read() in open(sys.argv[1]).read() else 1)' '$TF' '$work/tpre'"
check "stage-d-tests: the source test file is unchanged (register hash)" \
  test "$(sha256sum < "$TS" | cut -d' ' -f1)" = "314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2"
rc="$(build stage-d-tests "$PROD")"; check "stage-d-tests: production reference refused (exit 3)" test "$rc" = 3
rc="$(build stage-d-tests "$REF" --opt1=yes --opt2=yes)"; check "stage-d-tests: options refused (exit 2)" test "$rc" = 2
rc="$(build stage-d-tests "$REF" --opt1=yes)"; check "stage-d-tests: a single option refused (exit 2)" test "$rc" = 2
before="$(sha256sum "$TF")"; rc="$(build stage-d-tests "$REF")"
check "stage-d-tests: existing file never overwritten (exit 5, unchanged)" bash -c "test '$rc' = 5 && test \"\$(sha256sum '$TF')\" = '$before'"
tdoc() { # tdoc <label> <python-edit>: doctor the test file in a fresh copy and expect exit 4, nothing written
  doctor; python3 -I -c "import sys; p=sys.argv[1]; t=open(p).read(); exec(sys.argv[2]); open(p,'w').write(t)" "$D/supabase/tests/stage_d_role_tests.sql" "$2"
  rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-tests "$REF") >/dev/null 2>&1; echo $?)"
  check "stage-d-tests refused when $1 (exit 4, nothing written)" bash -c "test '$rc' = 4 && ! ls '$D/dev-run' 2>/dev/null | grep -q ."
}
tdoc "the test file has a 'commit;' line" "t = t + 'commit;\n'"
tdoc "the final 'rollback;' is replaced by 'commit;'" "t = t[:t.rindex('rollback;')] + 'commit;\n'"
tdoc "a statement follows the final 'rollback;'" "t = t + 'select 1;\n'"
tdoc "the test file has a second 'begin;'" "t = t.replace('\nrollback;\n', '\nbegin;\nrollback;\n')"
tdoc "the test file has no 'begin;' line" "t = t.replace('\nbegin;\n', '\n')"
tdoc "the test file has 'start transaction;'" "t = t + 'start transaction;\n'"
doctor; rm "$D/supabase/tests/stage_d_role_tests.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-tests "$REF") >/dev/null 2>&1; echo $?)"
check "stage-d-tests refused when the test file is missing (non-zero, nothing written)" bash -c "test '$rc' != 0 && ! ls '$D/dev-run' 2>/dev/null | grep -q ."

echo "== 8. stage-d-verify (T-1): read-only Stage D checks, ending in ROLLBACK"
vfile() { echo "$R/dev-run/stage-d-verify-opt1$1-opt2$2-$REF.sql"; }
for o1 in yes no; do for o2 in yes no; do
  rc="$(build stage-d-verify "$REF" "--opt1=$o1" "--opt2=$o2")"
  check "stage-d-verify opt1=$o1 opt2=$o2 builds (exit 0)" test "$rc" = 0
  f="$(vfile "$o1" "$o2")"
  awk 'NF == 0 { exit } { print }' "$f" > "$work/vhdr"
  python3 -I - "$SD" "$GUARD_SRC" "$REF" "$work/vhdr" "$o1" "$o2" > "$work/vexp.sql" <<'PY3'
import sys, pathlib
sd, gs, ref, hf, o1, o2 = sys.argv[1:7]; sd = pathlib.Path(sd)
guard = open(gs).read().replace('REPLACE_WITH_DEV_PROJECT_REF', ref).rstrip('\n')
header = open(hf).read().rstrip('\n')
parts = [sd / '30_postcheck_stage_d_state.sql']
if o1 == 'yes': parts.append(sd / '41_assert_opt1_applied.sql')
parts.append(sd / ('42_assert_opt2_applied.sql' if o2 == 'yes' else '42_assert_opt2_declined.sql'))
sys.stdout.write(header + '\n\nbegin;\n\n' + guard + '\n\n' + '\n\n'.join(p.read_text() for p in parts) + '\n\nrollback;\n')
PY3
  check "stage-d-verify opt1=$o1 opt2=$o2 is byte-identical to the independent composition" cmp -s "$f" "$work/vexp.sql"
  check "stage-d-verify opt1=$o1 opt2=$o2 header names the action and both options" \
    grep -q -F -- "scripts/build-dev-sql.sh stage-d-verify --opt1=$o1 --opt2=$o2 for DEVELOPMENT project $REF (sources: " "$f"
  check "stage-d-verify opt1=$o1 opt2=$o2 header says it ends in ROLLBACK and changes nothing" \
    bash -c "grep -q -F 'One transaction that ends in ROLLBACK' '$f' && grep -q -F 'It changes nothing' '$f'"
  check "stage-d-verify opt1=$o1 opt2=$o2: one 'begin;', one 'rollback;', no 'commit;'" \
    test "$(grep -c -E '^begin;[[:space:]]*$' "$f")$(grep -c -E '^rollback;[[:space:]]*$' "$f")$(grep -c -i -E '^[[:space:]]*commit[[:space:]]*;' "$f")" = 110
  check "stage-d-verify opt1=$o1 opt2=$o2: ends with 'rollback;'" test "$(tail -n 1 "$f")" = "rollback;"
  check "stage-d-verify opt1=$o1 opt2=$o2: guard right after 'begin;', this reference, no placeholder" \
    bash -c "awk '/^begin;\$/ { getline; getline; print; exit }' '$f' | grep -q -F -- \"\$(head -n 1 '$GUARD_SRC')\" && grep -q -F \"'$REF'\" '$f' && ! grep -q REPLACE_WITH '$f'"
  check "stage-d-verify opt1=$o1 opt2=$o2: the checks after the guard are exactly the closing checks of the stage-d file built with the same options" \
    python3 -I -c 'import sys; v=open(sys.argv[1]).read(); s=open(sys.argv[2]).read(); g=open(sys.argv[3]).read(); a=v[v.index(g)+len(g):v.rindex("\n\nrollback;\n")]; b=s[s.index(g):s.rindex("\n\ncommit;\n")]; sys.exit(0 if b.endswith(a) and a.strip() else 1)' \
    "$f" "$(file_for stage-d "$o1" "$o2")" "$SD/30_postcheck_stage_d_state.sql"
  check "stage-d-verify opt1=$o1 opt2=$o2: no Stage C check, no Phase 2, no defaults or option statements" \
    bash -c "! python3 -I -c 'import sys; t=open(sys.argv[1]).read(); sys.exit(0 if any(open(p).read() in t for p in sys.argv[2:]) else 1)' '$f' '$SD/10_preflight_stage_c_state.sql' '$MIG' '$SD/20_restrict_future_object_defaults.sql' '$SD/21_opt1_yes_apply.sql' '$SD/21_opt1_no.sql' '$SD/22_opt2_yes_apply.sql' '$RB'"
  check "stage-d-verify opt1=$o1 opt2=$o2: no data, schema or privilege statement outside comments" \
    bash -c "! grep -v -E '^[[:space:]]*--' '$f' | grep -q -i -E '^[[:space:]]*(insert|update|delete|drop|alter|create|grant|revoke|truncate|set|reset)[[:space:]]'"
  if [[ "$o1" == yes ]]; then
    check "stage-d-verify opt1=yes opt2=$o2: D-OPT-1 assertion present" grep -q 'STOP (D-OPT-1 check)' "$f"
  else
    check "stage-d-verify opt1=no opt2=$o2: no D-OPT-1 assertion" lacks_text "$f" "D-OPT-1 check"
  fi
  if [[ "$o2" == yes ]]; then
    check "stage-d-verify opt2=yes opt1=$o1: 'applied' check, no 'declined' check" \
      bash -c "grep -q 'STOP (D-OPT-2 check)' '$f' && ! grep -q 'D-OPT-2 declined check' '$f'"
  else
    check "stage-d-verify opt2=no opt1=$o1: 'declined' check, no 'applied' check" \
      bash -c "grep -q 'D-OPT-2 declined check' '$f' && ! grep -q 'STOP (D-OPT-2 check)' '$f'"
  fi
done; done
rc="$(build stage-d-verify "$PROD" --opt1=yes --opt2=yes)"; check "stage-d-verify: production reference refused (exit 3)" test "$rc" = 3
rc="$(build stage-d-verify "$REF")"; check "stage-d-verify without options refused (exit 2)" test "$rc" = 2
rc="$(build stage-d-verify "$REF" --opt1=yes)"; check "stage-d-verify with one option refused (exit 2)" test "$rc" = 2
rc="$(build stage-d-verify "$REF" --opt1=yes --opt1=no)"; check "stage-d-verify duplicate option refused (exit 2)" test "$rc" = 2
rc="$(build stage-d-verify "$REF" --opt1=yes --opt2=maybe)"; check "stage-d-verify bad option value refused (exit 2)" test "$rc" = 2
before="$(sha256sum "$(vfile yes yes)")"; rc="$(build stage-d-verify "$REF" --opt2=yes --opt1=yes)"
check "stage-d-verify: existing file never overwritten, options in any order (exit 5, unchanged)" \
  bash -c "test '$rc' = 5 && test \"\$(sha256sum '$(vfile yes yes)')\" = '$before'"
vdoc() { # vdoc <label> <file-under-stage-d> <text-to-append>
  doctor; printf '%s' "$3" >> "$D/supabase/stage-d/$2"
  rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-verify "$REF" --opt1=yes --opt2=yes) >/dev/null 2>&1; echo $?)"
  check "stage-d-verify refused when $1 (exit 4, nothing written)" bash -c "test '$rc' = 4 && ! ls '$D/dev-run' 2>/dev/null | grep -q ."
}
vdoc "part 30 has its own 'commit;'" 30_postcheck_stage_d_state.sql $'commit;\n'
vdoc "part 42 has its own 'rollback;'" 42_assert_opt2_applied.sql $'rollback;\n'
vdoc "part 41 contains an INSERT" 41_assert_opt1_applied.sql $'insert into public.courses default values;\n'
vdoc "part 30 contains a GRANT" 30_postcheck_stage_d_state.sql $'grant select on public.courses to anon;\n'
vdoc "part 42 contains an indented ALTER" 42_assert_opt2_applied.sql $'  alter function public.set_updated_at() reset search_path;\n'
doctor; rm "$D/supabase/stage-d/30_postcheck_stage_d_state.sql"
rc="$( (cd "$D" && scripts/build-dev-sql.sh stage-d-verify "$REF" --opt1=no --opt2=no) >/dev/null 2>&1; echo $?)"
check "stage-d-verify refused when part 30 is missing (exit 4, nothing written)" bash -c "test '$rc' = 4 && ! ls '$D/dev-run' 2>/dev/null | grep -q ."

echo "== Hashes of the generated files (this test's temporary copy)"
(cd "$R/dev-run" && sha256sum stage-d-*.sql)
echo "RESULT: $pass passed, $fail failed"
[[ "$fail" == 0 ]]
