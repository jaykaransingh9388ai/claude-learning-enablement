-- =============================================================================
-- Stage D role and privilege tests (development only; never production)
-- =============================================================================
-- Run AFTER a Stage D file, as postgres. Everything runs in ONE transaction that ends in ROLLBACK:
-- no table, function, schema or setting created here is kept.
-- Complements supabase/tests/phase2_security_tests.sql (learner/admin behaviour, 97 checks); this file
-- covers what that suite does not: privileges RLS cannot control, on all 14 tables; effective
-- privileges (has_*_privilege, which includes role membership); future objects in public and in other
-- schemas (D-OPT-1); and CREATE on schema public.
-- Test ids follow supabase/review/STAGE_D_TEST_PLAN.md. Every check prints "PASS ..."; the first
-- failure stops the run with "FAIL ...". Expected errors must match BOTH the SQLSTATE and the message.
-- Status: prepared for the local rehearsal. NOT yet executed anywhere.
-- =============================================================================

begin;

create schema stage_d_tests;
grant usage on schema stage_d_tests to anon, authenticated;

create function stage_d_tests.check(p_ok boolean, p_label text) returns void language plpgsql as $$
begin
  if coalesce(p_ok, false) then raise notice 'PASS  %', p_label;
  else raise exception 'FAIL  %', p_label; end if;
end;
$$;

-- One statement must fail with this SQLSTATE and a message LIKE the pattern; anything else is a FAIL.
create function stage_d_tests.fails(p_sql text, p_sqlstate text, p_like text) returns text language plpgsql as $$
declare v_state text; v_msg text;
begin
  begin
    execute p_sql;
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    if v_state = p_sqlstate and v_msg like p_like then return null; end if;
    return format('expected %s "%s", got %s "%s"', p_sqlstate, p_like, v_state, v_msg);
  end;
  return 'expected an error, but the statement succeeded';
end;
$$;

-- One statement must succeed; its effects (and locks) are undone at once with a subtransaction rollback.
create function stage_d_tests.succeeds(p_sql text) returns text language plpgsql as $$
declare v_state text; v_msg text;
begin
  begin
    execute p_sql;
    raise exception using errcode = 'P0D01', message = 'stage_d_tests: undo';
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    if v_state = 'P0D01' then return null; end if;
    return format('expected success, got %s "%s"', v_state, v_msg);
  end;
end;
$$;

-- Function grants are explicit: under D-OPT-1 = yes nothing here would be executable otherwise.
grant execute on all functions in schema stage_d_tests to anon, authenticated;

-- ---------------------------------------------------------------------------
-- T. Self-tests of the helpers (a wrong outcome can never count as a pass)
-- ---------------------------------------------------------------------------
select stage_d_tests.check(stage_d_tests.fails('selec 1', '42501', 'permission denied%') like 'expected 42501%got 42601%',
  'T1 fails(): a syntax error is not a pass');
select stage_d_tests.check(stage_d_tests.fails('select 1', '42501', 'permission denied%') = 'expected an error, but the statement succeeded',
  'T2 fails(): a successful statement is not a pass');
select stage_d_tests.check(stage_d_tests.succeeds('select 1/0') like 'expected success, got 22012%',
  'T3 succeeds(): an error is not a pass');
select stage_d_tests.check(stage_d_tests.succeeds('select 1') is null, 'T4 succeeds(): a successful statement passes');

-- ---------------------------------------------------------------------------
-- D-T4, D-T5, D-T7: as anon and as authenticated, on all 14 tables
-- ---------------------------------------------------------------------------
create table stage_d_tests.tables (t text primary key, authenticated_writes boolean not null);
insert into stage_d_tests.tables values
  ('admin_allowlist', false), ('admin_role_events', false), ('certificates', false), ('courses', true),
  ('lesson_progress', false), ('lessons', true), ('modules', true), ('profiles', false),
  ('quiz_answer_keys', true), ('quiz_attempts', false), ('quiz_options', true), ('quiz_questions', true),
  ('quizzes', true), ('user_roles', false);
grant select on stage_d_tests.tables to anon, authenticated;

select stage_d_tests.check((select count(*) from stage_d_tests.tables) = 14
  and (select count(*) from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r') = 14
  and not exists (select 1 from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind = 'r'
                  and c.relname not in (select t from stage_d_tests.tables)),
  'D-T0 the test list is exactly the 14 tables in public');

create function stage_d_tests.role_matrix(p_role text) returns void language plpgsql as $$
declare r record; v text; n int := 0;
begin
  for r in select t, authenticated_writes from stage_d_tests.tables order by t loop
    v := stage_d_tests.fails(format('truncate table public.%I cascade', r.t), '42501', 'permission denied for table %');
    if v is not null then raise exception 'FAIL  D-T4 % truncate %: %', p_role, r.t, v; end if;
    v := stage_d_tests.fails(format('create trigger d_t5 before update on public.%I for each row execute function public.set_updated_at()', r.t),
                             '42501', 'permission denied for table %');
    if v is not null then raise exception 'FAIL  D-T5 % create trigger on %: %', p_role, r.t, v; end if;
    if p_role = 'authenticated' and r.authenticated_writes then
      -- Residual F2: table-level INSERT/UPDATE/DELETE allows LOCK in PostgreSQL. Must be exactly these 7.
      v := stage_d_tests.succeeds(format('lock table public.%I in access exclusive mode', r.t));
      if v is not null then raise exception 'FAIL  D-T7 % lock % (residual F2 expected to succeed): %', p_role, r.t, v; end if;
    else
      v := stage_d_tests.fails(format('lock table public.%I in access exclusive mode', r.t), '42501', 'permission denied for table %');
      if v is not null then raise exception 'FAIL  D-T7 % lock %: %', p_role, r.t, v; end if;
    end if;
    n := n + 1;
  end loop;
  raise notice 'PASS  D-T4/D-T5/D-T7 as %: TRUNCATE CASCADE and CREATE TRIGGER refused on % tables; LOCK refused except the residual-F2 tables', p_role, n;
end;
$$;
grant execute on function stage_d_tests.role_matrix(text) to anon, authenticated;

select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;
select stage_d_tests.role_matrix('anon');
reset role;

select set_config('request.jwt.claims', '{"role":"authenticated","sub":"00000000-0000-4000-8000-00000000d001"}', true);
set local role authenticated;
select stage_d_tests.role_matrix('authenticated');
-- D-T12d: the browser roles cannot create objects in public.
select stage_d_tests.check(stage_d_tests.fails('create table public.d_t12d(id int)', '42501', 'permission denied for schema public') is null,
  'D-T12d authenticated: CREATE TABLE in public refused');
reset role;
select set_config('request.jwt.claims', '', true);

-- ---------------------------------------------------------------------------
-- D-T6 and D-T7a: EFFECTIVE table privileges (has_table_privilege includes role membership),
-- for anon and authenticated, 8 privilege types x 14 tables. Expected = Phase 2 section 1 and 7.
-- ANALYZE/VACUUM: a denied ANALYZE is only a WARNING and VACUUM cannot run in a transaction block,
-- so MAINTAIN is checked here as a privilege.
-- ---------------------------------------------------------------------------
do $$
declare
  v_bad text;
  v_expected text[] := array[
    'admin_allowlist authenticated SELECT', 'admin_role_events authenticated SELECT', 'certificates authenticated SELECT',
    'courses anon SELECT', 'courses authenticated DELETE', 'courses authenticated INSERT', 'courses authenticated SELECT', 'courses authenticated UPDATE',
    'lesson_progress authenticated SELECT',
    'lessons anon SELECT', 'lessons authenticated DELETE', 'lessons authenticated INSERT', 'lessons authenticated SELECT', 'lessons authenticated UPDATE',
    'modules anon SELECT', 'modules authenticated DELETE', 'modules authenticated INSERT', 'modules authenticated SELECT', 'modules authenticated UPDATE',
    'profiles authenticated SELECT',
    'quiz_answer_keys authenticated DELETE', 'quiz_answer_keys authenticated INSERT', 'quiz_answer_keys authenticated SELECT', 'quiz_answer_keys authenticated UPDATE',
    'quiz_attempts authenticated SELECT',
    'quiz_options anon SELECT', 'quiz_options authenticated DELETE', 'quiz_options authenticated INSERT', 'quiz_options authenticated SELECT', 'quiz_options authenticated UPDATE',
    'quiz_questions anon SELECT', 'quiz_questions authenticated DELETE', 'quiz_questions authenticated INSERT', 'quiz_questions authenticated SELECT', 'quiz_questions authenticated UPDATE',
    'quizzes anon SELECT', 'quizzes authenticated DELETE', 'quizzes authenticated INSERT', 'quizzes authenticated SELECT', 'quizzes authenticated UPDATE',
    'user_roles authenticated SELECT'];
begin
  select string_agg(e || case when is_true then ' (unexpectedly held)' else ' (missing)' end, '; ' order by e) into v_bad
  from (
    select t.t || ' ' || r.r || ' ' || p.p as e, has_table_privilege(r.r, 'public.' || quote_ident(t.t), p.p) as is_true
    from stage_d_tests.tables t
    cross join (values ('anon'), ('authenticated')) r(r)
    cross join (values ('SELECT'), ('INSERT'), ('UPDATE'), ('DELETE'), ('TRUNCATE'), ('REFERENCES'), ('TRIGGER'), ('MAINTAIN')) p(p)
  ) s
  where is_true <> (e = any (v_expected));
  perform stage_d_tests.check(v_bad is null, 'D-T6/D-T7a effective table privileges of anon and authenticated (224 checks) are exactly as designed' || coalesce(': ' || v_bad, ''));
end;
$$;

-- Effective column UPDATE: authenticated may update every column of the 7 content tables (table-level
-- UPDATE, admin-only by RLS) and, elsewhere, only profiles.display_name/avatar_url and
-- certificates.revoked_at/revoked_reason. anon may update nothing.
do $$
declare v_bad text;
begin
  select string_agg(e, '; ' order by e) into v_bad from (
    select c.relname || '.' || a.attname || ' ' || r.r as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid
    cross join (values ('anon'), ('authenticated')) r(r)
    where c.relnamespace = 'public'::regnamespace and c.relkind = 'r' and a.attnum > 0 and not a.attisdropped
      and has_column_privilege(r.r, c.oid, a.attnum, 'UPDATE')
      and not (r.r = 'authenticated'
               and (c.relname in ('courses', 'modules', 'lessons', 'quizzes', 'quiz_questions', 'quiz_options', 'quiz_answer_keys')
                    or c.relname || '.' || a.attname in ('profiles.display_name', 'profiles.avatar_url',
                                                        'certificates.revoked_at', 'certificates.revoked_reason')))) s;
  perform stage_d_tests.check(v_bad is null, 'D-T6b effective column UPDATE limited to the designed columns' || coalesce(': ' || v_bad, ''));
  perform stage_d_tests.check(has_column_privilege('authenticated', 'public.profiles', 'display_name', 'UPDATE')
                              and not has_column_privilege('authenticated', 'public.profiles', 'id', 'UPDATE'),
    'D-T6c profiles: authenticated may update display_name but not id');
end;
$$;

-- ---------------------------------------------------------------------------
-- D-T13: EFFECTIVE function EXECUTE for anon and authenticated, all functions in public.
-- ---------------------------------------------------------------------------
do $$
declare
  v_bad text;
  v_expected text[] := array[
    'admin_list_learners() authenticated', 'complete_lesson(uuid) authenticated',
    'current_user_is_admin() anon', 'current_user_is_admin() authenticated',
    'issue_certificate_if_eligible(uuid) authenticated',
    'lesson_is_published(uuid) anon', 'lesson_is_published(uuid) authenticated',
    'quiz_is_published(uuid) anon', 'quiz_is_published(uuid) authenticated',
    'start_lesson(uuid) authenticated', 'submit_quiz(uuid, jsonb) authenticated',
    'verify_certificate(text) anon', 'verify_certificate(text) authenticated'];
begin
  select string_agg(e || case when ok then ' (unexpectedly executable)' else ' (missing)' end, '; ' order by e) into v_bad
  from (
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || r.r as e, has_function_privilege(r.r, p.oid, 'EXECUTE') as ok
    from pg_proc p cross join (values ('anon'), ('authenticated')) r(r)
    where p.pronamespace = 'public'::regnamespace
  ) s
  where ok <> (e = any (v_expected));
  perform stage_d_tests.check(v_bad is null and (select count(*) from pg_proc where pronamespace = 'public'::regnamespace) = 22,
    'D-T13 effective EXECUTE: exactly the 13 designed (function, role) pairs among 22 functions' || coalesce(': ' || v_bad, ''));
end;
$$;

-- ---------------------------------------------------------------------------
-- D-T12a-c: future objects created by postgres (rolled back). D-OPT-1 is detected from the catalog and
-- printed; the rehearsal harness compares it with the build that was applied.
-- ---------------------------------------------------------------------------
create table stage_d_tests.opt (opt1 boolean);
insert into stage_d_tests.opt
select exists (select 1 from pg_default_acl d where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 0
               and d.defaclobjtype = 'f' and not exists (select 1 from aclexplode(d.defaclacl) x where x.grantee = 0));
do $$ begin raise notice 'INFO  D-OPT-1 detected in the catalog: %', (select case when opt1 then 'yes' else 'no' end from stage_d_tests.opt); end; $$;

create table public.d_probe (id int);
create sequence public.d_probe_seq;
create function public.d_probe_fn() returns int language sql as 'select 1';
create schema d_probe_schema;
create function d_probe_schema.d_probe_fn() returns int language sql as 'select 1';

create function stage_d_tests.public_can_execute(p_fn regprocedure) returns boolean language sql stable as $$
  select exists (select 1 from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
                 where p.oid = p_fn and x.grantee = 0 and x.privilege_type = 'EXECUTE')
$$;

do $$
declare v_opt1 boolean := (select opt1 from stage_d_tests.opt); v_r text;
begin
  foreach v_r in array array['anon', 'authenticated'] loop
    perform stage_d_tests.check(not has_table_privilege(v_r, 'public.d_probe', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN'),
      'D-T12a new table in public: no privilege for ' || v_r);
    perform stage_d_tests.check(not has_sequence_privilege(v_r, 'public.d_probe_seq', 'USAGE,SELECT,UPDATE'),
      'D-T12b new sequence in public: no privilege for ' || v_r);
    -- Direct ACL entries for the role itself (PUBLIC is checked separately below).
    perform stage_d_tests.check(not exists (select 1 from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
                                            where p.oid in ('public.d_probe_fn()'::regprocedure, 'd_probe_schema.d_probe_fn()'::regprocedure)
                                              and x.grantee = v_r::regrole),
      'D-T12c new functions (public and another schema): no direct EXECUTE grant to ' || v_r);
  end loop;
  perform stage_d_tests.check(stage_d_tests.public_can_execute('public.d_probe_fn()') = not v_opt1,
    'D-T12c new function in public: PUBLIC EXECUTE is ' || case when v_opt1 then 'absent (D-OPT-1 yes)' else 'present (D-OPT-1 no)' end);
  perform stage_d_tests.check(stage_d_tests.public_can_execute('d_probe_schema.d_probe_fn()') = not v_opt1,
    'D-T12c new function in a NEW schema: PUBLIC EXECUTE is ' || case when v_opt1 then 'absent (D-OPT-1 is role-wide)' else 'present (D-OPT-1 no)' end);
end;
$$;

-- In schema extensions, only when postgres may create there (it may on Supabase; checked, not assumed).
do $$
declare v_opt1 boolean := (select opt1 from stage_d_tests.opt);
begin
  if to_regnamespace('extensions') is null or not has_schema_privilege('postgres', 'extensions', 'CREATE') then
    raise notice 'INFO  D-T12c schema extensions: not present or postgres has no CREATE there; skipped';
    return;
  end if;
  execute 'create function extensions.d_probe_fn() returns int language sql as ''select 1''';
  perform stage_d_tests.check(stage_d_tests.public_can_execute('extensions.d_probe_fn()') = not v_opt1,
    'D-T12c new function by postgres in schema extensions: PUBLIC EXECUTE is ' || case when v_opt1 then 'absent (D-OPT-1 is role-wide)' else 'present' end);
end;
$$;

do $$ begin raise notice 'ALL STAGE D ROLE TESTS PASSED (rolling back)'; end $$;

rollback;
