#!/usr/bin/env bash
# Claude Learning Hub: READ-ONLY logical backup of one Supabase project.
#
# Run this on YOUR OWN computer, never in a shared or cloud session. It only reads from the
# database (pg_dump); it never writes to it. Output contains personal data and password
# hashes of every user: store it encrypted and never commit it (backups/ is git-ignored).
#
# Requirements: Supabase CLI (>= 1.150) and Docker running (the CLI runs pg_dump in a
# container), or set USE_PG_DUMP=1 to use a local pg_dump whose major version is >= the
# server's (check Settings -> Infrastructure in the dashboard).
#
# Usage:
#   scripts/supabase-backup.sh <label>          e.g.  scripts/supabase-backup.sh production
# You are then asked (hidden input) for the connection string. Use the SESSION pooler string
# (Dashboard -> Connect -> Session pooler, port 5432) unless your network has IPv6. Never the
# transaction pooler (port 6543): pg_dump does not work through it.
#
# Produces backups/<label>-<UTC timestamp>/:
#   roles.sql   custom roles (Supabase-managed roles are excluded by the CLI)
#   schema.sql  tables, functions, triggers, RLS policies and GRANTs
#   data.sql    all rows, including auth.users and auth.identities
#   SHA256SUMS  checksums, and MANIFEST.txt with what was verified
set -euo pipefail

label="${1:-}"
if [[ ! "$label" =~ ^[a-z0-9-]+$ ]]; then
  echo "Usage: $0 <label>   (lowercase letters, digits and dashes, e.g. production)" >&2
  exit 2
fi

read -rsp "Connection string for '$label' (input hidden): " DB_URL; echo
if [[ "$DB_URL" != postgres*://* ]]; then echo "That does not look like a postgres:// connection string." >&2; exit 2; fi
if [[ "$DB_URL" == *":6543"* ]]; then echo "Port 6543 is the transaction pooler; use the session pooler (5432)." >&2; exit 2; fi

# Show which project this is, without printing the password, and ask for confirmation.
host_part="${DB_URL#*@}"; host_part="${host_part%%/*}"
user_part="${DB_URL#*://}"; user_part="${user_part%%:*}"
echo "About to back up: user=${user_part}  host=${host_part}"
read -rp "Type the 20-character project reference of the project you intend to back up: " ref
if [[ "$user_part$host_part" != *"$ref"* ]]; then
  echo "The reference you typed does not appear in the connection string. Stopping." >&2; exit 3
fi

umask 077
out="backups/${label}-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out"

if [[ "${USE_PG_DUMP:-0}" == "1" ]]; then
  # Plain pg_dump fallback: one full logical dump. Restoring it into Supabase needs more manual
  # care than the CLI files (see DEV_ENVIRONMENT_PLAN.md, section 4.4).
  pg_dump --dbname="$DB_URL" --no-owner --quote-all-identifiers \
    --schema=public --schema=auth --schema=storage -F p -f "$out/full_public_auth_storage.sql"
  pg_dump --dbname="$DB_URL" --schema-only --schema=public -F p -f "$out/schema.sql"
  data_file="$out/full_public_auth_storage.sql"
else
  supabase db dump --db-url "$DB_URL" -f "$out/roles.sql" --role-only
  supabase db dump --db-url "$DB_URL" -f "$out/schema.sql"
  supabase db dump --db-url "$DB_URL" -f "$out/data.sql" --use-copy --data-only
  data_file="$out/data.sql"
fi
unset DB_URL

fail=0
check() { if eval "$2"; then echo "OK    $1" | tee -a "$out/MANIFEST.txt"; else echo "FAIL  $1" | tee -a "$out/MANIFEST.txt"; fail=1; fi; }
echo "Backup of '$label' (ref $ref) taken $(date -u +%FT%TZ)" > "$out/MANIFEST.txt"
check "schema.sql is not empty"                         "[[ -s '$out/schema.sql' ]]"
check "schema.sql contains public.profiles"             "grep -qE 'CREATE TABLE (IF NOT EXISTS )?\"?public\"?\\.\"?profiles\"?' '$out/schema.sql'"
check "schema.sql contains RLS policies"                "grep -q 'CREATE POLICY' '$out/schema.sql'"
check "schema.sql contains GRANT statements"            "grep -q '^GRANT ' '$out/schema.sql'"
check "data file contains auth.users rows"              "grep -qE 'COPY \"auth\"\\.\"users\"' '$data_file'"
check "data file contains auth.identities rows"         "grep -qE 'COPY \"auth\"\\.\"identities\"' '$data_file'"
check "data file contains public.profiles rows"         "grep -qE 'COPY \"public\"\\.\"profiles\"' '$data_file'"
if grep -qE 'COPY "storage"\."objects"' "$data_file"; then
  echo "INFO  storage.objects metadata included" | tee -a "$out/MANIFEST.txt"
else
  echo "INFO  storage.objects metadata not in the dump (fine if the project has no Storage files)" | tee -a "$out/MANIFEST.txt"
fi
(cd "$out" && sha256sum -- *.sql > SHA256SUMS)
echo
echo "Saved to $out (permissions: owner only)."
echo "Storage FILES are not in a database dump; see DEV_ENVIRONMENT_PLAN.md section 4.3."
echo "Auth settings (URLs, templates, SMTP, providers) are not in a dump; see section 4.2."
if [[ $fail -ne 0 ]]; then echo "One or more checks FAILED: do not rely on this backup." >&2; exit 1; fi
