-- =============================================================================
-- Claude Learning Hub: STAGE D (Phase 2) rollback wrapper. DRAFT v1 for review; NOT TESTED, NOT FOR EXECUTION.
-- =============================================================================
-- Why a new version: the existing rollback (supabase/rollback/202612110001_phase2_security_hardening_down.sql,
-- SHA-256 0ddbf2ce3ef4a8a08be0d1cba8eec507c3ef7c48040c17751bd247f8d89df3c5) ends its step 4 with
-- `grant all on <the 8 tables> to anon, authenticated` and grants EXECUTE on the trigger functions to
-- anon and authenticated. On this project that would leave the API roles with TRUNCATE, TRIGGER,
-- MAINTAIN, DELETE and more on all 8 tables (risk F5). This wrapper keeps that reviewed file UNCHANGED
-- and corrects the privileges afterwards, in the same transaction, back to EXACTLY the Stage C (C3) state.
--
-- Assembled by the builder (planned `stage-d-rollback` action, not yet implemented) as:
--
--   begin;
--   <guard: supabase/dev/01_assert_development_project.sql, reference efvgqmkjscwwmosathan>
--   <PART 1 below: pre-flight, the exact Stage D state, and no data that would be destroyed>
--   <the existing rollback file WITHOUT its own first `begin;` and last `commit;` lines; otherwise unchanged>
--   <supabase/dev/02_restrict_initial_schema_privileges.sql, unchanged: 8 tables -> the 15 explicit grants, fail closed>
--   <PART 2 below: function EXECUTE back to the C3 state; final assertions>
--   commit;
--
-- Deliberately NOT restored: the default privileges changed by Stage D PART 2 (and D-OPT-1, D-OPT-2).
-- They only affect objects created in future, no app feature depends on them, and restoring them would
-- re-create risk F1. After this rollback, C3 snapshots will therefore report default privileges
-- "explicit-only" instead of "dxtm-defaults": that one difference is expected.
-- No CASCADE (the existing file drops tables and functions one by one, without CASCADE).
-- =============================================================================

-- @@ PART 1: pre-flight. Refuse unless the database is in the expected Stage D state. @@
do $$
declare
  v_list text;
  v_rows bigint;
  v_t text;
begin
  if current_user <> 'postgres' then
    raise exception 'STOP (D rollback pre-flight): run as postgres, not %. Nothing was changed.', current_user;
  end if;
  select string_agg(relname || ':' || relkind::text, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f');
  if v_list is distinct from 'admin_allowlist:r, admin_role_events:r, admin_role_events_id_seq:S, certificates:r, courses:r, lesson_progress:r, lessons:r, modules:r, profiles:r, quiz_answer_keys:r, quiz_attempts:r, quiz_options:r, quiz_questions:r, quizzes:r, user_roles:r' then
    raise exception 'STOP (D rollback pre-flight): public relations are not exactly the Stage D set: %. Nothing was changed.', coalesce(v_list, 'none');
  end if;
  select count(*)::bigint into v_rows from pg_proc where pronamespace = 'public'::regnamespace;
  if v_rows <> 22 then
    raise exception 'STOP (D rollback pre-flight): % public functions, expected the 22 of Phase 2. Nothing was changed.', v_rows;
  end if;
  -- Data that the rollback would destroy or alter: refuse instead of losing it. (Admin allowlist and
  -- audit rows from Stage E are expected and reported by the existing file before it drops them.)
  foreach v_t in array array['quizzes', 'quiz_questions', 'quiz_options', 'quiz_answer_keys', 'quiz_attempts', 'certificates', 'lesson_progress', 'courses', 'modules', 'lessons'] loop
    execute format('select count(*) from public.%I', v_t) into v_rows;
    if v_rows <> 0 then
      raise exception 'STOP (D rollback pre-flight): public.% has % row(s). Rolling back would destroy or alter them; export and decide first. Nothing was changed.', v_t, v_rows;
    end if;
  end loop;
  raise notice 'D ROLLBACK PRE-FLIGHT PASSED: Stage D state; no course, quiz, progress or certificate data.';
end;
$$;

-- @@ EXISTING PHASE 2 ROLLBACK BODY INSERTED HERE BY THE BUILDER (unchanged, without its begin;/commit;) @@

-- @@ 02_restrict_initial_schema_privileges.sql INSERTED HERE BY THE BUILDER (unchanged) @@

-- @@ PART 2: function EXECUTE back to the C3 state, then final assertions. @@
-- The existing rollback grants EXECUTE on the two trigger functions to public, anon and authenticated.
-- The C3 state (dxtm-defaults) was PUBLIC only; a trigger function cannot be called directly.
revoke execute on function public.handle_new_user(), public.set_updated_at() from anon, authenticated;
-- D-OPT-2 is kept (search_path '' on set_updated_at) only if it was applied; it is harmless either way.

do $$
declare
  v_list text;
  v_actual text[];
begin
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f');
  if v_list is distinct from 'certificates, courses, lesson_progress, lessons, modules, profiles, quiz_attempts, user_roles' then
    raise exception 'STOP (D rollback post-check): public relations are not the 8 Stage C tables: %. Everything is rolled back.', coalesce(v_list, 'none');
  end if;
  select string_agg(proname || '(' || oidvectortypes(proargtypes) || ')', '; ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace;
  if v_list is distinct from 'current_user_is_admin(); handle_new_user(); set_updated_at()' then
    raise exception 'STOP (D rollback post-check): public functions are not the 3 Stage C functions: %. Everything is rolled back.', coalesce(v_list, 'none');
  end if;
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select p.proname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as e
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.pronamespace = 'public'::regnamespace and x.privilege_type = 'EXECUTE'
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from array['current_user_is_admin anon', 'current_user_is_admin authenticated', 'handle_new_user PUBLIC', 'set_updated_at PUBLIC'] then
    raise exception 'STOP (D rollback post-check): function EXECUTE is not the C3 state: %. Everything is rolled back.', array_to_string(v_actual, '; ');
  end if;
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r' and not relrowsecurity;
  if v_list is not null then
    raise exception 'STOP (D rollback post-check): RLS disabled on %. Everything is rolled back.', v_list;
  end if;
  if not exists (select 1 from pg_trigger where tgrelid = 'auth.users'::regclass and tgname = 'on_auth_user_created' and tgenabled = 'O') then
    raise exception 'STOP (D rollback post-check): trigger on_auth_user_created missing or disabled. Everything is rolled back.';
  end if;
  raise notice 'D ROLLBACK POST-CHECK PASSED: back to the Stage C state (8 tables, 3 functions, 15 explicit table grants, C3 function grants).';
end;
$$;
