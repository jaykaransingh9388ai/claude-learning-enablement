#!/usr/bin/env bash
# Claude Learning Hub: tests for supabase/reports/schema_comparison.sql and
# scripts/compare-schema-reports.sh, run ONLY against a throwaway local container
# (scripts/tests/local-supabase-stack.sh: official Supabase Postgres + Auth images, 127.0.0.1).
# It never connects to a Supabase project.
#
# Method: the database gets the initial schema and Phase 2. A baseline report is taken. Each case then
# makes ONE change inside a transaction, takes the report inside that same transaction, and rolls back,
# so every case starts from the same database. The report is compared with the baseline and the test
# checks the exact number of DIFF lines and that the expected object is named.
#
# Trigger cases (schema_comparison.sql trigger section):
#   T1  custom trigger on auth.users, function in schema auth              -> 2 DIFF (trigger + trigger_function)
#   T2  custom trigger on another Auth table (auth.identities), fn in auth -> 2 DIFF (trigger + trigger_function)
#   T3  custom trigger on storage.objects, function in public              -> 3 DIFF (trigger, plus the
#       new function and its privileges)
#   T4  Storage-service trigger: storage table owned by supabase_storage_admin, function in schema
#       storage owned by supabase_storage_admin                            -> 0 DIFF (exempt)
#   T5  trigger on storage.objects, function in schema storage but owned by supabase_admin -> 2 DIFF
#   T6  trigger on storage.objects, function in schema storage owned by supabase_storage_admin, but
#       on a storage table NOT owned by supabase_storage_admin            -> 2 DIFF (+ trigger_function)
#   T7  internal triggers: adding a foreign key on an existing column creates internal triggers;
#       only the constraint may differ                                     -> 1 DIFF (constraint)
#       and the baseline report lists no internal trigger although the database has some
#   T8  existing trigger on auth.users disabled                            -> 1 DIFF (enabled state)
#   T9  existing trigger on auth.users dropped                             -> 1 DIFF (only in baseline)
#   T10 existing public trigger redefined (BEFORE UPDATE -> BEFORE INSERT OR UPDATE) -> 1 DIFF
# Trigger-function cases (two reports in ONE rolled-back transaction: after a setup, then after a change):
#   U1  custom trigger on auth.users, function in auth: function BODY changes      -> 1 DIFF (trigger_function)
#   U2  custom trigger on storage.objects, function in storage (not the Storage service's): body changes -> 1 DIFF
#   U3  the same two triggers and functions, nothing changed                         -> 0 DIFF
#   U4  setup only, compared with the baseline: both triggers AND both functions listed -> 4 DIFF
#   U5  auth trigger function made SECURITY DEFINER                                 -> 1 DIFF
#   U6  auth trigger function owner changed                                         -> 1 DIFF
#   U7  auth trigger function EXECUTE revoked from PUBLIC                           -> 1 DIFF
#   U8  auth trigger function gets SET search_path                                  -> 1 DIFF
#   U9  public function called by the auth.users trigger (handle_new_user) changes  -> 1 DIFF (function)
# Platform-managed functions:
#   P1  the Storage service's own trigger function (exempt trigger) changes body    -> 0 DIFF
#   P2  an Auth service function not called by any listed trigger (auth.uid) changes -> 0 DIFF
#   P3  the baseline lists no trigger_function and no auth./storage. function       -> 0 rows
# Same-database cases:
#   S0  two reports of the unchanged database (as supabase_admin and as postgres) -> 0 DIFF
# Regression cases (the earlier detection test, now one change per case):
#   G1 index   G2 column default   G3 check constraint   G4 view (4 DIFF: view, relation, column,
#   privileges)   G5 sequence (3 DIFF: sequence, relation, privileges)   G6 sequence increment
#   G7 table grant   G8 public trigger   G9 RLS disabled   G10 CREATE on schema public
#   RB  Phase 2 applied and rolled back vs the database before Phase 2       -> 0 DIFF
#
# Credentials: the local database password and JWT secret are random for each run. No users or real
# addresses are created.
# Retention (CLH_TEST_RETAIN): failures (default) deletes the run folder unless a case failed; none
# always deletes it; all always keeps it (path printed). Only the folder this run created is deleted.
# Usage: scripts/tests/test-schema-comparison.sh   (needs Docker, psql, python3)
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/../.." && pwd)"
stack="$here/local-supabase-stack.sh"; cmp="$root/scripts/compare-schema-reports.sh"
report_sql="${REPORT_SQL:-$root/supabase/reports/schema_comparison.sql}"   # REPORT_SQL=<file> tests another version
RUN_ID="$$-$(python3 -I -c 'import secrets, string; a = string.ascii_lowercase + string.digits; print("".join(secrets.choice(a) for _ in range(8)))')"
[[ "$RUN_ID" =~ ^[0-9]+-[a-z0-9]{8}$ ]] || { echo "could not create a run id" >&2; exit 1; }
read -r DB_PORT AUTH_PORT <<<"$(python3 -I -c '
import socket
s = [socket.socket() for _ in range(2)]
[x.bind(("127.0.0.1", 0)) for x in s]
print(" ".join(str(x.getsockname()[1]) for x in s))')"
RETAIN="${CLH_TEST_RETAIN:-failures}"
[[ "$RETAIN" =~ ^(failures|none|all)$ ]] || { echo "CLH_TEST_RETAIN must be failures, none or all" >&2; exit 2; }
rand() { python3 -I -c 'import secrets, string, sys; a = string.ascii_letters + string.digits; print("".join(secrets.choice(a) for _ in range(int(sys.argv[1]))))' "$1"; }
export CLH_LOCAL_DB_PASSWORD="$(rand 24)" CLH_LOCAL_JWT_SECRET="$(rand 48)"
N="clh-sctest-$RUN_ID"; URL="postgresql://postgres:$CLH_LOCAL_DB_PASSWORD@127.0.0.1:$DB_PORT/postgres"
work="$(mktemp -d "${TMPDIR:-/tmp}/clh-schema-test.XXXXXXXX")" || exit 1
pass=0; fail=0; finished=0; declare -a RESULTS
cleanup() {
  "$stack" down "$N" >/dev/null 2>&1
  local keep=0
  case "$RETAIN" in all) keep=1 ;; failures) [[ $fail -eq 0 && $finished -eq 1 ]] || keep=1 ;; esac
  if [[ $keep -eq 0 && -d "$work" && "$work" == "${TMPDIR:-/tmp}"/clh-schema-test.* ]]; then rm -rf -- "$work"
  elif [[ -d "$work" ]]; then echo "reports and diffs kept in $work (CLH_TEST_RETAIN=$RETAIN)"; fi
  return 0
}
trap cleanup EXIT

admin() { docker exec -i "$N-db" psql -q -X -v ON_ERROR_STOP=1 -U supabase_admin -d postgres "$@"; }
# rep <change SQL>: the report, taken inside a transaction that first applies the change, then rolled back.
rep() {
  { echo "begin;"; echo '\o /dev/null'; printf '%s\n' "$1"; echo "reset role;"; echo '\o'
    echo "set search_path = '';"; cat "$report_sql"; echo; echo "rollback;"; } \
  | docker exec -i "$N-db" psql -X -q -tA -F $'\t' -v ON_ERROR_STOP=1 -U supabase_admin -d postgres
}
check() {  # check <case> <description> <expected DIFF count> <change SQL> [text the diff must contain ...]
  local c="$1" what="$2" want="$3" sql="$4"; shift 4
  local ok=1 n
  if ! rep "$sql" > "$work/$c.tsv" 2> "$work/$c.err"; then
    fail=$((fail+1)); echo "$c  TEST FAILED  (change or report failed: $(head -1 "$work/$c.err"))"
    RESULTS+=("$c|$what|$want DIFF|error|TEST FAILED"); return
  fi
  "$cmp" "$work/base.tsv" "$work/$c.tsv" > "$work/$c.diff"
  n="$(grep -c '^DIFF' "$work/$c.diff")"
  [[ "$n" == "$want" ]] || ok=0
  for m in "$@"; do grep -qF -- "$m" "$work/$c.diff" || ok=0; done
  if [[ $ok -eq 1 ]]; then pass=$((pass+1)); st=PASS; else fail=$((fail+1)); st="TEST FAILED"; fi
  printf '%-4s %-11s expected %s DIFF, got %s  %s\n' "$c" "$st" "$want" "$n" "$what"
  grep '^DIFF' "$work/$c.diff" | cut -c1-160 | sed 's/^/        /'
  RESULTS+=("$c|$what|$want DIFF|$n DIFF|$st")
}
# rep2 <setup SQL> <change SQL>: two reports from one transaction (after setup; after setup+change).
rep2() {
  { echo "begin;"; echo '\o /dev/null'; printf '%s\n' "$1"; echo "reset role;"; echo '\o'
    echo "set search_path = '';"; cat "$report_sql"; echo; echo "reset search_path;"
    echo '\echo ===SPLIT==='; echo '\o /dev/null'; printf '%s\n' "$2"; echo "reset role;"; echo '\o'
    echo "set search_path = '';"; cat "$report_sql"; echo; echo "rollback;"; } \
  | docker exec -i "$N-db" psql -X -q -tA -F $'\t' -v ON_ERROR_STOP=1 -U supabase_admin -d postgres
}
check2() {  # check2 <case> <description> <expected DIFF count> <setup SQL> <change SQL> [text the diff must contain ...]
  local c="$1" what="$2" want="$3" setup="$4" sql="$5"; shift 5
  local ok=1 n
  if ! rep2 "$setup" "$sql" > "$work/$c.both" 2> "$work/$c.err"; then
    fail=$((fail+1)); echo "$c  TEST FAILED  (setup, change or report failed: $(head -1 "$work/$c.err"))"
    RESULTS+=("$c|$what|$want DIFF|error|TEST FAILED"); return
  fi
  awk '/^===SPLIT===$/{exit} {print}' "$work/$c.both" > "$work/$c.a.tsv"
  awk 'f{print} /^===SPLIT===$/{f=1}' "$work/$c.both" > "$work/$c.b.tsv"
  [[ -s "$work/$c.a.tsv" && -s "$work/$c.b.tsv" ]] || ok=0
  "$cmp" "$work/$c.a.tsv" "$work/$c.b.tsv" > "$work/$c.diff"
  n="$(grep -c '^DIFF' "$work/$c.diff")"
  [[ "$n" == "$want" ]] || ok=0
  for m in "$@"; do grep -qF -- "$m" "$work/$c.diff" || ok=0; done
  if [[ $ok -eq 1 ]]; then pass=$((pass+1)); st=PASS; else fail=$((fail+1)); st="TEST FAILED"; fi
  printf '%-4s %-11s expected %s DIFF, got %s  %s\n' "$c" "$st" "$want" "$n" "$what"
  grep -A2 '^DIFF' "$work/$c.diff" | cut -c1-170 | sed 's/^/        /'
  RESULTS+=("$c|$what|$want DIFF|$n DIFF|$st")
}
record() {  # record <case> <description> <expected> <actual> <ok 0|1>
  if [[ $5 -eq 1 ]]; then pass=$((pass+1)); st=PASS; else fail=$((fail+1)); st="TEST FAILED"; fi
  printf '%-4s %-11s %s: expected %s, got %s\n' "$1" "$st" "$2" "$3" "$4"; RESULTS+=("$1|$2|$3|$4|$st")
}

echo "Local test only. Run $RUN_ID: container $N-*, database port $DB_PORT"
timeout 300 "$stack" up "$N" "$DB_PORT" "$AUTH_PORT" --emulate-storage >/dev/null || { echo "stack failed"; exit 1; }
psql "$URL" -q -X -v ON_ERROR_STOP=1 -f "$root/supabase/migrations/202612100001_initial_schema.sql" >/dev/null 2>&1 || { echo "initial schema failed"; exit 1; }
rep "" > "$work/before_phase2.tsv" || { echo "report failed"; exit 1; }
psql "$URL" -q -X -v ON_ERROR_STOP=1 -f "$root/supabase/migrations/202612110001_phase2_security_hardening.sql" >/dev/null 2>&1 || { echo "phase 2 failed"; exit 1; }
psql "$URL" -q -X -v ON_ERROR_STOP=1 -f "$root/supabase/rollback/202612110001_phase2_security_hardening_down.sql" >/dev/null 2>&1 || { echo "rollback failed"; exit 1; }
rep "" > "$work/after_rollback.tsv" || { echo "report failed"; exit 1; }
"$cmp" "$work/before_phase2.tsv" "$work/after_rollback.tsv" > "$work/RB.diff"; rb=$?
record RB "Phase 2 applied + rolled back vs before Phase 2" "0 DIFF" "$(tail -1 "$work/RB.diff")" "$([[ $rb -eq 0 ]] && echo 1 || echo 0)"
psql "$URL" -q -X -v ON_ERROR_STOP=1 -f "$root/supabase/migrations/202612110001_phase2_security_hardening.sql" >/dev/null 2>&1 || { echo "phase 2 re-apply failed"; exit 1; }

# Baseline, and the same database reported a second time as a different user.
rep "" > "$work/base.tsv" || { echo "report failed"; exit 1; }
PGOPTIONS="-c search_path=" psql "$URL" -X -q -tA -F $'\t' -v ON_ERROR_STOP=1 -f "$report_sql" > "$work/base_postgres.tsv" || { echo "report failed"; exit 1; }
"$cmp" "$work/base.tsv" "$work/base_postgres.tsv" > "$work/S0.diff"; s0=$?
record S0 "same database, two reports (supabase_admin, postgres)" "0 DIFF" "$(tail -1 "$work/S0.diff")" "$([[ $s0 -eq 0 ]] && echo 1 || echo 0)"
echo "baseline: $(wc -l < "$work/base.tsv") objects, of which triggers:"; grep '^trigger' "$work/base.tsv" | cut -f2 | sed 's/^/        /'

# --- trigger cases
check T1 "custom trigger on auth.users, function in auth" 2 \
  "create function auth.t1_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t1_custom after insert on auth.users for each row execute function auth.t1_fn();" \
  "only in B   trigger auth.users.t1_custom" "only in B   trigger_function auth.t1_fn()"
check T2 "custom trigger on auth.identities, function in auth" 2 \
  "create function auth.t2_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t2_custom after insert on auth.identities for each row execute function auth.t2_fn();" \
  "only in B   trigger auth.identities.t2_custom" "only in B   trigger_function auth.t2_fn()"
check T3 "custom trigger on storage.objects, function in public" 3 \
  "create function public.t3_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t3_custom before update on storage.objects for each row execute function public.t3_fn();" \
  "only in B   trigger storage.objects.t3_custom" "only in B   function t3_fn()"
check T4 "Storage-service-shaped trigger on storage.objects (exempt)" 0 \
  "set role supabase_storage_admin; create function storage.t4_service_touch() returns trigger language plpgsql as 'begin return new; end'; create trigger t4_service_touch before update on storage.objects for each row execute function storage.t4_service_touch();"
check T5 "trigger on storage.objects, function in storage owned by supabase_admin" 2 \
  "create function storage.t5_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t5_custom before update on storage.objects for each row execute function storage.t5_fn();" \
  "only in B   trigger storage.objects.t5_custom" "only in B   trigger_function storage.t5_fn()"
check T6 "service-owned storage function, but on a storage table not owned by supabase_storage_admin" 2 \
  "create table storage.t6_extra (id int); set role supabase_storage_admin; create function storage.t6_fn() returns trigger language plpgsql as 'begin return new; end'; reset role; create trigger t6_custom before update on storage.t6_extra for each row execute function storage.t6_fn();" \
  "only in B   trigger storage.t6_extra.t6_custom" "only in B   trigger_function storage.t6_fn()"
check T7 "foreign key added (creates internal triggers): only the constraint differs" 1 \
  "alter table public.lessons add constraint t7_fk foreign key (module_id) references public.modules(id);" \
  "only in B   constraint lessons.t7_fk"
# T7 also: the database has internal triggers, the report lists none of them.
internal="$(admin -tA -c "select count(*) from pg_trigger t join pg_class c on c.oid = t.tgrelid where t.tgisinternal and c.relnamespace in ('public'::regnamespace, 'auth'::regnamespace, 'storage'::regnamespace)")"
listed="$(grep -c $'^trigger\t.*RI_ConstraintTrigger' "$work/base.tsv")"
record T7b "internal triggers in database / listed in report" "more than 0 / 0" "$internal / $listed" "$([[ "$internal" -gt 0 && "$listed" -eq 0 ]] && echo 1 || echo 0)"
check T8 "existing trigger on auth.users disabled" 1 \
  "alter table auth.users disable trigger on_auth_user_created;" \
  "changed     trigger auth.users.on_auth_user_created"
check T9 "existing trigger on auth.users dropped" 1 \
  "drop trigger on_auth_user_created on auth.users;" \
  "only in A   trigger auth.users.on_auth_user_created"
check T10 "existing public trigger redefined" 1 \
  "drop trigger courses_set_updated_at on public.courses; create trigger courses_set_updated_at before insert or update on public.courses for each row execute function public.set_updated_at();" \
  "changed     trigger public.courses.courses_set_updated_at"

# --- trigger-function cases
FN_SETUP="create function auth.u_fn() returns trigger language plpgsql as 'begin return new; end';
create trigger u_auth_custom after insert on auth.users for each row execute function auth.u_fn();
create function storage.u_fn() returns trigger language plpgsql as 'begin return new; end';
create trigger u_storage_custom before update on storage.objects for each row execute function storage.u_fn();"
check2 U1 "auth trigger function body changed (trigger unchanged)" 1 "$FN_SETUP" \
  "create or replace function auth.u_fn() returns trigger language plpgsql as 'begin new.raw_app_meta_data := new.raw_app_meta_data; return new; end';" \
  "changed     trigger_function auth.u_fn()"
check2 U2 "storage trigger function body changed (trigger unchanged)" 1 "$FN_SETUP" \
  "create or replace function storage.u_fn() returns trigger language plpgsql as 'begin new.metadata := new.metadata; return new; end';" \
  "changed     trigger_function storage.u_fn()"
check2 U3 "same triggers and functions, nothing changed" 0 "$FN_SETUP" ""
check U4 "setup vs baseline: triggers and their functions are listed" 4 "$FN_SETUP" \
  "only in B   trigger auth.users.u_auth_custom" "only in B   trigger_function auth.u_fn()" \
  "only in B   trigger storage.objects.u_storage_custom" "only in B   trigger_function storage.u_fn()"
check2 U5 "auth trigger function made SECURITY DEFINER" 1 "$FN_SETUP" "alter function auth.u_fn() security definer;" \
  "changed     trigger_function auth.u_fn()"
check2 U6 "auth trigger function owner changed" 1 "$FN_SETUP" "alter function auth.u_fn() owner to postgres;" \
  "changed     trigger_function auth.u_fn()"
check2 U7 "auth trigger function EXECUTE revoked from PUBLIC" 1 "$FN_SETUP" "revoke execute on function auth.u_fn() from public;" \
  "changed     trigger_function auth.u_fn()"
check2 U8 "auth trigger function SET search_path added" 1 "$FN_SETUP" "alter function auth.u_fn() set search_path = '';" \
  "changed     trigger_function auth.u_fn()"
check U9 "public function called by the auth.users trigger changed" 1 \
  "create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = '' as 'begin return new; end';" \
  "changed     function handle_new_user()"
P1_SETUP="set role supabase_storage_admin;
create function storage.p1_service_touch() returns trigger language plpgsql as 'begin return new; end';
create trigger p1_service_touch before update on storage.objects for each row execute function storage.p1_service_touch();"
check2 P1 "Storage service's own trigger function body changed" 0 "$P1_SETUP" \
  "set role supabase_storage_admin; create or replace function storage.p1_service_touch() returns trigger language plpgsql as 'begin new.metadata := new.metadata; return new; end';"
check P2 "Auth service function not called by a listed trigger (auth.uid) changed" 0 \
  "create or replace function auth.uid() returns uuid language sql stable as \$\$ select null::uuid \$\$;"
p3="$(awk -F'\t' '$1=="trigger_function" || ($1 ~ /^function/ && $2 ~ /^(auth|storage)\./)' "$work/base.tsv" | wc -l)"
record P3 "baseline rows for trigger_function or auth./storage. functions" "0" "$p3" "$([[ "$p3" -eq 0 ]] && echo 1 || echo 0)"

# --- regression cases (one change each)
check G1 "index" 1 "create index g1_idx on public.courses (title);" "only in B   index g1_idx"
check G2 "column default" 1 "alter table public.courses alter column description set default 'x';" "changed     column courses.description"
check G3 "check constraint" 1 "alter table public.courses add constraint g3_chk check (length(title) < 500);" "only in B   constraint courses.g3_chk"
check G4 "view" 4 "create view public.g4_view with (security_invoker = true) as select id from public.courses;" "only in B   view g4_view"
check G5 "sequence" 3 "create sequence public.g5_seq;" "only in B   sequence g5_seq"
check G6 "sequence increment" 1 "alter sequence public.admin_role_events_id_seq increment by 2;" "changed     sequence"
check G7 "table grant" 1 "grant delete on public.courses to anon;" "changed     privilege"
check G8 "public trigger" 1 "create trigger g8_trg before update on public.modules for each row execute function public.set_updated_at();" "only in B   trigger public.modules.g8_trg"
check G9 "RLS disabled" 1 "alter table public.courses disable row level security;" "changed     relation"
check G10 "CREATE on schema public" 1 "grant create on schema public to anon;" "changed     schema_privilege public"

echo; echo "case | what | expected | actual | test"
for r in "${RESULTS[@]}"; do echo "$r" | sed 's/|/ | /g'; done
echo; echo "$pass passed, $fail failed"
finished=1
[[ $fail -eq 0 ]]
