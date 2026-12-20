#!/usr/bin/env bash
# Claude Learning Hub: restore a backup made by scripts/supabase-backup.sh into a LOCAL, EMPTY
# Supabase database and prove what was (and was not) recovered.
#
# It refuses any target that is not on this computer (127.0.0.1 or localhost), and any target that is
# not fresh (scripts/sql/restore_target_preflight.sql). It never connects to a Supabase project.
#
# Usage:
#   scripts/supabase-restore-verify.sh <backup-dir> [--target-url URL] [--auth-url URL]
#        [--login-email EMAIL] [--signup-test]
#   --target-url   local database to restore into. Default: the local stack from `supabase start`
#                  (postgresql://postgres:postgres@127.0.0.1:54322/postgres). It must be FRESH:
#                  `supabase stop --no-backup && supabase start` gives a fresh one.
#   --auth-url     local Auth (GoTrue) URL of that stack, e.g. http://127.0.0.1:54321/auth/v1, for the
#                  application checks below (optional).
#   --login-email  an account that exists in the backup; you are asked for its password (hidden) and
#                  the script signs in through the restored Auth data (optional).
#   --signup-test  sign up a throwaway account on the LOCAL stack to prove the restored
#                  on_auth_user_created trigger creates its profile and role (optional).
#
# Report sections (each PASS, FAIL, NOT VERIFIED or NOT RUN):
#   1 Backup file integrity      checksums; dump files complete and readable
#   2 Local restore              all files restored in ONE transaction without error
#   3 Data, Auth users and identities  per-table row count + checksum equal to the source manifest,
#                                and the account rules (every user has its profile and role; one admin)
#   4 Storage files              database backups do not contain them: NOT VERIFIED when objects exist
#   5 Schema and application     schema report identical to the source; Phase 2 verification query;
#                                optional sign-in and sign-up through the local Auth server
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/.." && pwd)"
# shellcheck source=lib/supabase-target.sh
source "$here/lib/supabase-target.sh"

dir="${1:-}"; shift || true
target="postgresql://postgres:postgres@127.0.0.1:54322/postgres"; auth_url=""; login_email=""; signup_test=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-url) target="${2:-}"; shift 2 ;;
    --auth-url) auth_url="${2:-}"; shift 2 ;;
    --login-email) login_email="${2:-}"; shift 2 ;;
    --signup-test) signup_test=1; shift ;;
    *) clh_err "unknown argument $1"; exit 2 ;;
  esac
done
[[ -d "$dir" && -f "$dir/MANIFEST.txt" && -f "$dir/manifest_before.tsv" ]] || { clh_err "usage: $0 <backup-dir> (a folder written by scripts/supabase-backup.sh)"; exit 2; }
clh_is_local_url "$target" || { clh_err "the restore target must be a local database (127.0.0.1 or localhost). Refusing."; exit 3; }
if [[ -n "$auth_url" && ! "$auth_url" =~ ^http://(127\.0\.0\.1|localhost)(:[0-9]+)?(/|$) ]]; then clh_err "--auth-url must be local. Refusing."; exit 3; fi
command -v psql >/dev/null || { clh_err "psql is required"; exit 2; }
method="$(sed -n 's/^method=//p' "$dir/MANIFEST.txt")"
[[ "$method" == "cli" || "$method" == "pgdump" ]] || { clh_err "unknown method in MANIFEST.txt"; exit 2; }

unset PGOPTIONS
T() { psql "$target" -X -q -v ON_ERROR_STOP=1 -tA "$@"; }
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
declare -A R  # section -> status
note() { echo "    $*"; }

echo "Backup: $dir (method $method, project $(sed -n 's/^project_ref=//p' "$dir/MANIFEST.txt"))"
echo "Target: local database $(sed -E 's#://([^:@/]*)(:[^@]*)?@#://\1:***@#' <<<"$target")"

# ------------------------------------------------------------------ 1. integrity
echo; echo "1. Backup file integrity"
R[1]=PASS
if (cd "$dir" && sha256sum --quiet -c SHA256SUMS); then note "checksums: all $(wc -l < "$dir/SHA256SUMS") files match SHA256SUMS"; else note "checksums: MISMATCH"; R[1]=FAIL; fi
if [[ "$method" == "cli" ]]; then
  for f in roles.sql schema.sql public_data.sql auth_data.sql storage_data.sql auth_storage_customizations.sql public_privileges.sql; do
    [[ -f "$dir/$f" ]] || { note "$f missing"; R[1]=FAIL; continue; }
    [[ -s "$dir/$f" || "$f" == "auth_storage_customizations.sql" || "$f" == "roles.sql" ]] || { note "$f empty"; R[1]=FAIL; }
  done
  for f in public_data.sql auth_data.sql storage_data.sql; do
    # The CLI ends every data dump with RESET ALL; after pg_dump's own completion comment.
    if grep -q -- '-- PostgreSQL database dump complete' "$dir/$f" && [[ "$(grep -v '^[[:space:]]*$' "$dir/$f" | tail -1)" == "RESET ALL;" ]]; then
      note "$f: complete (pg_dump completion marker and final RESET ALL present)"
    else note "$f: INCOMPLETE (truncated or not produced by the CLI data dump)"; R[1]=FAIL; fi
  done
else
  [[ -s "$dir/public_privileges.sql" ]] || { note "public_privileges.sql missing or empty"; R[1]=FAIL; }
  command -v pg_restore >/dev/null || { clh_err "pg_restore is required"; exit 2; }
  if pg_restore --list "$dir/backup.dump" > "$work/toc.txt" 2>"$work/toc.err"; then
    note "backup.dump: archive readable ($(grep -c '^[0-9]' "$work/toc.txt") table-of-contents entries)"
    missing=0
    while IFS=$'\t' read -r cls qname n _; do
      [[ "$cls" == covered && "$n" -gt 0 ]] || continue
      s="${qname%%.*}"; t="${qname#*.}"; s="${s//\"/}"; t="${t//\"/}"
      grep -qE "TABLE DATA $s $t " "$work/toc.txt" || { note "no data entry for $qname ($n rows)"; missing=1; }
    done < "$dir/manifest_before.tsv"
    [[ $missing -eq 0 ]] && note "every non-empty table in the manifest has a data entry in the archive" || R[1]=FAIL
  else note "backup.dump: NOT READABLE: $(head -1 "$work/toc.err")"; R[1]=FAIL; fi
fi
echo "   => ${R[1]}"
if [[ "${R[1]}" != PASS ]]; then echo; echo "RESULT: FAIL (backup files are damaged or incomplete; nothing was restored)"; exit 1; fi

# ------------------------------------------------------------------ 2. restore
echo; echo "2. Local restore"
# The target must be FRESH before anything is written to it: no rows in any public, auth or storage
# table (other than the services' own migration records), no objects at all in public, no extra
# schemas, triggers or policies on auth/storage tables, and no custom roles. See
# scripts/sql/restore_target_preflight.sql for the exact list. Anything found is listed and nothing is
# restored. (Later checks would usually fail too, but only after the restore had been attempted, and
# with less obvious messages.)
if ! PGOPTIONS="-c row_security=off -c search_path=" T -F $'\t' -f "$here/sql/restore_target_preflight.sql" > "$work/preflight.tsv" 2> "$work/preflight.err"; then
  clh_err "cannot check the local target: $(head -1 "$work/preflight.err")"; exit 4
fi
if [[ -s "$work/preflight.tsv" ]]; then
  clh_err "the local target is not fresh ($(wc -l < "$work/preflight.tsv") findings); nothing was restored:"
  head -20 "$work/preflight.tsv" | sed 's/\t/  /g; s/^/      /' >&2
  clh_err "Use a fresh local stack: supabase stop --no-backup && supabase start"; exit 4
fi
note "target is fresh (no data, no public objects, no extra schemas, triggers, policies or roles)"
if [[ "$method" == "cli" ]]; then
  restore=(-f "$dir/roles.sql" -f "$dir/schema.sql" -f "$dir/auth_data.sql" -f "$dir/storage_data.sql" -f "$dir/public_data.sql" -f "$dir/auth_storage_customizations.sql" -f "$dir/public_privileges.sql")
else
  pg_restore --schema=public -f "$work/public.raw.sql" "$dir/backup.dump" && \
  pg_restore --data-only --schema=auth --schema=storage -f "$work/platform_data.raw.sql" "$dir/backup.dump" || { echo "   => FAIL (pg_restore could not convert the archive)"; exit 1; }
  # Same two adjustments `supabase db dump` makes: default privileges of Supabase's own roles are
  # managed by the platform (postgres may not change them), and \restrict lines are psql meta-commands
  # that older psql versions do not know.
  sed -E -e 's/^\\(un)?restrict .*$/-- &/' -e 's/^ALTER DEFAULT PRIVILEGES FOR ROLE "?supabase_[a-z_]+"? /-- &/' "$work/public.raw.sql" > "$work/public.sql"
  sed -E -e 's/^\\(un)?restrict .*$/-- &/' "$work/platform_data.raw.sql" > "$work/platform_data.sql"
  note "converted archive: $(grep -c '^-- ALTER DEFAULT PRIVILEGES FOR ROLE' "$work/public.sql") platform default-privilege statements skipped (managed by Supabase)"
  restore=(-c 'SET session_replication_role = replica' -f "$work/platform_data.sql" -f "$work/public.sql" -c 'RESET session_replication_role' -f "$dir/auth_storage_customizations.sql" -f "$dir/public_privileges.sql")
fi
if psql "$target" -X -q -v ON_ERROR_STOP=1 --single-transaction "${restore[@]}" > "$work/restore.log" 2>&1; then
  R[2]=PASS; note "all files restored in one transaction"
else
  R[2]=FAIL; note "restore FAILED and was rolled back: $(grep -m1 ERROR "$work/restore.log")"
fi
echo "   => ${R[2]}"
if [[ "${R[2]}" != PASS ]]; then echo; echo "RESULT: FAIL"; exit 1; fi

# ------------------------------------------------------------------ 3. data, Auth users and identities
echo; echo "3. Data, Auth users and identities (row counts and checksums against the source manifest)"
# R[3] starts as PASS and is only ever lowered to FAIL below: no later step may raise it again.
R[3]=PASS
fail3() { R[3]=FAIL; note "FAIL: $*"; }
sqlf="$work/target_manifest.sql"; : > "$sqlf"; first=1; covered_n=0
while IFS=$'\t' read -r cls qname n h cols; do
  [[ "$cls" == covered ]] || continue
  covered_n=$((covered_n+1))
  [[ $first -eq 1 ]] && first=0 || echo "union all" >> "$sqlf"
  printf "select '%s', (xpath('/row/n/text()', d))[1]::text, (xpath('/row/h/text()', d))[1]::text from query_to_xml(%s, false, true, '') d\n" \
    "$qname" "\$q\$select count(*) as n, md5(coalesce(string_agg(r::text, E'\\n' order by r::text collate \"C\"), '')) as h from (select $cols from $qname) r\$q\$" >> "$sqlf"
done < "$dir/manifest_before.tsv"
: > "$work/target.tsv"
if [[ $covered_n -eq 0 ]]; then
  fail3 "the manifest lists no covered tables"
elif ! PGOPTIONS="-c row_security=off -c search_path=" T -F $'\t' -f "$sqlf" > "$work/target.tsv" 2> "$work/target.err"; then
  fail3 "could not read the restored tables: $(head -1 "$work/target.err")"
elif [[ "$(wc -l < "$work/target.tsv")" -ne $covered_n ]]; then
  fail3 "read $(wc -l < "$work/target.tsv") of $covered_n tables"
fi
asserted=0; changed_n=0
declare -A AFTER; while IFS=$'\t' read -r cls qname n h _; do [[ "$cls" == covered ]] && AFTER[$qname]="$n:$h"; done < "$dir/manifest_after.tsv"
declare -A TGT; while IFS=$'\t' read -r qname n h; do TGT[$qname]="$n:$h"; done < "$work/target.tsv"
while IFS=$'\t' read -r cls qname n h _; do
  [[ "$cls" == covered ]] || continue
  src="$n:$h"; tgt="${TGT[$qname]:-missing}"
  if [[ "$src" != "${AFTER[$qname]:-}" ]]; then
    av="${AFTER[$qname]:-missing}"
    changed_n=$((changed_n+1)); note "$qname: changed during the backup (before ${n} rows, after ${av%%:*}); restored ${tgt%%:*} rows - not asserted"
  elif [[ "$tgt" == "$src" ]]; then asserted=$((asserted+1))
  else fail3 "$qname: MISMATCH source ${n} rows / restored ${tgt%%:*} rows (checksum $( [[ "${tgt#*:}" == "$h" ]] && echo equal || echo different ))"; fi
done < "$dir/manifest_before.tsv"
note "$asserted tables identical (row count and checksum), $changed_n not asserted (changed during backup)"
[[ $covered_n -gt 0 && $asserted -eq 0 ]] && fail3 "no table could be asserted"
for t in auth.users auth.identities public.profiles public.user_roles; do
  tv="${TGT[$t]:-not read}"
  note "$(printf '%-18s' "$t") source $(awk -F'\t' -v t="$t" '$2==t{print $3}' "$dir/manifest_before.tsv") / restored ${tv%%:*} rows, checksum $( [[ "${TGT[$t]:-}" == "$(awk -F'\t' -v t="$t" '$2==t{print $3":"$4}' "$dir/manifest_before.tsv")" ]] && echo identical || echo DIFFERENT)"
done

# Application rules for accounts (they hold whether or not they also held in the source: a restore
# that breaks them, or a backup of a database that already broke them, is not a working recovery).
#   A1 every identity belongs to a user               A5 every role row belongs to a user
#   A2 every user has a profile (handle_new_user)      A6 at most one admin role
#   A3 every user has a role row (handle_new_user)     A7 Phase 2 only: admin role <=> admin_allowlist
#   A4 every profile belongs to a user                     (each direction), allowlisted user exists
# Foreign keys alone do not prove A1/A4/A5 here: the data is loaded with triggers (and so foreign-key
# checks) disabled, as pg_dump and the Supabase CLI do.
phase2="$(T -c "select to_regclass('public.admin_allowlist') is not null")" || phase2=error
[[ "$phase2" == t || "$phase2" == f ]] || fail3 "could not tell whether Phase 2 is present"
if [[ "$phase2" == t ]]; then
  a7="(select count(*) from public.user_roles r where r.role = 'admin' and not exists (select 1 from public.admin_allowlist a where a.user_id = r.user_id))
    + (select count(*) from public.admin_allowlist a where not exists (select 1 from public.user_roles r where r.user_id = a.user_id and r.role = 'admin'))
    + (select count(*) from public.admin_allowlist a where not exists (select 1 from auth.users u where u.id = a.user_id))"
else a7="0"; fi
if rules="$(PGOPTIONS="-c row_security=off" T -F'|' -c "select
  (select count(*) from auth.identities i where not exists (select 1 from auth.users u where u.id = i.user_id)),
  (select count(*) from auth.users u where not exists (select 1 from public.profiles p where p.id = u.id)),
  (select count(*) from auth.users u where not exists (select 1 from public.user_roles r where r.user_id = u.id)),
  (select count(*) from public.profiles p where not exists (select 1 from auth.users u where u.id = p.id)),
  (select count(*) from public.user_roles r where not exists (select 1 from auth.users u where u.id = r.user_id)),
  (select count(*) from public.user_roles where role = 'admin'),
  $a7,
  (select count(*) from auth.users u where not exists (select 1 from auth.identities i where i.user_id = u.id)),
  (select count(*) from auth.users where encrypted_password is not null and encrypted_password <> '')" 2> "$work/rules.err")" \
  && [[ "$rules" =~ ^[0-9]+(\|[0-9]+){8}$ ]]; then
  IFS='|' read -r orphan_ids wo_profile wo_role orphan_prof orphan_role admins a7_bad wo_id with_pw <<<"$rules"
  note "account rules: A1 identities without a user $orphan_ids; A2 users without a profile $wo_profile; A3 users without a role $wo_role;"
  note "               A4 profiles without a user $orphan_prof; A5 roles without a user $orphan_role; A6 admin roles $admins (max 1);"
  note "               A7 admin role / allowlist mismatches $( [[ "$phase2" == t ]] && echo "$a7_bad" || echo "n/a (Phase 2 not present)")"
  note "info: users without an identity $wo_id; users with a password hash $with_pw"
  [[ "$orphan_ids" == 0 ]]  || fail3 "A1: $orphan_ids identities belong to no user"
  [[ "$wo_profile" == 0 ]]  || fail3 "A2: $wo_profile users have no profile"
  [[ "$wo_role" == 0 ]]     || fail3 "A3: $wo_role users have no role"
  [[ "$orphan_prof" == 0 ]] || fail3 "A4: $orphan_prof profiles belong to no user"
  [[ "$orphan_role" == 0 ]] || fail3 "A5: $orphan_role role rows belong to no user"
  [[ "$admins" -le 1 ]]     || fail3 "A6: $admins admin roles (at most 1 allowed)"
  [[ "$a7_bad" == 0 ]]      || fail3 "A7: $a7_bad mismatches between admin roles and admin_allowlist"
else
  fail3 "could not evaluate the account rules: $(head -1 "$work/rules.err")"
fi
echo "   => ${R[3]}"

# ------------------------------------------------------------------ 4. storage files
echo; echo "4. Storage files"
objects="$(awk -F'\t' '$2=="storage.objects"{print $3}' "$dir/manifest_before.tsv")"; objects="${objects:-0}"
if [[ "$objects" == "0" ]]; then R[4]="NOT APPLICABLE"; note "the source had no Storage objects"
else R[4]="NOT VERIFIED"; note "$objects Storage object records (metadata) were restored in section 3, but the FILES are not in any database backup."
     note "They must be backed up and restored separately (DEV_ENVIRONMENT_PLAN.md, section 4.4)."; fi
echo "   => ${R[4]}"

# ------------------------------------------------------------------ 5. schema and application
echo; echo "5. Schema and application"
R[5]=PASS
PGOPTIONS="-c search_path=" T -F $'\t' -f "$root/supabase/reports/schema_comparison.sql" > "$work/target_schema.tsv"
"$here/compare-schema-reports.sh" "$dir/schema_report.tsv" "$work/target_schema.tsv" > "$work/schema_diff.txt"; cmp_rc=$?
if [[ $cmp_rc -eq 0 ]]; then note "schema report identical to the source (platform-managed differences, if any, listed as INFO)"
else R[5]=FAIL; note "schema differs from the source:"; sed 's/^/      /' "$work/schema_diff.txt" | head -40; fi
grep '^INFO' "$work/schema_diff.txt" | head -5 | sed 's/^/      /'
if [[ "$(T -c "select to_regclass('public.admin_allowlist') is not null")" == "t" ]]; then
  v="$(T -F $'\t' -f "$root/supabase/reports/phase2_postmigration_verification.sql" | head -1 | cut -f3,5)"
  note "Phase 2 verification query on the restored database: $v"
  [[ "$v" == PASS* ]] || R[5]=FAIL
fi
if [[ -n "$auth_url" ]]; then
  anon_key="${CLH_LOCAL_ANON_KEY:-}"
  hdr=(-H 'Content-Type: application/json'); [[ -n "$anon_key" ]] && hdr+=(-H "apikey: $anon_key")
  if [[ -n "$login_email" ]]; then
    read -rsp "    Password for $login_email (hidden): " pw; echo
    body="$(python3 -c 'import json,sys; print(json.dumps({"email":sys.argv[1],"password":sys.argv[2]}))' "$login_email" "$pw")"; unset pw
    if curl -s -X POST "$auth_url/token?grant_type=password" "${hdr[@]}" -d "$body" | grep -q '"access_token"'; then
      note "sign-in as $login_email through the restored Auth data: PASS"
    else note "sign-in as $login_email: FAIL"; R[5]=FAIL; fi
  fi
  if [[ $signup_test -eq 1 ]]; then
    e="restore-check-$(date +%s)@clh-restore.test"   # reserved .test domain (RFC 2606)
    body="$(python3 -c 'import json,sys,secrets; print(json.dumps({"email":sys.argv[1],"password":secrets.token_urlsafe(16)}))' "$e")"
    curl -s -X POST "$auth_url/signup" "${hdr[@]}" -d "$body" > /dev/null
    made="$(T -c "select count(*) from auth.users u join public.profiles p on p.id = u.id join public.user_roles r on r.user_id = u.id and r.role = 'learner' where u.email = '$e'")"
    if [[ "$made" == "1" ]]; then note "new sign-up on the restored stack got its profile and learner role (auth.users trigger restored): PASS"
    else note "new sign-up did NOT get a profile/role: the auth.users trigger is missing: FAIL"; R[5]=FAIL; fi
  fi
else
  note "sign-in / sign-up through Auth: NOT RUN (pass --auth-url to include them)"
fi
note "website against the restored stack: manual (DEV_ENVIRONMENT_PLAN.md, section 4.6)"
echo "   => ${R[5]}"

# ------------------------------------------------------------------ summary
echo; echo "SUMMARY"
for i in 1 2 3 4 5; do printf '  %s  %s\n' "$i" "${R[$i]}"; done
if [[ "${R[1]}${R[2]}${R[3]}${R[5]}" == "PASSPASSPASSPASS" ]]; then
  if [[ "${R[4]}" == "NOT APPLICABLE" ]]; then echo "RESULT: VERIFIED (database, Auth users and identities restored and identical)"
  else echo "RESULT: DATABASE VERIFIED - STORAGE FILES NOT VERIFIED"; fi
  exit 0
fi
echo "RESULT: FAIL"; exit 1
