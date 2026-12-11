-- Claude Learning Hub: roll back supabase/migrations/202612100001_initial_schema.sql.
-- DEVELOPMENT ONLY. Never in production: production holds real users and data, and this file
-- refuses any database with users or rows (see below).
--
-- Do not paste this file by hand. Generate the ready-to-paste file with
--     scripts/build-dev-sql.sh initial-schema-down <dev-project-ref>
-- which produces: begin; <development guard>; this file; commit;
-- If the guard or any check below fails, the transaction is aborted and nothing is changed.
--
-- It REFUSES (changes nothing) unless the database is exactly in the state the initial schema leaves:
--   * no users in auth.users (dropping the tables would orphan nothing, and no account is affected);
--   * the tables in schema public are exactly the 8 initial-schema tables (so Phase 2, or anything
--     else added later, is not silently removed: roll Phase 2 back first, Stage F);
--   * the functions in schema public are exactly the 3 initial-schema functions;
--   * every one of the 8 tables is empty.
-- It DROPS, without CASCADE (an unexpected dependent object makes it fail and roll back instead of
-- being dropped silently):
--   * trigger on_auth_user_created on auth.users;
--   * tables certificates, quiz_attempts, lesson_progress, lessons, modules, courses, user_roles,
--     profiles (with their columns, constraints, indexes, policies, triggers and grants);
--   * functions current_user_is_admin(), handle_new_user(), set_updated_at();
--   * types app_role, content_status.
-- It then checks that schema public holds no table, view, sequence, function or type, i.e. the state
-- the Stage B marker required, and raises an error (rolling everything back) if anything is left.
-- It does NOT drop: extension pgcrypto (Supabase installs it before any migration; the initial schema
-- only says "create extension if not exists"), the development marker (schema clh_env), or anything
-- outside schema public apart from the one trigger on auth.users.
do $$
declare
  v_expected_tables text[] := array['certificates', 'courses', 'lesson_progress', 'lessons', 'modules',
                                    'profiles', 'quiz_attempts', 'user_roles'];
  v_expected_funcs  text[] := array['current_user_is_admin()', 'handle_new_user()', 'set_updated_at()'];
  v_tables text[];
  v_funcs  text[];
  v_t text;
  v_n bigint;
begin
  if exists (select 1 from auth.users) then
    raise exception 'STOP: auth.users has users. This rollback is only for an initial schema with no accounts. Nothing was changed.';
  end if;
  select coalesce(array_agg(relname::text order by relname), '{}') into v_tables
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'f');
  if v_tables is distinct from v_expected_tables then
    raise exception 'STOP: schema public holds tables/views % but the initial schema creates exactly %. Roll back later stages (Phase 2) first. Nothing was changed.', v_tables, v_expected_tables;
  end if;
  select coalesce(array_agg(p.proname || '(' || oidvectortypes(p.proargtypes) || ')' order by p.proname), '{}') into v_funcs
  from pg_proc p where p.pronamespace = 'public'::regnamespace;
  if v_funcs is distinct from v_expected_funcs then
    raise exception 'STOP: schema public holds functions % but the initial schema creates exactly %. Nothing was changed.', v_funcs, v_expected_funcs;
  end if;
  foreach v_t in array v_expected_tables loop
    execute format('select count(*) from public.%I', v_t) into v_n;
    if v_n <> 0 then
      raise exception 'STOP: public.% has % rows; this rollback only removes an empty schema. Nothing was changed.', v_t, v_n;
    end if;
  end loop;
end;
$$;

drop trigger on_auth_user_created on auth.users;

drop table public.certificates;
drop table public.quiz_attempts;
drop table public.lesson_progress;
drop table public.lessons;
drop table public.modules;
drop table public.courses;
drop table public.user_roles;
drop table public.profiles;

drop function public.current_user_is_admin();
drop function public.handle_new_user();
drop function public.set_updated_at();

drop type public.app_role;
drop type public.content_status;

-- End-state check, still inside the transaction.
do $$
declare
  v_left text;
begin
  select string_agg(kind || ' ' || name, ', ') into v_left from (
    select 'relation' as kind, relname::text as name from pg_class where relnamespace = 'public'::regnamespace
    union all
    select 'function', proname::text from pg_proc where pronamespace = 'public'::regnamespace
    union all
    select 'type', typname::text from pg_type where typnamespace = 'public'::regnamespace
  ) s;
  if v_left is not null then
    raise exception 'STOP: objects remain in schema public after the rollback (%). Rolled back; nothing was changed.', v_left;
  end if;
  if exists (select 1 from pg_trigger where tgrelid = 'auth.users'::regclass and tgname = 'on_auth_user_created') then
    raise exception 'STOP: trigger on_auth_user_created is still on auth.users. Rolled back; nothing was changed.';
  end if;
  raise notice 'INITIAL SCHEMA ROLLED BACK: schema public is empty again; trigger on auth.users removed.';
end;
$$;
