-- =============================================================================
-- Claude Learning Hub: STAGE D (Phase 2) wrapper. DRAFT v1 for review; NOT TESTED, NOT FOR EXECUTION.
-- =============================================================================
-- Status: draft prepared 2026-12-12 for independent review. It has not been run anywhere, not even
-- locally. It must pass a local rehearsal in the dxtm-defaults variant (STAGE_D_TEST_PLAN.md, L1-L4)
-- before any hosted use, and every hosted step needs its own approval.
--
-- This file holds ONLY the new parts around the reviewed Phase 2 migration. The Stage D SQL Editor
-- file is assembled by the builder (a planned `stage-d` action, not yet implemented) as:
--
--   begin;
--   <guard: supabase/dev/01_assert_development_project.sql, reference efvgqmkjscwwmosathan>
--   <PART 1 below: pre-flight, the exact Stage C state>
--   <supabase/migrations/202612110001_phase2_security_hardening.sql, byte for byte, UNCHANGED>
--   <PART 2 below: default privileges for future objects>
--   <PART 3 below: post-change assertions (fail closed)>
--   commit;
--
-- One transaction: any failed check raises an exception and NOTHING is changed. No CASCADE. No
-- Supabase-managed object is modified: only objects in schema public owned by postgres, and the
-- default privileges of role postgres (the role the SQL Editor runs as).
-- =============================================================================

-- @@ PART 1: pre-flight. The development project must be exactly in the Stage C (C3) state. @@
do $$
declare
  v_tables text;
  v_funcs text;
  v_rows bigint;
  v_t text;
  v_dxtm text;
begin
  if current_user <> 'postgres' then
    raise exception 'STOP (D pre-flight): run as postgres (the SQL Editor role), not %. Nothing was changed.', current_user;
  end if;
  select string_agg(relname, ', ' order by relname) into v_tables
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f');
  if v_tables is distinct from 'certificates, courses, lesson_progress, lessons, modules, profiles, quiz_attempts, user_roles' then
    raise exception 'STOP (D pre-flight): public relations are not exactly the 8 Stage C tables: %. Nothing was changed.', coalesce(v_tables, 'none');
  end if;
  select string_agg(proname || '(' || oidvectortypes(proargtypes) || ')', '; ' order by proname) into v_funcs
  from pg_proc where pronamespace = 'public'::regnamespace;
  if v_funcs is distinct from 'current_user_is_admin(); handle_new_user(); set_updated_at()' then
    raise exception 'STOP (D pre-flight): public functions are not exactly the 3 Stage C functions: %. Nothing was changed.', coalesce(v_funcs, 'none');
  end if;
  -- The development project must still be empty (no sign-ups or content between C and D).
  select count(*) into v_rows from auth.users;
  if v_rows <> 0 then
    raise exception 'STOP (D pre-flight): auth.users has % row(s); expected 0 between Stage C and Stage D. Nothing was changed.', v_rows;
  end if;
  foreach v_t in array array['profiles', 'user_roles', 'courses', 'modules', 'lessons', 'lesson_progress', 'quiz_attempts', 'certificates'] loop
    execute format('select count(*) from public.%I', v_t) into v_rows;
    if v_rows <> 0 then
      raise exception 'STOP (D pre-flight): public.% has % row(s); expected 0. Nothing was changed.', v_t, v_rows;
    end if;
  end loop;
  -- The default privileges must be the ones observed at C1 (dxtm-defaults). Anything else is
  -- unexpected: stop and investigate rather than guess.
  select string_agg(x.grantee::regrole::text || '=' || x.privilege_type, ',' order by x.grantee::regrole::text, x.privilege_type)
    into v_dxtm
  from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
  where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 'public'::regnamespace and d.defaclobjtype = 'r'
    and x.grantee <> 0 and x.grantee::regrole::text in ('anon', 'authenticated');
  if v_dxtm is distinct from 'anon=MAINTAIN,anon=REFERENCES,anon=TRIGGER,anon=TRUNCATE,authenticated=MAINTAIN,authenticated=REFERENCES,authenticated=TRIGGER,authenticated=TRUNCATE' then
    raise exception 'STOP (D pre-flight): default table privileges of postgres in public are not the C1 state (dxtm-defaults): %. Nothing was changed.', coalesce(v_dxtm, 'none');
  end if;
  raise notice 'D PRE-FLIGHT PASSED: exactly the Stage C state, empty, dxtm-defaults.';
end;
$$;

-- @@ PHASE 2 MIGRATION INSERTED HERE BY THE BUILDER (unchanged) @@

-- @@ PART 2: default privileges for FUTURE objects created by postgres (risk F1, F3, F4). @@
-- Existing objects are not affected by these statements (Phase 2 already set them explicitly).
-- Tables: no privilege for the API roles by default; every migration must grant explicitly.
alter default privileges for role postgres in schema public revoke all on tables from anon, authenticated;
-- Sequences: same (already none on development; kept so the result does not depend on that).
alter default privileges for role postgres in schema public revoke all on sequences from anon, authenticated;
-- Functions, schema level: no EXECUTE for the API roles by default.
alter default privileges for role postgres in schema public revoke all on functions from anon, authenticated;
-- D-OPT-1 (decision for the owner; recommended): functions created by postgres in ANY schema no
-- longer get PostgreSQL's built-in PUBLIC EXECUTE. A schema-level default cannot remove it, so
-- this has to be the role-wide default. Future migrations then grant EXECUTE explicitly, as
-- Phase 2 section 9 already does. Remove this line if D-OPT-1 is declined.
alter default privileges for role postgres revoke execute on functions from public;
-- D-OPT-2 (optional tidy-up, risk F8): pin set_updated_at()'s search_path like every other function.
alter function public.set_updated_at() set search_path = '';

-- @@ PART 3: post-change assertions (fail closed: any difference rolls back the whole file). @@
do $$
declare
  v_expected_tables text[] := array[
    'admin_allowlist authenticated SELECT', 'admin_role_events authenticated SELECT',
    'certificates authenticated SELECT', 'lesson_progress authenticated SELECT', 'quiz_attempts authenticated SELECT',
    'profiles authenticated SELECT', 'user_roles authenticated SELECT',
    'courses anon SELECT', 'courses authenticated DELETE', 'courses authenticated INSERT', 'courses authenticated SELECT', 'courses authenticated UPDATE',
    'modules anon SELECT', 'modules authenticated DELETE', 'modules authenticated INSERT', 'modules authenticated SELECT', 'modules authenticated UPDATE',
    'lessons anon SELECT', 'lessons authenticated DELETE', 'lessons authenticated INSERT', 'lessons authenticated SELECT', 'lessons authenticated UPDATE',
    'quizzes anon SELECT', 'quizzes authenticated DELETE', 'quizzes authenticated INSERT', 'quizzes authenticated SELECT', 'quizzes authenticated UPDATE',
    'quiz_questions anon SELECT', 'quiz_questions authenticated DELETE', 'quiz_questions authenticated INSERT', 'quiz_questions authenticated SELECT', 'quiz_questions authenticated UPDATE',
    'quiz_options anon SELECT', 'quiz_options authenticated DELETE', 'quiz_options authenticated INSERT', 'quiz_options authenticated SELECT', 'quiz_options authenticated UPDATE',
    'quiz_answer_keys authenticated DELETE', 'quiz_answer_keys authenticated INSERT', 'quiz_answer_keys authenticated SELECT', 'quiz_answer_keys authenticated UPDATE'];
  v_expected_columns text[] := array[
    'certificates.revoked_at authenticated UPDATE', 'certificates.revoked_reason authenticated UPDATE',
    'profiles.avatar_url authenticated UPDATE', 'profiles.display_name authenticated UPDATE'];
  v_expected_funcs text[] := array[
    'admin_list_learners() authenticated', 'complete_lesson(uuid) authenticated',
    'current_user_is_admin() anon', 'current_user_is_admin() authenticated',
    'issue_certificate_if_eligible(uuid) authenticated',
    'lesson_is_published(uuid) anon', 'lesson_is_published(uuid) authenticated',
    'quiz_is_published(uuid) anon', 'quiz_is_published(uuid) authenticated',
    'start_lesson(uuid) authenticated', 'submit_quiz(uuid, jsonb) authenticated',
    'verify_certificate(text) anon', 'verify_certificate(text) authenticated'];
  v_actual text[];
  v_problems text[] := '{}';
  v_list text;
  v_n bigint;
begin
  -- 1. Relations: exactly the 14 Phase 2 tables and the one identity sequence.
  select string_agg(relname || ':' || relkind::text, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f');
  if v_list is distinct from 'admin_allowlist:r, admin_role_events:r, admin_role_events_id_seq:S, certificates:r, courses:r, lesson_progress:r, lessons:r, modules:r, profiles:r, quiz_answer_keys:r, quiz_attempts:r, quiz_options:r, quiz_questions:r, quizzes:r, user_roles:r' then
    v_problems := v_problems || ('relations: ' || coalesce(v_list, 'none'));
  end if;
  -- 2. Table privileges of anon, authenticated and PUBLIC: exactly the Phase 2 grants. This also
  --    proves there is no TRUNCATE, REFERENCES, TRIGGER or MAINTAIN for them anywhere in public.
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) x
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_expected_tables) e) then
    v_problems := v_problems || ('table privileges: ' || array_to_string(v_actual, '; '));
  end if;
  -- 3. Column privileges: exactly the two column-level UPDATE grants of Phase 2.
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || '.' || a.attname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid cross join lateral aclexplode(a.attacl) x
    where c.relnamespace = 'public'::regnamespace and a.attacl is not null
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_expected_columns) e) then
    v_problems := v_problems || ('column privileges: ' || array_to_string(v_actual, '; '));
  end if;
  -- 4. Sequences: no privilege at all for anon, authenticated or PUBLIC.
  select count(*) into v_n
  from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('S', c.relowner))) x
  where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'
    and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'));
  if v_n <> 0 then v_problems := v_problems || ('sequence privileges for API roles: ' || v_n); end if;
  -- 5. Function EXECUTE for anon, authenticated and PUBLIC: exactly Phase 2 section 9.
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as e
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.pronamespace = 'public'::regnamespace and x.privilege_type = 'EXECUTE'
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_expected_funcs) e) then
    v_problems := v_problems || ('function EXECUTE: ' || array_to_string(v_actual, '; '));
  end if;
  -- 6. Every public function: owned by postgres, and search_path pinned to '' (all SECURITY DEFINER
  --    ones, and with D-OPT-2 also set_updated_at()).
  select string_agg(proname, ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace
    and (proowner <> 'postgres'::regrole or not coalesce(proconfig @> array['search_path=""'], false));
  if v_list is not null then v_problems := v_problems || ('functions not owned by postgres or without search_path='''': ' || v_list); end if;
  -- 7. RLS enabled on every public table.
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p') and not relrowsecurity;
  if v_list is not null then v_problems := v_problems || ('RLS disabled: ' || v_list); end if;
  -- 8. The API roles cannot create objects in public.
  if has_schema_privilege('anon', 'public', 'CREATE') or has_schema_privilege('authenticated', 'public', 'CREATE') then
    v_problems := v_problems || 'anon or authenticated has CREATE on schema public'::text;
  end if;
  -- 9. Default privileges of postgres: no entry for anon or authenticated in public (tables,
  --    sequences, functions), and (D-OPT-1) no PUBLIC EXECUTE in the role-wide function default.
  select count(*) into v_n
  from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
  where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 'public'::regnamespace
    and x.grantee <> 0 and x.grantee::regrole::text in ('anon', 'authenticated');
  if v_n <> 0 then v_problems := v_problems || ('default privileges in public still name anon/authenticated: ' || v_n); end if;
  if not exists (select 1 from pg_default_acl where defaclrole = 'postgres'::regrole and defaclnamespace = 0 and defaclobjtype = 'f')
     or exists (select 1 from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
                where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 0 and d.defaclobjtype = 'f' and x.grantee = 0) then
    v_problems := v_problems || 'role-wide function default still gives PUBLIC EXECUTE (D-OPT-1)'::text;
  end if;
  -- 10. The two auth.users triggers the app relies on exist and are enabled.
  select string_agg(tgname || ':' || tgenabled::text, ', ' order by tgname) into v_list
  from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal
    and tgname in ('on_auth_user_created', 'on_auth_user_updated_check_admin');
  if v_list is distinct from 'on_auth_user_created:O, on_auth_user_updated_check_admin:O' then
    v_problems := v_problems || ('auth.users triggers: ' || coalesce(v_list, 'none'));
  end if;
  if cardinality(v_problems) > 0 then
    raise exception 'STOP (D post-check): % problem(s): %. The whole Stage D transaction is rolled back; nothing was changed.',
      cardinality(v_problems), array_to_string(v_problems, ' | ');
  end if;
  raise notice 'STAGE D POST-CHECK PASSED: Phase 2 privileges exact; future-object defaults restricted; RLS on all tables.';
end;
$$;
