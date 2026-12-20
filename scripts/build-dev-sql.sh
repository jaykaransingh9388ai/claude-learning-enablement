#!/usr/bin/env bash
# Claude Learning Hub: build a ready-to-paste SQL Editor file for ONE development action, with the
# development guard (supabase/dev/01_assert_development_project.sql) inside the same transaction.
# It only writes a local file; it never connects to any database.
#
# Usage: scripts/build-dev-sql.sh <action> <dev-project-ref>
#   mark            create the development marker (supabase/dev/00_mark_development_project.sql)
#   check           guard only, then ROLLBACK (proves the guard passes; changes nothing)
#   initial-schema  begin; guard; 202612100001_initial_schema.sql;
#                   dev/02_restrict_initial_schema_privileges.sql; commit;
#                   (the second file limits anon/authenticated to the migration's explicit table grants
#                   and fails closed otherwise, whatever the project's default privileges are)
#   initial-schema-down  begin; guard; rollback/202612100001_initial_schema_down.sql; commit;
#                   (undo Stage C on an empty development project; refuses if users, rows or Phase 2 exist)
#   phase2          begin; guard; 202612110001_phase2_security_hardening.sql; commit;
#   tests           the Phase 2 test suite with the guard after its own begin; (it ends in ROLLBACK)
#   rollback        the Phase 2 rollback with the guard after its own begin; (it ends in COMMIT)
#   stage-d  --opt1=yes|no --opt2=yes|no   (both options are required; see supabase/stage-d/README.md)
#                   begin; guard; stage-d/10 (exact Stage C state); Phase 2 migration (unchanged);
#                   stage-d/20 (future-object defaults); 21 (D-OPT-1 apply or notice); 22 (D-OPT-2 apply,
#                   only if yes); 30 (exact Stage D state); 41 (only if D-OPT-1 yes); 42 (D-OPT-2 state); commit;
#   stage-d-rollback  --opt1=yes|no --opt2=yes|no   (the options the applied Stage D file was built with)
#                   begin; guard; stage-d/30 (exact Stage D state; first, so a wrong database is refused by it);
#                   50 (refuse if any data); 41 (if yes); 42; the Phase 2 rollback
#                   body (unchanged, its own begin;/commit; lines removed); dev/02 restriction (unchanged);
#                   stage-d/52 (C3 function grants); 53 (only if D-OPT-2 yes); 10 (exact Stage C state);
#                   54 (future-object defaults still restricted); 41 (if D-OPT-1 yes); commit;
#   stage-d-tests   (T-1) the Stage D role tests (supabase/tests/stage_d_role_tests.sql) with the guard after
#                   their own begin; (they end in ROLLBACK: nothing is kept). No options: the tests read
#                   the D-OPT-1 state from the catalog.
#   stage-d-verify  --opt1=yes|no --opt2=yes|no   (T-1; the options the applied Stage D file was built with)
#                   begin; guard; stage-d/30 (exact Stage D state); 41 (only if D-OPT-1 yes); 42 (D-OPT-2
#                   state); rollback;  Read-only checks that change nothing; any difference raises an error.
# Output: dev-run/<action>-<ref>.sql (git-ignored); for stage-d and stage-d-rollback the options are in
# the name: dev-run/<action>-opt1<yes|no>-opt2<yes|no>-<ref>.sql. Paste the WHOLE file into the SQL Editor of the
# project whose dashboard URL shows <dev-project-ref>, and run it once.
# It NEVER overwrites: if dev-run/<action>-<ref>.sql already exists (for example a reviewed file),
# it refuses with exit 5 and leaves that file untouched. To rebuild, delete the old file yourself
# first. The new file is written to a temporary name and then linked into place, which fails if the
# name was taken in the meantime, so an existing file is never replaced or truncated.
# Exit codes: 0 written; 2 usage, malformed reference or unknown action; 3 production reference;
# 4 source file problem; 5 output file already exists.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/.." && pwd)"
# shellcheck source=lib/supabase-target.sh
source "$here/lib/supabase-target.sh"
PRODUCTION_REF="mxnwudtbfzytphxkcsvv"
PLACEHOLDER="REPLACE_WITH_DEV_PROJECT_REF"

action="${1:-}"; ref="${2:-}"
[[ -n "$action" && -n "$ref" ]] || { awk 'NR > 1 && /^#/ { print; next } NR > 1 { exit }' "$0" >&2; exit 2; }
opt1=""; opt2=""; name="$action"
if [[ "$action" == stage-d || "$action" == stage-d-rollback || "$action" == stage-d-verify ]]; then
  # Both decisions must be stated explicitly, once each; there is no default.
  [[ $# -eq 4 ]] || { clh_err "$action needs exactly: <ref> --opt1=yes|no --opt2=yes|no"; exit 2; }
  for a in "$3" "$4"; do
    case "$a" in
      --opt1=yes|--opt1=no) [[ -z "$opt1" ]] || { clh_err "--opt1 given twice"; exit 2; }; opt1="${a#--opt1=}" ;;
      --opt2=yes|--opt2=no) [[ -z "$opt2" ]] || { clh_err "--opt2 given twice"; exit 2; }; opt2="${a#--opt2=}" ;;
      *) clh_err "unknown option '$a' (expected --opt1=yes|no and --opt2=yes|no)"; exit 2 ;;
    esac
  done
  [[ -n "$opt1" && -n "$opt2" ]] || { clh_err "$action needs both --opt1=yes|no and --opt2=yes|no"; exit 2; }
  name="$action-opt1$opt1-opt2$opt2"
elif [[ $# -ne 2 ]]; then
  clh_err "$action takes no options"; exit 2
fi
clh_valid_ref "$ref" || { clh_err "the development reference must be exactly 20 lowercase letters"; exit 2; }
[[ "$ref" != "$PRODUCTION_REF" ]] || { clh_err "$ref is the PRODUCTION project; refusing"; exit 3; }

guard_file="$root/supabase/dev/01_assert_development_project.sql"
[[ "$(grep -c "$PLACEHOLDER" "$guard_file")" == "1" ]] || { clh_err "guard file must contain the placeholder exactly once"; exit 4; }
guard="$(sed "s/$PLACEHOLDER/$ref/" "$guard_file")"

case "$action" in
  mark|check|initial-schema|initial-schema-down|phase2|tests|rollback|stage-d|stage-d-rollback|stage-d-tests|stage-d-verify) ;;
  *) clh_err "unknown action '$action'"; exit 2 ;;
esac
out_dir="$root/dev-run"; mkdir -p "$out_dir"; out="$out_dir/$name-$ref.sql"
if [[ -e "$out" || -L "$out" ]]; then
  clh_err "$out already exists; refusing to overwrite it (left unchanged). Delete it yourself first if you really mean to rebuild."
  exit 5
fi
tmp="$(mktemp "$out_dir/.$name-$ref.XXXXXXXX")"
trap 'rm -f -- "$tmp"' EXIT
# The header has no timestamp, so the same sources and reference always give a byte-identical file:
# a reviewer can rebuild it and compare the SHA-256 printed below.
src_rev="$(git -C "$root" rev-parse --short=12 HEAD 2>/dev/null || echo unknown)"
if [[ -n "$(git -C "$root" status --porcelain -- supabase scripts/build-dev-sql.sh 2>/dev/null)" ]]; then src_rev="$src_rev+uncommitted"; fi
if [[ "$action" == mark ]]; then
  outcome="-- BEFORE COMMIT, in one transaction (any failure rolls everything back; no marker remains):
--   reference not production; database and role are postgres; cluster identifier readable;
--   no marker, no users, empty public; create marker; revoke API roles; then an effective-permission
--   check that anon, authenticated and service_role cannot reach the clh_env schema, table or columns.
-- AFTER COMMIT: a read-only report row (marker details and the same access results). It changes nothing."
elif [[ "$action" == check ]]; then
  outcome="-- The guard runs inside a transaction that ends in ROLLBACK: this file changes nothing either way."
elif [[ "$action" == stage-d ]]; then
  outcome="-- One transaction: guard; exact Stage C state check; Phase 2; future-object defaults; options
--   (D-OPT-1 $opt1, D-OPT-2 $opt2); exact Stage D state check. Any failure aborts it and nothing is committed."
elif [[ "$action" == stage-d-verify ]]; then
  outcome="-- One transaction that ends in ROLLBACK: guard; exact Stage D state check; option checks (D-OPT-1 $opt1,
--   D-OPT-2 $opt2). It changes nothing; any difference raises an error."
elif [[ "$action" == stage-d-tests ]]; then
  outcome="-- The guard runs right after the tests' own begin;. The tests end in ROLLBACK: nothing is kept."
elif [[ "$action" == stage-d-rollback ]]; then
  outcome="-- One transaction: guard; exact Stage D state check; refuse if any data (D-OPT-1 $opt1, D-OPT-2 $opt2);
--   Phase 2 rollback; Stage C table restriction; C3 function grants; exact Stage C state check;
--   future-object defaults still restricted. Any failure aborts it and nothing is committed."
else
  outcome="-- If the guard fails, the transaction is aborted and nothing is committed."
fi
optdesc=""; [[ -z "$opt1" ]] || optdesc=" --opt1=$opt1 --opt2=$opt2"
header="-- Generated by scripts/build-dev-sql.sh $action$optdesc for DEVELOPMENT project $ref (sources: commit $src_rev).
-- Run ONLY in the SQL Editor of the project whose dashboard URL shows $ref.
$outcome"

wrap() { # wrap <file>...: begin; guard; each file (separated by a blank line); commit;
  printf '%s\n\nbegin;\n\n%s\n\n' "$header" "$guard"
  cat "$1"; shift
  local f; for f in "$@"; do printf '\n\n'; cat "$f"; done
  printf '\n\ncommit;\n'
}
inject() { # inject <file>: insert the guard right after the file's first line that is exactly "begin;"
  local f="$1" line
  line="$(grep -n -m1 -E '^begin;[[:space:]]*$' "$f" | cut -d: -f1)"
  [[ -n "$line" ]] || { clh_err "$f has no 'begin;' line to protect"; exit 4; }
  printf '%s\n\n' "$header"
  head -n "$line" "$f"
  printf '\n%s\n\n' "$guard"
  tail -n +"$((line + 1))" "$f"
}

strip_txn() { # strip_txn <file>: the file without its only "begin;" line and its only "commit;" line
  # (which must be the last non-blank line); every other line, comments included, is kept as it is.
  # Refuses (exit 4) otherwise.
  local f="$1" b c last
  [[ "$(grep -c -E '^begin;[[:space:]]*$' "$f")" == 1 ]] || { clh_err "$f must have exactly one 'begin;' line"; exit 4; }
  [[ "$(grep -c -E '^commit;[[:space:]]*$' "$f")" == 1 ]] || { clh_err "$f must have exactly one 'commit;' line"; exit 4; }
  ! grep -q -i -E '^(rollback|start transaction|abort);' "$f" || { clh_err "$f has another transaction-control line"; exit 4; }
  b="$(grep -n -E '^begin;[[:space:]]*$' "$f" | cut -d: -f1)"
  c="$(grep -n -E '^commit;[[:space:]]*$' "$f" | cut -d: -f1)"
  last="$(grep -n -v -E '^[[:space:]]*$' "$f" | tail -n 1 | cut -d: -f1)"
  [[ "$b" -lt "$c" && "$c" == "$last" ]] || { clh_err "$f: 'commit;' must be the last statement, after 'begin;'"; exit 4; }
  sed -e "${b}d" -e "${c},\$d" "$f"
}
stage_d_files() { # the ordered source list for stage-d / stage-d-rollback (decided by $opt1 and $opt2)
  local d="$root/supabase/stage-d"
  if [[ "$action" == stage-d ]]; then
    echo "$d/10_preflight_stage_c_state.sql"
    echo "$root/supabase/migrations/202612110001_phase2_security_hardening.sql"
    echo "$d/20_restrict_future_object_defaults.sql"
    if [[ "$opt1" == yes ]]; then echo "$d/21_opt1_yes_apply.sql"; else echo "$d/21_opt1_no.sql"; fi
    if [[ "$opt2" == yes ]]; then echo "$d/22_opt2_yes_apply.sql"; fi
    echo "$d/30_postcheck_stage_d_state.sql"
    if [[ "$opt1" == yes ]]; then echo "$d/41_assert_opt1_applied.sql"; fi
    if [[ "$opt2" == yes ]]; then echo "$d/42_assert_opt2_applied.sql"; else echo "$d/42_assert_opt2_declined.sql"; fi
  elif [[ "$action" == stage-d-verify ]]; then
    echo "$d/30_postcheck_stage_d_state.sql"
    if [[ "$opt1" == yes ]]; then echo "$d/41_assert_opt1_applied.sql"; fi
    if [[ "$opt2" == yes ]]; then echo "$d/42_assert_opt2_applied.sql"; else echo "$d/42_assert_opt2_declined.sql"; fi
  else
    echo "$d/30_postcheck_stage_d_state.sql"
    echo "$d/50_rollback_refuse_if_data.sql"
    if [[ "$opt1" == yes ]]; then echo "$d/41_assert_opt1_applied.sql"; fi
    if [[ "$opt2" == yes ]]; then echo "$d/42_assert_opt2_applied.sql"; else echo "$d/42_assert_opt2_declined.sql"; fi
    echo "BODY:$root/supabase/rollback/202612110001_phase2_security_hardening_down.sql"
    echo "$root/supabase/dev/02_restrict_initial_schema_privileges.sql"
    echo "$d/52_rollback_restore_c3_function_privileges.sql"
    if [[ "$opt2" == yes ]]; then echo "$d/53_rollback_reset_opt2.sql"; fi
    echo "$d/10_preflight_stage_c_state.sql"
    echo "$d/54_assert_future_defaults_restricted.sql"
    if [[ "$opt1" == yes ]]; then echo "$d/41_assert_opt1_applied.sql"; fi
  fi
}
assemble_stage_d() { # begin; guard; each part (blank-line separated); commit; (stage-d-verify: rollback;)
  local first=1 item f end="commit;"
  [[ "$action" == stage-d-verify ]] && end="rollback;"
  printf '%s\n\nbegin;\n\n%s\n\n' "$header" "$guard"
  while IFS= read -r item; do
    f="${item#BODY:}"
    [[ -f "$f" ]] || { clh_err "missing source $f"; exit 4; }
    [[ "$first" == 1 ]] || printf '\n\n'; first=0
    if [[ "$item" == BODY:* ]]; then
      strip_txn "$f"
    else
      # every other part must not control the transaction itself
      ! grep -q -i -E '^(begin|commit|rollback|start transaction|abort);' "$f" || { clh_err "$f has a transaction-control line"; exit 4; }
      cat "$f"
    fi
  done < <(stage_d_files)
  printf '\n\n%s\n' "$end"
}

case "$action" in
  mark)
    f="$root/supabase/dev/00_mark_development_project.sql"
    [[ "$(grep -c "$PLACEHOLDER" "$f")" == "1" ]] || { clh_err "marker file must contain the placeholder exactly once"; exit 4; }
    { printf '%s\n\n' "$header"; sed "s/$PLACEHOLDER/$ref/" "$f"; } > "$tmp" ;;
  check)
    { printf '%s\n\nbegin;\n\n%s\n\nrollback;\n' "$header" "$guard"; } > "$tmp" ;;
  initial-schema) wrap "$root/supabase/migrations/202612100001_initial_schema.sql" \
                       "$root/supabase/dev/02_restrict_initial_schema_privileges.sql" > "$tmp" ;;
  initial-schema-down) wrap "$root/supabase/rollback/202612100001_initial_schema_down.sql" > "$tmp" ;;
  phase2)         wrap "$root/supabase/migrations/202612110001_phase2_security_hardening.sql" > "$tmp" ;;
  tests)          inject "$root/supabase/tests/phase2_security_tests.sql" > "$tmp" ;;
  rollback)       inject "$root/supabase/rollback/202612110001_phase2_security_hardening_down.sql" > "$tmp" ;;
  stage-d|stage-d-rollback)
    assemble_stage_d > "$tmp"
    # Whole-file checks: one transaction only, and no CASCADE in any DROP/TRUNCATE/REVOKE statement.
    [[ "$(grep -c -E '^begin;[[:space:]]*$' "$tmp")" == 1 && "$(grep -c -E '^commit;[[:space:]]*$' "$tmp")" == 1 ]] \
      || { clh_err "assembled file must have exactly one 'begin;' and one 'commit;' line; nothing written"; exit 4; }
    if grep -v -E '^[[:space:]]*--' "$tmp" | tr '\n' ' ' | grep -q -i -E '(drop|truncate|revoke)[^;]*[[:space:]]cascade([[:space:];]|$)'; then
      clh_err "assembled file contains CASCADE; nothing written"; exit 4
    fi ;;
  stage-d-verify)
    assemble_stage_d > "$tmp"
    # Whole-file checks: one transaction that ends in ROLLBACK; no COMMIT anywhere; no data or schema change
    # statement outside comments (the parts are read-only DO blocks).
    [[ "$(grep -c -E '^begin;[[:space:]]*$' "$tmp")" == 1 && "$(grep -c -E '^rollback;[[:space:]]*$' "$tmp")" == 1 \
       && "$(grep -c -i -E '^[[:space:]]*(commit|start transaction|abort)[[:space:]]*;' "$tmp")" == 0 \
       && "$(grep -v -E '^[[:space:]]*$' "$tmp" | tail -n 1)" == "rollback;" ]] \
      || { clh_err "stage-d-verify must be one transaction ending in 'rollback;' with no commit; nothing written"; exit 4; }
    if grep -v -E '^[[:space:]]*--' "$tmp" | grep -q -i -E '^[[:space:]]*(insert|update|delete|drop|alter|create|grant|revoke|truncate)[[:space:]]'; then
      clh_err "stage-d-verify contains a statement that could change the database; nothing written"; exit 4
    fi ;;
  stage-d-tests)
    f="$root/supabase/tests/stage_d_role_tests.sql"
    # The test file must be one transaction that ends in ROLLBACK and never commits.
    [[ "$(grep -c -E '^begin;[[:space:]]*$' "$f")" == 1 && "$(grep -c -E '^rollback;[[:space:]]*$' "$f")" == 1 \
       && "$(grep -c -i -E '^[[:space:]]*(commit|start transaction|abort)[[:space:]]*;' "$f")" == 0 \
       && "$(grep -v -E '^[[:space:]]*$' "$f" | tail -n 1)" == "rollback;" ]] \
      || { clh_err "$f must have one 'begin;', end with 'rollback;' and never commit; nothing written"; exit 4; }
    inject "$f" > "$tmp" ;;
esac
if grep -q "$PLACEHOLDER" "$tmp"; then clh_err "placeholder left in the generated file; nothing written"; exit 4; fi
chmod 0644 "$tmp"
# ln (no -f) fails if $out exists, so even a file created after the check above is never replaced.
if ! ln -- "$tmp" "$out" 2>/dev/null; then
  clh_err "$out appeared while building; refusing to overwrite it (left unchanged)"
  exit 5
fi
echo "Wrote $out"
echo "SHA-256: $(sha256sum "$out" | cut -d' ' -f1)"
echo "Check before pasting: the dashboard URL of the project you paste into must show $ref."
