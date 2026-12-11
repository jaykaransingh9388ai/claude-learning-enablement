#!/usr/bin/env bash
# Claude Learning Hub: tests for scripts/supabase-restore-verify.sh, run ONLY against throwaway local
# containers (scripts/tests/local-supabase-stack.sh). It never connects to a Supabase project.
#
# It builds a local source database (initial schema + Phase 2, 3 users signed up through the local
# Auth server, course content, one Storage object row), takes real backups of it with
# scripts/supabase-backup.sh, and restores each into a fresh local target.
#
# Test data and credentials: the users have reserved .test addresses (learner.N@clh-restore.test,
# RFC 2606) and random passwords generated for this run and never printed or stored. The local
# database password and JWT secret are also random per run. No real person's address and no
# reusable credential is used. The fixture has NO administrator: Phase 2 only accepts the one
# designated (real) address as admin, so a valid admin cannot be created under a .test address
# without changing reviewed migration code. A7/A7b create their inconsistent admin states directly.
#
#   P0  untouched backup                                   -> must be DATABASE VERIFIED
#   R1  restored tables cannot be read, and every table is marked as changed during the backup
#       (the case where the old unconditional R[3]=PASS hid the read failure) -> must FAIL
#   R2  restored tables cannot be read                     -> must FAIL
#   R3  every table marked as changed during the backup (nothing can be asserted) -> must FAIL
#   A2  source user without a profile                      -> must FAIL (rule A2)
#   A3  source user without a role row                     -> must FAIL (rule A3)
#   A4  profile and role row of a non-existent user        -> must FAIL (rules A4, A5)
#   A7  a user allowlisted as admin but its role row is 'learner' -> must FAIL (rule A7)
#   A7b a user whose role row is 'admin' without an allowlist entry -> must FAIL (rule A7)
# Target-freshness cases: a good backup, but the local TARGET already holds something. Each must be
# REFUSED before anything is restored (exit 4, no RESULT line, target left without public.profiles):
#   F1 a row in auth.audit_log_entries         F6 an empty extra schema (clh_env)
#   F2 a row in auth.identities (no user)      F7 an extra trigger on auth.users
#   F3 a row in storage.buckets                F8 a policy on storage.objects
#   F4 a function in public (no tables)        F9 a custom role
#   F5 an enum type in public (no tables)     F10 a trigger on storage.objects whose function is in
#                                                  schema storage but NOT owned by supabase_storage_admin
# And one target that must still be ACCEPTED (and the restore VERIFIED):
#   F0 a trigger shaped like the Storage service's own (function in schema storage, owned by
#      supabase_storage_admin, on storage.objects), as a real `supabase start` stack has
# R1-R3 edit the manifests and then regenerate SHA256SUMS, as someone who edits the files would:
# checksums detect accidental damage, not deliberate edits, so section 3 must catch these itself.
#
# Files: every backup and every edited copy is written inside ONE new temporary folder made for this
# run (mktemp -d, mode 700), and the verifier outputs inside a second one (logs). The repository's
# backups/ folder is never read, written or deleted. What is kept at the end is chosen with
# CLH_TEST_RETAIN:
#   failures  (default) delete the run folder; keep the logs only if a case failed (path printed)
#   none      delete the run folder and the logs
#   logs      delete the run folder; always keep the logs
#   all       keep both (the run folder holds backups of the TEST database only)
# Only the two folders this run created are ever deleted (their exact mktemp paths are checked). Containers are named clh-rvtest-src-<run id>-* and
# clh-rvtest-tgt-<run id>-* (run id = process id + 8 random characters), on free local ports chosen
# per run; only this run's containers are removed, so simultaneous runs do not interfere.
#
# Requirements: Docker, psql, curl, python3, Supabase CLI >= 3 on PATH (backup method cli; set
# METHOD=pgdump to use pg_dump/pg_restore instead). VERIFIER=<path> tests another copy of the script.
# Usage: scripts/tests/test-restore-verify.sh [case ...]   (default: all cases)
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/../.." && pwd)"
stack="$here/local-supabase-stack.sh"
VERIFIER="${VERIFIER:-$root/scripts/supabase-restore-verify.sh}"
METHOD="${METHOD:-cli}"
RETAIN="${CLH_TEST_RETAIN:-failures}"
[[ "$RETAIN" =~ ^(failures|none|logs|all)$ ]] || { echo "CLH_TEST_RETAIN must be failures, none, logs or all" >&2; exit 2; }
rand() { python3 -I -c 'import secrets, string, sys; a = string.ascii_letters + string.digits; print("".join(secrets.choice(a) for _ in range(int(sys.argv[1]))))' "$1"; }
# Throwaway credentials for this run only (passed to local-supabase-stack.sh; never printed).
export CLH_LOCAL_DB_PASSWORD="$(rand 24)" CLH_LOCAL_JWT_SECRET="$(rand 48)"
# Per-run identity: unique container names and free local ports, so simultaneous runs cannot
# collide with, or stop, each other's containers.
RUN_ID="$$-$(python3 -I -c 'import secrets, string; a = string.ascii_lowercase + string.digits; print("".join(secrets.choice(a) for _ in range(8)))')"
[[ "$RUN_ID" =~ ^[0-9]+-[a-z0-9]{8}$ ]] || { echo "could not create a run id" >&2; exit 1; }
free_ports() {  # prints 4 distinct free TCP ports on 127.0.0.1
  python3 -I -c '
import socket
socks = []
for _ in range(4):
    s = socket.socket(); s.bind(("127.0.0.1", 0)); socks.append(s)
print(" ".join(str(s.getsockname()[1]) for s in socks))'
}
read -r SRC_PORT SRC_AUTH TGT_PORT TGT_AUTH <<<"$(free_ports)" || { echo "no free ports" >&2; exit 1; }
PW="$CLH_LOCAL_DB_PASSWORD"
SRC="postgresql://postgres:$PW@127.0.0.1:$SRC_PORT/postgres"
TGT="postgresql://postgres:$PW@127.0.0.1:$TGT_PORT/postgres"
cases=("$@"); [[ ${#cases[@]} -gt 0 ]] || cases=(P0 R1 R2 R3 A2 A3 A4 A7 A7b F0 F1 F2 F3 F4 F5 F6 F7 F8 F9 F10)
SRCN="clh-rvtest-src-$RUN_ID"; TGTN="clh-rvtest-tgt-$RUN_ID"
run="$(mktemp -d "${TMPDIR:-/tmp}/clh-restore-test.XXXXXXXX")" || exit 1
log="$(mktemp -d "${TMPDIR:-/tmp}/clh-restore-test-logs.XXXXXXXX")" || exit 1
mkdir -m 700 "$run/backups"
pass=0; fail=0; finished=0
cleanup() {
  "$stack" down "$TGTN" >/dev/null 2>&1; "$stack" down "$SRCN" >/dev/null 2>&1
  # Remove only the folders this run created (checked against the exact paths mktemp returned).
  if [[ "$RETAIN" != all && -d "$run" && "$run" == "${TMPDIR:-/tmp}"/clh-restore-test.* ]]; then rm -rf -- "$run"; fi
  local keep_logs=0
  case "$RETAIN" in
    logs|all) keep_logs=1 ;;
    failures) [[ $fail -eq 0 && $finished -eq 1 ]] || keep_logs=1 ;;
  esac
  if [[ $keep_logs -eq 0 && -d "$log" && "$log" == "${TMPDIR:-/tmp}"/clh-restore-test-logs.* ]]; then rm -rf -- "$log"
  elif [[ -d "$log" ]]; then echo "verifier outputs kept in $log (CLH_TEST_RETAIN=$RETAIN)"; fi
  [[ "$RETAIN" == all && -d "$run" ]] && echo "run folder kept in $run (CLH_TEST_RETAIN=all)"
  return 0
}
trap cleanup EXIT
declare -a RESULTS
# Every change to the source must succeed and be checked, or the test stops (a setup step that silently
# failed would test an unchanged backup and prove nothing).
admin_sql() { docker exec -i "$SRCN-db" psql -q -X -v ON_ERROR_STOP=1 -U supabase_admin -d postgres "$@" || { echo "SETUP FAILED: $*" >&2; exit 1; }; }
expect_src() {  # expect_src <label> <query that must return t>
  [[ "$(docker exec "$SRCN-db" psql -X -tA -U supabase_admin -d postgres -c "$2")" == t ]] || { echo "SETUP CHECK FAILED ($1): $2" >&2; exit 1; }
}
cd "$root"

setup_source() {
  "$stack" down "$SRCN" >/dev/null; timeout 300 "$stack" up "$SRCN" $SRC_PORT $SRC_AUTH --emulate-storage >/dev/null || exit 1
  psql "$SRC" -q -X -v ON_ERROR_STOP=1 -f supabase/migrations/202612100001_initial_schema.sql \
    -f supabase/migrations/202612110001_phase2_security_hardening.sql >/dev/null 2>&1 || { echo "migrations failed"; exit 1; }
  for e in learner.one@clh-restore.test learner.two@clh-restore.test learner.three@clh-restore.test; do
    # A random password per user, used once for sign-up and then discarded.
    curl -sf -X POST "http://127.0.0.1:$SRC_AUTH/signup" -H 'Content-Type: application/json' \
      -d "{\"email\":\"$e\",\"password\":\"$(rand 24)\"}" >/dev/null || { echo "signup failed"; exit 1; }
  done
  psql "$SRC" -q -X -v ON_ERROR_STOP=1 >/dev/null <<'SQL' || { echo "seed failed"; exit 1; }
insert into public.courses (id, slug, title, status) values ('11111111-0000-4000-8000-000000000001', 'basics', 'Basics', 'published');
insert into public.modules (id, course_id, slug, title, sort_order, status) values ('22222222-0000-4000-8000-000000000001', '11111111-0000-4000-8000-000000000001', 'm1', 'Module 1', 1, 'published');
insert into public.lessons (module_id, slug, title, sort_order, status) values ('22222222-0000-4000-8000-000000000001', 'l1', 'Lesson 1', 1, 'published');
insert into storage.buckets (id, name) values ('docs', 'docs');
insert into storage.objects (bucket_id, name) values ('docs', 'readme.txt');
SQL
}

backup() {  # backup <label> -> prints the folder (inside this run's own temporary folder)
  printf '%s\nlocal-test\n' "$SRC" | CLH_ALLOW_LOCAL_TEST_TARGET=1 timeout 600 \
    scripts/supabase-backup.sh --method "$METHOD" --label "$1" --ref local-test --out-dir "$run/backups" > "$log/$1.backup.log" 2>&1
  grep -q 'STATUS: WRITTEN' "$log/$1.backup.log" || { echo "backup $1 failed:" >&2; tail -5 "$log/$1.backup.log" >&2; exit 1; }
  local found=("$run/backups/$1"-*)
  [[ ${#found[@]} -eq 1 && -d "${found[0]}" ]] || { echo "backup $1: expected exactly one folder" >&2; exit 1; }
  echo "${found[0]}"
}

# Freshness cases: what to put into the target before the verifier runs, and what it must report.
declare -A FSQL FMUST
FSQL[F1]="insert into auth.audit_log_entries (id, payload) values (gen_random_uuid(), '{}')"; FMUST[F1]="rows  auth.audit_log_entries  1 rows"
FSQL[F2]="set session_replication_role = replica; insert into auth.identities (provider_id, user_id, identity_data, provider) values ('x', gen_random_uuid(), '{}', 'email')"; FMUST[F2]="rows  auth.identities  1 rows"
FSQL[F3]="insert into storage.buckets (id, name) values ('leftover', 'leftover')"; FMUST[F3]="rows  storage.buckets  1 rows"
FSQL[F4]="create function public.leftover() returns int language sql as 'select 1'"; FMUST[F4]="public  public.leftover()  function"
FSQL[F5]="create type public.leftover_kind as enum ('a')"; FMUST[F5]="public  public.leftover_kind  type (typtype e)"
FSQL[F6]="create schema clh_env"; FMUST[F6]="schema  clh_env  non-platform schema"
FSQL[F7]="create function auth.leftover_trg() returns trigger language plpgsql as 'begin return new; end'; create trigger leftover_trigger after insert on auth.users for each row execute function auth.leftover_trg()"; FMUST[F7]="trigger  auth.users: leftover_trigger"
FSQL[F8]="create policy leftover_policy on storage.objects for select using (true)"; FMUST[F8]="policy  storage.objects: leftover_policy"
FSQL[F9]="create role leftover_role"; FMUST[F9]="role  leftover_role  not a Supabase role"
FSQL[F10]="create function storage.leftover_touch() returns trigger language plpgsql as 'begin return new; end'; create trigger leftover_touch before update on storage.objects for each row execute function storage.leftover_touch()"; FMUST[F10]="trigger  storage.objects: leftover_touch"

verify_refused() {  # verify_refused <case> <backup dir>
  local c="$1" d="$2"
  "$stack" down "$TGTN" >/dev/null; timeout 300 "$stack" up "$TGTN" $TGT_PORT $TGT_AUTH --emulate-storage >/dev/null || exit 1
  docker exec -i "$TGTN-db" psql -q -X -v ON_ERROR_STOP=1 -U supabase_admin -d postgres -c "${FSQL[$c]}" >/dev/null \
    || { echo "SETUP FAILED: target $c" >&2; exit 1; }
  "$VERIFIER" "$d" --target-url "$TGT" > "$log/$c.out" 2>&1; rc=$?
  local got s3 restored ok=1
  got="$(grep -m1 '^RESULT:' "$log/$c.out")"; s3="$(awk '/^3\./{f=1} f&&/=> /{print $2; exit}' "$log/$c.out")"
  restored="$(docker exec "$TGTN-db" psql -X -tA -U supabase_admin -d postgres -c "select to_regclass('public.profiles') is not null")"
  [[ $rc -eq 4 && -z "$got" && "$restored" == f ]] || ok=0
  grep -qF -- "not fresh" "$log/$c.out" && grep -qF -- "${FMUST[$c]}" "$log/$c.out" || ok=0
  if [[ $ok -eq 1 ]]; then pass=$((pass+1)); st=PASS; else fail=$((fail+1)); st="TEST FAILED"; fi
  printf '%-4s %-11s section 3: %-5s exit %s  %s  (backup restored into target: %s)\n' "$c" "$st" "${s3:-none}" "$rc" "${got:-no RESULT}" "$( [[ $restored == t ]] && echo yes || echo no )"
  [[ $rc -eq 4 ]] && grep -E 'not fresh|^      ' "$log/$c.out" | sed 's/^ */        /'
  local actual; if [[ -n "$got" ]]; then actual="${got#RESULT: } (restored into the non-fresh target)"
  elif [[ $rc -eq 4 && "$restored" == f ]]; then actual="refused, nothing restored"; else actual="no RESULT line"; fi
  RESULTS+=("$c|REFUSED (exit 4)|$actual|$rc|${s3:-none}|$st")
}

resum() { (cd "$1" && find . -maxdepth 1 -type f ! -name SHA256SUMS ! -name MANIFEST.txt -printf '%f\n' | LC_ALL=C sort | xargs sha256sum -- > SHA256SUMS); }

tamper_manifest() {  # tamper_manifest <dir> <badcols 0|1> <allchanged 0|1>
  python3 -I - "$@" <<'PY'
import sys
d, badcols, allchanged = sys.argv[1], sys.argv[2] == "1", sys.argv[3] == "1"
def edit(name, f):
    rows = open(f"{d}/{name}").read().split("\n")
    out = []
    for r in rows:
        c = r.split("\t")
        if len(c) >= 5 and c[0] == "covered":
            c = f(c)
        out.append("\t".join(c))
    open(f"{d}/{name}", "w").write("\n".join(out))
if badcols:   # the restored tables cannot be read: a column that does not exist
    def bc(c):
        if c[1] == "public.courses": c[4] = c[4] + ', "no_such_column"'
        return c
    edit("manifest_before.tsv", bc); edit("manifest_after.tsv", bc)
if allchanged:  # every covered table looks changed during the backup
    def ac(c):
        c[2] = str(int(c[2]) + 1); return c
    edit("manifest_after.tsv", ac)
PY
  resum "$1"
}

verify() {  # verify <case> <dir> <expected RESULT prefix> [line that must appear] [SQL run in the target first]
  local c="$1" d="$2" want="$3" must="${4:-}" pre="${5:-}"
  "$stack" down "$TGTN" >/dev/null; timeout 300 "$stack" up "$TGTN" $TGT_PORT $TGT_AUTH --emulate-storage >/dev/null || exit 1
  if [[ -n "$pre" ]]; then docker exec -i "$TGTN-db" psql -q -X -v ON_ERROR_STOP=1 -U supabase_admin -d postgres -c "$pre" >/dev/null || { echo "SETUP FAILED: target $c" >&2; exit 1; }; fi
  "$VERIFIER" "$d" --target-url "$TGT" > "$log/$c.out" 2>&1; rc=$?
  local got s3; got="$(grep -m1 '^RESULT:' "$log/$c.out")"; s3="$(awk '/^3\./{f=1} f&&/=> /{print $2; exit}' "$log/$c.out")"
  local ok=1
  [[ "$got" == "RESULT: $want"* ]] || ok=0
  [[ -z "$must" ]] || grep -qF -- "$must" "$log/$c.out" || ok=0
  if [[ "$want" == FAIL* ]]; then [[ $rc -ne 0 && "$s3" == FAIL ]] || ok=0; else [[ $rc -eq 0 ]] || ok=0; fi
  if [[ $ok -eq 1 ]]; then pass=$((pass+1)); st=PASS; else fail=$((fail+1)); st="TEST FAILED"; fi
  printf '%-4s %-11s section 3: %-5s exit %s  %s\n' "$c" "$st" "${s3:-?}" "$rc" "$got"
  RESULTS+=("$c|$want|${got#RESULT: }|$rc|${s3:-none}|$st")
  grep -E 'FAIL: |account rules|A4 profiles|A7 admin' "$log/$c.out" | sed 's/^/        /'
}

echo "Local tests only (containers on 127.0.0.1). Verifier: $VERIFIER  method: $METHOD"
echo "Run $RUN_ID: containers $SRCN-*, $TGTN-*; ports src $SRC_PORT/$SRC_AUTH, target $TGT_PORT/$TGT_AUTH"
setup_source
base="$(backup t-base)" || { echo "SETUP FAILED: backup t-base" >&2; exit 1; }
for c in "${cases[@]}"; do
  case "$c" in
    P0) verify P0 "$base" "DATABASE VERIFIED" "A2 users without a profile 0" ;;
    R1|R2|R3)
      d="$run/edited-$c"; cp -a "$base" "$d"
      case "$c" in R1) tamper_manifest "$d" 1 1 ;; R2) tamper_manifest "$d" 1 0 ;; R3) tamper_manifest "$d" 0 1 ;; esac
      case "$c" in R3) m="no table could be asserted" ;; *) m="FAIL: could not read the restored tables" ;; esac
      verify "$c" "$d" FAIL "$m" ;;
    A2) admin_sql -c "delete from public.profiles where id = (select id from auth.users where email = 'learner.two@clh-restore.test')"
        expect_src A2 "select count(*) = 1 from auth.users u where not exists (select 1 from public.profiles p where p.id = u.id)"
        d="$(backup t-a2)" || { echo "SETUP FAILED: backup t-a2" >&2; exit 1; }
        admin_sql -c "insert into public.profiles (id) select id from auth.users where email = 'learner.two@clh-restore.test'"
        verify A2 "$d" FAIL "FAIL: A2: 1 users have no profile" ;;
    A3) admin_sql -c "delete from public.user_roles where user_id = (select id from auth.users where email = 'learner.two@clh-restore.test')"
        expect_src A3 "select count(*) = 1 from auth.users u where not exists (select 1 from public.user_roles r where r.user_id = u.id)"
        d="$(backup t-a3)" || { echo "SETUP FAILED: backup t-a3" >&2; exit 1; }
        admin_sql -c "insert into public.user_roles (user_id, role) select id, 'learner' from auth.users where email = 'learner.two@clh-restore.test'"
        verify A3 "$d" FAIL "FAIL: A3: 1 users have no role" ;;
    A4) admin_sql <<'SQL'
set session_replication_role = replica;
insert into public.profiles (id) values ('99999999-0000-4000-8000-000000000009');
insert into public.user_roles (user_id, role) values ('99999999-0000-4000-8000-000000000009', 'learner');
SQL
        expect_src A4 "select count(*) = 1 from public.profiles p where not exists (select 1 from auth.users u where u.id = p.id)"
        d="$(backup t-a4)" || { echo "SETUP FAILED: backup t-a4" >&2; exit 1; }
        admin_sql -c "delete from public.user_roles where user_id = '99999999-0000-4000-8000-000000000009'; delete from public.profiles where id = '99999999-0000-4000-8000-000000000009'"
        verify A4 "$d" FAIL "FAIL: A4: 1 profiles belong to no user" ;;
    A7) admin_sql -c "set session_replication_role = replica; insert into public.admin_allowlist (user_id, granted_by) select id, 'test A7' from auth.users where email = 'learner.one@clh-restore.test'"
        expect_src A7 "select (select count(*) from public.admin_allowlist) = 1 and (select count(*) from public.user_roles where role = 'admin') = 0"
        d="$(backup t-a7)" || { echo "SETUP FAILED: backup t-a7" >&2; exit 1; }
        admin_sql -c "set session_replication_role = replica; delete from public.admin_allowlist"
        verify A7 "$d" FAIL "FAIL: A7: 1 mismatches" ;;
    A7b) admin_sql -c "set session_replication_role = replica; update public.user_roles set role = 'admin' where user_id = (select id from auth.users where email = 'learner.one@clh-restore.test')"
        expect_src A7b "select (select u.email from public.user_roles r join auth.users u on u.id = r.user_id where r.role = 'admin') = 'learner.one@clh-restore.test' and not exists (select 1 from public.admin_allowlist)"
        d="$(backup t-a7b)" || { echo "SETUP FAILED: backup t-a7b" >&2; exit 1; }
        admin_sql -c "set session_replication_role = replica; update public.user_roles set role = 'learner' where user_id = (select id from auth.users where email = 'learner.one@clh-restore.test')"
        verify A7b "$d" FAIL "FAIL: A7: 1 mismatches" ;;
    F0) verify F0 "$base" "DATABASE VERIFIED" "target is fresh" \
          "set role supabase_storage_admin; create function storage.service_like_touch() returns trigger language plpgsql as 'begin return new; end'; create trigger service_like_touch before update on storage.objects for each row execute function storage.service_like_touch()" ;;
    F[1-9]|F10) verify_refused "$c" "$base" ;;
    *) echo "unknown case $c"; fail=$((fail+1)) ;;
  esac
done
echo; echo "case | expected | actual RESULT | exit | section 3 | test"
for r in "${RESULTS[@]}"; do echo "$r" | sed 's/|/ | /g'; done
echo; echo "$pass passed, $fail failed"
finished=1
[[ $fail -eq 0 ]]
