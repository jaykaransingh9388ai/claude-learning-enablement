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
#   T1  custom trigger on auth.users, function in schema auth              -> 1 DIFF (trigger)
#   T2  custom trigger on another Auth table (auth.identities), fn in auth -> 1 DIFF (trigger)
#   T3  custom trigger on storage.objects, function in public              -> 3 DIFF (trigger, plus the
#       new function and its privileges)
#   T4  Storage-service trigger: storage table owned by supabase_storage_admin, function in schema
#       storage owned by supabase_storage_admin                            -> 0 DIFF (exempt)
#   T5  trigger on storage.objects, function in schema storage but owned by supabase_admin -> 1 DIFF
#   T6  trigger on storage.objects, function in schema storage owned by supabase_storage_admin, but
#       on a storage table NOT owned by supabase_storage_admin            -> 1 DIFF
#   T7  internal triggers: adding a foreign key on an existing column creates internal triggers;
#       only the constraint may differ                                     -> 1 DIFF (constraint)
#       and the baseline report lists no internal trigger although the database has some
#   T8  existing trigger on auth.users disabled                            -> 1 DIFF (enabled state)
#   T9  existing trigger on auth.users dropped                             -> 1 DIFF (only in baseline)
#   T10 existing public trigger redefined (BEFORE UPDATE -> BEFORE INSERT OR UPDATE) -> 1 DIFF
# Same-database cases:
#   S0  two reports of the unchanged database (as supabase_admin and as postgres) -> 0 DIFF
# Regression cases (the earlier detection test, now one change per case):
#   G1 index   G2 column default   G3 check constraint   G4 view (4 DIFF: view, relation, column,
#   privileges)   G5 sequence (3 DIFF: sequence, relation, privileges)   G6 sequence increment
#   G7 table grant   G8 public trigger   G9 RLS disabled   G10 CREATE on schema public
#   RB  Phase 2 applied and rolled back vs the database before Phase 2       -> 0 DIFF
#
# Usage: scripts/tests/test-schema-comparison.sh   (needs Docker, psql, python3)
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/../.." && pwd)"
stack="$here/local-supabase-stack.sh"; cmp="$root/scripts/compare-schema-reports.sh"
report_sql="${REPORT_SQL:-$root/supabase/reports/schema_comparison.sql}"   # REPORT_SQL=<file> tests another version
RUN_ID="$$-$(LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom | head -c 8)"
[[ "$RUN_ID" =~ ^[0-9]+-[a-z0-9]{8}$ ]] || { echo "could not create a run id" >&2; exit 1; }
read -r DB_PORT AUTH_PORT <<<"$(python3 -I -c '
import socket
s = [socket.socket() for _ in range(2)]
[x.bind(("127.0.0.1", 0)) for x in s]
print(" ".join(str(x.getsockname()[1]) for x in s))')"
N="clh-sctest-$RUN_ID"; URL="postgresql://postgres:localtestpw@127.0.0.1:$DB_PORT/postgres"
work="$(mktemp -d "${TMPDIR:-/tmp}/clh-schema-test.XXXXXXXX")" || exit 1
cleanup() { "$stack" down "$N" >/dev/null 2>&1; [[ "${KEEP:-0}" == 1 || "$work" != "${TMPDIR:-/tmp}"/clh-schema-test.* ]] || rm -rf -- "$work"; }
trap cleanup EXIT
pass=0; fail=0; declare -a RESULTS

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
check T1 "custom trigger on auth.users, function in auth" 1 \
  "create function auth.t1_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t1_custom after insert on auth.users for each row execute function auth.t1_fn();" \
  "only in B   trigger auth.users.t1_custom"
check T2 "custom trigger on auth.identities, function in auth" 1 \
  "create function auth.t2_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t2_custom after insert on auth.identities for each row execute function auth.t2_fn();" \
  "only in B   trigger auth.identities.t2_custom"
check T3 "custom trigger on storage.objects, function in public" 3 \
  "create function public.t3_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t3_custom before update on storage.objects for each row execute function public.t3_fn();" \
  "only in B   trigger storage.objects.t3_custom" "only in B   function t3_fn()"
check T4 "Storage-service-shaped trigger on storage.objects (exempt)" 0 \
  "set role supabase_storage_admin; create function storage.t4_service_touch() returns trigger language plpgsql as 'begin return new; end'; create trigger t4_service_touch before update on storage.objects for each row execute function storage.t4_service_touch();"
check T5 "trigger on storage.objects, function in storage owned by supabase_admin" 1 \
  "create function storage.t5_fn() returns trigger language plpgsql as 'begin return new; end'; create trigger t5_custom before update on storage.objects for each row execute function storage.t5_fn();" \
  "only in B   trigger storage.objects.t5_custom"
check T6 "service-owned storage function, but on a storage table not owned by supabase_storage_admin" 1 \
  "create table storage.t6_extra (id int); set role supabase_storage_admin; create function storage.t6_fn() returns trigger language plpgsql as 'begin return new; end'; reset role; create trigger t6_custom before update on storage.t6_extra for each row execute function storage.t6_fn();" \
  "only in B   trigger storage.t6_extra.t6_custom"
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
[[ $fail -eq 0 ]]
