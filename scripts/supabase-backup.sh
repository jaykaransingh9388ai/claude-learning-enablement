#!/usr/bin/env bash
# Claude Learning Hub: READ-ONLY logical backup of one Supabase project.
#
# Run on YOUR OWN computer only. It only reads from the database. The output contains every user's
# email and password hash: keep it encrypted, never commit it (backups/ is git-ignored), never upload it.
# A backup produced by this script is NOT verified until scripts/supabase-restore-verify.sh has
# restored it into a local database and every comparison has passed.
#
# Usage:
#   scripts/supabase-backup.sh --method cli    --label <name> --ref <20-letter project ref>
#   scripts/supabase-backup.sh --method pgdump --label <name> --ref <20-letter project ref>
#   optional: --out-dir <existing folder>  where the backup folder is created (default: backups/)
# You are then asked (hidden input) for the connection string, which must be the SESSION POOLER
# string (Dashboard -> Connect -> Session pooler, port 5432) or the direct connection string.
#
# Methods (choose one; both are restored and verified by scripts/supabase-restore-verify.sh):
#   cli     Supabase CLI >= 3.0 with Docker running. Files: roles.sql (custom roles), schema.sql (all
#           non-platform schemas; NOTE the CLI leaves out auth and storage entirely), public_data.sql,
#           auth_data.sql and storage_data.sql (one explicit data dump per schema).
#   pgdump  pg_dump/pg_restore whose major version is >= the server's. File: backup.dump (custom
#           format: structure, data and privileges of schemas public, auth and storage). Custom roles
#           are not covered: the script stops if the project has any.
# Both methods also write, from read-only queries:
#   manifest_before.tsv / manifest_after.tsv  row count + checksum of every table in public, auth and
#                                             storage, before and after the dump
#   auth_storage_customizations.sql           our triggers on auth.users and policies on storage
#                                             tables (not in the CLI schema dump; needed on restore)
#   schema_report.tsv                         supabase/reports/schema_comparison.sql output
#   public_privileges.sql                     exact privileges of every public object, replayed LAST on
#                                             restore (a Supabase target's default privileges would
#                                             otherwise re-grant everything to anon/authenticated)
#   SHA256SUMS, MANIFEST.txt
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/.." && pwd)"
# shellcheck source=lib/supabase-target.sh
source "$here/lib/supabase-target.sh"

method="" label="" expected_ref="" out_parent="$root/backups"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --method) method="${2:-}"; shift 2 ;;
    --label)  label="${2:-}"; shift 2 ;;
    --ref)    expected_ref="${2:-}"; shift 2 ;;
    --out-dir) out_parent="${2:-}"; shift 2 ;;
    *) clh_err "unknown argument $1"; exit 2 ;;
  esac
done
[[ "$method" == "cli" || "$method" == "pgdump" ]] || { clh_err "--method must be cli or pgdump"; exit 2; }
[[ "$out_parent" == "$root/backups" || -d "$out_parent" ]] || { clh_err "--out-dir must be an existing folder"; exit 2; }
[[ "$label" =~ ^[a-z0-9-]+$ ]] || { clh_err "--label must be lowercase letters, digits and dashes (e.g. production)"; exit 2; }
if [[ "${CLH_ALLOW_LOCAL_TEST_TARGET:-0}" == "1" && "$expected_ref" == "local-test" ]]; then :;
elif ! clh_valid_ref "$expected_ref"; then clh_err "--ref must be exactly 20 lowercase letters"; exit 2; fi

# ---------------------------------------------------------------- tools
need() { command -v "$1" >/dev/null 2>&1 || { clh_err "'$1' is required but not installed"; exit 2; }; }
need psql; need sha256sum
if [[ "$method" == "cli" ]]; then
  need supabase; need docker
  cli_ver="$(supabase --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  [[ -n "$cli_ver" && "${cli_ver%%.*}" -ge 3 ]] || { clh_err "Supabase CLI >= 3.0 required (found '${cli_ver:-none}'); this script was tested with 3.6.0"; exit 2; }
  docker info >/dev/null 2>&1 || { clh_err "Docker is not running (the CLI runs pg_dump in a container)"; exit 2; }
else
  need pg_dump; need pg_restore
fi

# ---------------------------------------------------------------- target identification
read -rsp "Connection string for '$label' (input hidden): " DB_URL; echo
clh_parse_url "$DB_URL" || { clh_err "connection string rejected; nothing was read"; exit 3; }
echo
echo "  The connection string identifies:"
echo "    project reference : $CLH_REF"
echo "    connection type   : $CLH_KIND (host $CLH_HOST, port $CLH_PORT, user $CLH_USER)"
echo "    expected (--ref)  : $expected_ref"
if [[ "$CLH_REF" != "$expected_ref" ]]; then
  clh_err "MISMATCH: the connection string is for '$CLH_REF', not '$expected_ref'. Stopping; nothing was read."; exit 3
fi
read -rp "  Type the project reference again to confirm the backup of '$label': " typed
if [[ "$typed" != "$expected_ref" ]]; then clh_err "confirmation does not match exactly. Stopping; nothing was read."; exit 3; fi

# Every psql session below is read-only and refuses to hide rows behind RLS.
export PGOPTIONS="-c default_transaction_read_only=on -c row_security=off -c search_path= -c statement_timeout=0"
q() { psql "$DB_URL" -X -q -v ON_ERROR_STOP=1 -tA "$@"; }
server_num="$(q -c 'show server_version_num')" || { clh_err "cannot connect"; exit 4; }
server_major=$((server_num / 10000))
[[ "$(q -c 'show transaction_read_only')" == "on" ]] || { clh_err "session is not read-only; stopping"; exit 4; }

if [[ "$method" == "pgdump" ]]; then
  dump_major="$(pg_dump --version | grep -oE '[0-9]+' | head -1)"
  [[ "$dump_major" -ge "$server_major" ]] || { clh_err "pg_dump $dump_major is older than the server ($server_major); install pg_dump >= $server_major"; exit 2; }
  custom_roles="$(q -c "select string_agg(rolname, ', ') from pg_roles where rolname !~ '^(pg_|supabase_|cli_login_)' and rolname not in ('anon','authenticated','authenticator','dashboard_user','pgbouncer','postgres','service_role','pgsodium_keyholder','pgsodium_keyiduser','pgsodium_keymaker','pgtle_admin')")"
  [[ -z "$custom_roles" ]] || { clh_err "custom roles exist ($custom_roles); the pgdump method does not back them up. Use --method cli."; exit 2; }
fi

umask 077
out="$out_parent/${label}-$(date -u +%Y%m%dT%H%M%SZ)"
[[ ! -e "$out" ]] || { clh_err "$out already exists; nothing was overwritten. Wait a second and run again."; exit 2; }
mkdir -p "$out"
log() { echo "$*" | tee -a "$out/MANIFEST.txt"; }
{
  echo "label=$label"; echo "project_ref=$CLH_REF"; echo "connection=$CLH_KIND"; echo "method=$method"
  echo "server_version_num=$server_num"; echo "started_at=$(date -u +%FT%TZ)"
  [[ "$method" == "cli" ]] && echo "supabase_cli=$cli_ver" || echo "pg_dump=$(pg_dump --version)"
} > "$out/MANIFEST.txt"

# ---------------------------------------------------------------- read-only inventory (before)
q -F $'\t' -f "$root/scripts/sql/backup_manifest.sql" > "$out/manifest_before.tsv"
uncovered="$(awk -F'\t' '$1=="uncovered" && $3>0 {print $2" ("$3" rows)"}' "$out/manifest_before.tsv")"
if [[ -n "$uncovered" ]]; then clh_err "tables outside public/auth/storage hold data and would not be backed up: $uncovered"; exit 5; fi
q -f "$root/scripts/sql/auth_storage_customizations.sql" > "$out/auth_storage_customizations.sql"
q -F $'\t' -f "$root/supabase/reports/schema_comparison.sql" > "$out/schema_report.tsv"
q -f "$root/scripts/sql/public_privileges.sql" > "$out/public_privileges.sql"

# ---------------------------------------------------------------- dumps
if [[ "$method" == "cli" ]]; then
  # PGOPTIONS is not passed into the CLI's container; the CLI's own pg_dump only reads.
  ( unset PGOPTIONS
    supabase db dump --remote="$DB_URL" --role-only -f "$out/roles.sql"
    supabase db dump --remote="$DB_URL" -f "$out/schema.sql"
    for s in public auth storage; do
      supabase db dump --remote="$DB_URL" --data-only --use-copy --schema "$s" -f "$out/${s}_data.sql"
    done )
else
  pg_dump "$DB_URL" --format=custom --quote-all-identifiers \
    --schema=public --schema=auth --schema=storage \
    --exclude-table-data=auth.schema_migrations --exclude-table-data=storage.migrations \
    --file="$out/backup.dump"
fi

# ---------------------------------------------------------------- read-only inventory (after)
q -F $'\t' -f "$root/scripts/sql/backup_manifest.sql" > "$out/manifest_after.tsv"
changed="$(LC_ALL=C join -t $'\t' -j1 \
  <(awk -F'\t' '$1=="covered"{print $2"\t"$3"\t"$4}' "$out/manifest_before.tsv" | LC_ALL=C sort) \
  <(awk -F'\t' '$1=="covered"{print $2"\t"$3"\t"$4}' "$out/manifest_after.tsv" | LC_ALL=C sort) \
  | awk -F'\t' '$2!=$4 || $3!=$5 {print $1}')"
volatile='^"?auth"?\."?(sessions|refresh_tokens|audit_log_entries|flow_state|one_time_tokens|mfa_challenges|mfa_amr_claims)"?$'
hard_changes="$(grep -vE "$volatile" <<<"$changed" || true)"
echo "finished_at=$(date -u +%FT%TZ)" >> "$out/MANIFEST.txt"
echo "tables_changed_during_backup=$(tr '\n' ' ' <<<"$changed")" >> "$out/MANIFEST.txt"

chmod 600 "$out"/*   # some pg_dump builds ignore the umask
sums_tmp="$(mktemp)"   # outside $out, so the checksum list never includes itself
(cd "$out" && find . -maxdepth 1 -type f ! -name SHA256SUMS ! -name MANIFEST.txt -printf '%f\n' | LC_ALL=C sort \
   | xargs sha256sum -- > "$sums_tmp") && mv "$sums_tmp" "$out/SHA256SUMS" && chmod 600 "$out/SHA256SUMS"
echo
log "Files written to $out (owner-only permissions)."
log "Rows in scope: $(awk -F'\t' '$1=="covered"{s+=$3} END{print s+0}' "$out/manifest_before.tsv") across $(grep -c '^covered' "$out/manifest_before.tsv") tables in public, auth and storage; auth.users: $(awk -F'\t' '$2=="auth.users"{print $3}' "$out/manifest_before.tsv")."
if [[ -n "$hard_changes" ]]; then
  log "STATUS: UNSTABLE - data changed during the backup in: $(tr '\n' ' ' <<<"$hard_changes"). Run it again at a quieter time."
  exit 6
fi
[[ -n "$changed" ]] && log "NOTE: only session/audit tables changed during the backup ($(tr '\n' ' ' <<<"$changed")); they are reported, not asserted, on restore."
log "STATUS: WRITTEN - NOT YET VERIFIED. Verify it with:"
log "  scripts/supabase-restore-verify.sh $out"
