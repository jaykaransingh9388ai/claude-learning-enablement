#!/usr/bin/env bash
# Claude Learning Hub: throwaway LOCAL Supabase database + Auth server for backup/restore and guard
# tests, from the official images (supabase/postgres and supabase/gotrue). Everything binds to
# 127.0.0.1. Use it when `supabase start` is not available; otherwise `supabase start` gives a fuller
# stack (REST, Storage, Studio).
# Credentials are throwaway and generated per stack: the database password (all roles) and the JWT
# secret are random unless CLH_LOCAL_DB_PASSWORD / CLH_LOCAL_JWT_SECRET are set (letters and digits,
# at least 16 / 32 characters). The connection string, password included, is printed by `up`.
#
# Usage:
#   scripts/tests/local-supabase-stack.sh up   <name> <db-port> <auth-port> [--emulate-storage]
#   scripts/tests/local-supabase-stack.sh down <name>
# --emulate-storage creates minimal stand-ins for storage.buckets/objects/migrations (normally
# created by the Storage service). They are for testing metadata backup only, not file storage.
set -euo pipefail
PG_IMAGE="${PG_IMAGE:-supabase/postgres:17.12.0.006}"
AUTH_IMAGE="${AUTH_IMAGE:-supabase/gotrue:v2.199.0}"
rand() { python3 -I -c 'import secrets, string, sys; a = string.ascii_letters + string.digits; print("".join(secrets.choice(a) for _ in range(int(sys.argv[1]))))' "$1"; }
PW="${CLH_LOCAL_DB_PASSWORD:-$(rand 24)}"
JWT="${CLH_LOCAL_JWT_SECRET:-$(rand 48)}"
[[ "$PW" =~ ^[A-Za-z0-9]{16,}$ ]] || { echo "CLH_LOCAL_DB_PASSWORD: letters and digits only, at least 16" >&2; exit 2; }
[[ "$JWT" =~ ^[A-Za-z0-9]{32,}$ ]] || { echo "CLH_LOCAL_JWT_SECRET: letters and digits only, at least 32" >&2; exit 2; }
cmd="${1:-}"; n="${2:-}"
[[ -n "$cmd" && "$n" =~ ^[a-z0-9-]+$ ]] || { sed -n '2,13p' "$0" >&2; exit 2; }
if [[ "$cmd" == down ]]; then
  docker rm -f -v "$n-auth" "$n-db" >/dev/null 2>&1 || true; docker network rm "$n-net" >/dev/null 2>&1 || true
  echo "$n removed"; exit 0
fi
[[ "$cmd" == up && "${3:-}" =~ ^[0-9]+$ && "${4:-}" =~ ^[0-9]+$ ]] || { echo "usage: up <name> <db-port> <auth-port> [--emulate-storage]" >&2; exit 2; }
docker network create "$n-net" >/dev/null
docker run -d --name "$n-db" --network "$n-net" --network-alias db -p "127.0.0.1:$3:5432" \
  -e POSTGRES_PASSWORD=$PW -e JWT_SECRET=$JWT -e JWT_EXP=3600 "$PG_IMAGE" >/dev/null
until docker exec "$n-db" pg_isready -U postgres -h localhost >/dev/null 2>&1; do sleep 1; done
sleep 5; until docker exec "$n-db" pg_isready -U postgres -h localhost >/dev/null 2>&1; do sleep 1; done
docker exec "$n-db" psql -q -U supabase_admin -d postgres -c "alter role supabase_auth_admin with password '$PW'; alter role authenticator with password '$PW'; alter role supabase_storage_admin with password '$PW'; alter role postgres with password '$PW';" >/dev/null
docker run -d --name "$n-auth" --network "$n-net" -p "127.0.0.1:$4:9999" \
  -e GOTRUE_API_HOST=0.0.0.0 -e GOTRUE_API_PORT=9999 -e API_EXTERNAL_URL="http://127.0.0.1:$4" \
  -e GOTRUE_DB_DRIVER=postgres -e GOTRUE_DB_DATABASE_URL="postgres://supabase_auth_admin:$PW@db:5432/postgres" \
  -e GOTRUE_SITE_URL=http://localhost:5173 -e GOTRUE_JWT_SECRET=$JWT -e GOTRUE_JWT_EXP=3600 \
  -e GOTRUE_JWT_AUD=authenticated -e GOTRUE_JWT_DEFAULT_GROUP_NAME=authenticated -e GOTRUE_JWT_ADMIN_ROLES=service_role \
  -e GOTRUE_DISABLE_SIGNUP=false -e GOTRUE_EXTERNAL_EMAIL_ENABLED=true -e GOTRUE_MAILER_AUTOCONFIRM=true \
  "$AUTH_IMAGE" >/dev/null
until curl -sf "http://127.0.0.1:$4/health" >/dev/null; do sleep 1; done
if [[ "${5:-}" == "--emulate-storage" ]]; then
  docker exec -i "$n-db" psql -q -v ON_ERROR_STOP=1 -U supabase_admin -d postgres <<'SQL'
create table storage.buckets (id text primary key, name text not null unique, owner uuid, public boolean default false, created_at timestamptz default now());
create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text references storage.buckets(id), name text, owner uuid, metadata jsonb, created_at timestamptz default now());
create table storage.migrations (id int primary key, name text);
alter table storage.buckets owner to supabase_storage_admin; alter table storage.objects owner to supabase_storage_admin; alter table storage.migrations owner to supabase_storage_admin;
grant all on storage.buckets, storage.objects to postgres;
alter table storage.objects enable row level security;
SQL
fi
echo "$n up: database postgresql://postgres:$PW@127.0.0.1:$3/postgres  auth http://127.0.0.1:$4"
