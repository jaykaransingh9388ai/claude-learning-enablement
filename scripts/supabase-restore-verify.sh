#!/usr/bin/env bash
# Claude Learning Hub: restore a backup made by scripts/supabase-backup.sh into a LOCAL, EMPTY
# Supabase database and prove what was (and was not) recovered.
#
# It refuses any target that is not on this computer (127.0.0.1 or localhost), and any target that
# already holds data. It never connects to a Supabase project.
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
#   3 Data, Auth users and identities  per-table row count + checksum equal to the source manifest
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
fresh="$(T -c "select (select count(*) from pg_class where relnamespace = 'public'::regnamespace) || ',' || (select count(*) from auth.users)")" || { clh_err "cannot connect to the local target"; exit 4; }
[[ "$fresh" == "0,0" ]] || { clh_err "the local target is not empty (public objects, auth users = $fresh). Use a fresh local stack."; exit 4; }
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
sqlf="$work/target_manifest.sql"; : > "$sqlf"; first=1
while IFS=$'\t' read -r cls qname n h cols; do
  [[ "$cls" == covered ]] || continue
  [[ $first -eq 1 ]] && first=0 || echo "union all" >> "$sqlf"
  printf "select '%s', (xpath('/row/n/text()', d))[1]::text, (xpath('/row/h/text()', d))[1]::text from query_to_xml(%s, false, true, '') d\n" \
    "$qname" "\$q\$select count(*) as n, md5(coalesce(string_agg(r::text, E'\\n' order by r::text collate \"C\"), '')) as h from (select $cols from $qname) r\$q\$" >> "$sqlf"
done < "$dir/manifest_before.tsv"
PGOPTIONS="-c row_security=off -c search_path=" T -F $'\t' -f "$sqlf" > "$work/target.tsv" || { note "could not read the restored tables"; R[3]=FAIL; }
R[3]=PASS; asserted=0; changed_n=0
declare -A AFTER; while IFS=$'\t' read -r cls qname n h _; do [[ "$cls" == covered ]] && AFTER[$qname]="$n:$h"; done < "$dir/manifest_after.tsv"
declare -A TGT; while IFS=$'\t' read -r qname n h; do TGT[$qname]="$n:$h"; done < "$work/target.tsv"
while IFS=$'\t' read -r cls qname n h _; do
  [[ "$cls" == covered ]] || continue
  src="$n:$h"; tgt="${TGT[$qname]:-missing}"
  if [[ "$src" != "${AFTER[$qname]:-}" ]]; then
    changed_n=$((changed_n+1)); note "$qname: changed during the backup (before ${n} rows, after ${AFTER[$qname]%%:*}); restored ${tgt%%:*} rows - not asserted"
  elif [[ "$tgt" == "$src" ]]; then asserted=$((asserted+1))
  else R[3]=FAIL; note "$qname: MISMATCH source ${n} rows / restored ${tgt%%:*} rows (checksum $( [[ "${tgt#*:}" == "$h" ]] && echo equal || echo different ))"; fi
done < "$dir/manifest_before.tsv"
note "$asserted tables identical (row count and checksum), $changed_n not asserted (changed during backup)"
for t in auth.users auth.identities public.profiles public.user_roles; do
  note "$(printf '%-18s' "$t") source $(awk -F'\t' -v t="$t" '$2==t{print $3}' "$dir/manifest_before.tsv") / restored ${TGT[$t]%%:*} rows, checksum $( [[ "${TGT[$t]:-}" == "$(awk -F'\t' -v t="$t" '$2==t{print $3":"$4}' "$dir/manifest_before.tsv")" ]] && echo identical || echo DIFFERENT)"
done
auth_checks="$(PGOPTIONS="-c row_security=off" T -F'|' -c "select
  (select count(*) from auth.identities i where not exists (select 1 from auth.users u where u.id = i.user_id)),
  (select count(*) from auth.users u where not exists (select 1 from auth.identities i where i.user_id = u.id)),
  (select count(*) from auth.users where encrypted_password is not null and encrypted_password <> ''),
  (select count(*) from auth.users u where not exists (select 1 from public.profiles p where p.id = u.id))")"
IFS='|' read -r orphan_ids users_wo_id with_pw wo_profile <<<"$auth_checks"
note "identities without a user: $orphan_ids (must be 0); users without an identity: $users_wo_id; users with a password hash: $with_pw; users without a profile: $wo_profile"
[[ "$orphan_ids" == "0" ]] || R[3]=FAIL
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
    e="restore-check-$(date +%s)@example.com"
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
