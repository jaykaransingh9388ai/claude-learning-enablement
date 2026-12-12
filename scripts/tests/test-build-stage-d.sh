#!/usr/bin/env bash
# Claude Learning Hub: tests for the stage-d and stage-d-rollback actions of scripts/build-dev-sql.sh.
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
    parts = [sd / '50_rollback_refuse_if_data.sql', sd / '30_postcheck_stage_d_state.sql']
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
  check "rollback $o1/$o2: data check, then Stage D check, then body, then restriction, then Stage C check" \
    python3 -I -c 'import sys; t=open(sys.argv[1]).read(); idx=[t.index(open(p).read()) for p in sys.argv[2:5]] + [t.index("-- 0. Report what this rollback will discard"), t.index(open(sys.argv[5]).read()), t.rindex(open(sys.argv[6]).read())]; sys.exit(0 if idx[0]<idx[1]<idx[3]<idx[4]<idx[5] and idx[2]<idx[3] else 1)' \
    "$g" "$SD/50_rollback_refuse_if_data.sql" "$SD/30_postcheck_stage_d_state.sql" "$SD/42_assert_opt2_$([[ $o2 == yes ]] && echo applied || echo declined).sql" "$RS" "$SD/10_preflight_stage_c_state.sql"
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

echo "== 6. The other actions are unchanged (byte-identical output to the builder of the base commit)"
O="$work/old"; copy "$O"; git -C "$src_root" show HEAD:scripts/build-dev-sql.sh > "$O/scripts/build-dev-sql.sh"
for a in mark check initial-schema initial-schema-down phase2 tests rollback; do
  (cd "$O" && scripts/build-dev-sql.sh "$a" "$REF") >/dev/null 2>&1
  (cd "$R" && "$B" "$a" "$REF") >/dev/null 2>&1
  # The header names the source commit, and both trees have identical sources and git state except
  # for the builder itself; compare everything after the first line, and the first line separately.
  check "$a: body identical to the old builder's" bash -c "cmp -s <(tail -n +2 '$O/dev-run/$a-$REF.sql') <(tail -n +2 '$R/dev-run/$a-$REF.sql')"
  check "$a: first line identical to the old builder's" bash -c "cmp -s <(head -n 1 '$O/dev-run/$a-$REF.sql') <(head -n 1 '$R/dev-run/$a-$REF.sql')"
done

echo "== Hashes of the generated files (this test's temporary copy)"
(cd "$R/dev-run" && sha256sum stage-d-*.sql)
echo "RESULT: $pass passed, $fail failed"
[[ "$fail" == 0 ]]
