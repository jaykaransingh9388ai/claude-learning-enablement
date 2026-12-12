-- Stage D, part 10: exact Stage C (C3) state check. Used twice:
--   * in the Stage D migration, right after the development guard and before Phase 2 (pre-flight);
--   * in the Stage D rollback, as the final check before COMMIT (the rollback must return to exactly
--     this state, with the future-object defaults left restricted).
-- It normalises nothing: any difference raises an exception and the whole transaction is rolled back.
-- Only the future-object defaults (P8) may be in one of two named, exact states (see P8).
-- Scope (v3): privileges are exact for PUBLIC, anon and authenticated only; ownership (postgres) is checked
-- for every relation and function in public. Other roles' privileges are not checked.
do $$
declare
  v_list text;
  v_actual text[];
  v_rows bigint;
  v_t text;
  v_problems text[] := '{}';
  v_defaults text;
  v_tables text[] := array['certificates', 'courses', 'lesson_progress', 'lessons', 'modules', 'profiles', 'quiz_attempts', 'user_roles'];
  -- The 15 explicit table privileges left by Stage C (02_restrict_initial_schema_privileges.sql).
  v_c3_table_grants text[] := array[
    'certificates authenticated SELECT',
    'courses anon SELECT', 'courses authenticated SELECT',
    'lesson_progress authenticated INSERT', 'lesson_progress authenticated SELECT', 'lesson_progress authenticated UPDATE',
    'lessons anon SELECT', 'lessons authenticated SELECT',
    'modules anon SELECT', 'modules authenticated SELECT',
    'profiles authenticated SELECT', 'profiles authenticated UPDATE',
    'quiz_attempts authenticated INSERT', 'quiz_attempts authenticated SELECT',
    'user_roles authenticated SELECT'];
  -- C3 function EXECUTE for anon, authenticated and PUBLIC (variant dxtm-defaults).
  v_c3_function_grants text[] := array[
    'current_user_is_admin() anon', 'current_user_is_admin() authenticated',
    'handle_new_user() PUBLIC', 'set_updated_at() PUBLIC'];
  -- The 19 policies of the initial schema.
  v_c3_policies text[] := array[
    'certificates.certificates_admin_manage', 'certificates.certificates_read_own_or_admin',
    'courses.courses_admin_manage', 'courses.courses_read_published',
    'lesson_progress.progress_admin_read', 'lesson_progress.progress_insert_own',
    'lesson_progress.progress_select_own_or_admin', 'lesson_progress.progress_update_own',
    'lessons.lessons_admin_manage', 'lessons.lessons_read_published',
    'modules.modules_admin_manage', 'modules.modules_read_published',
    'profiles.profiles_select_self_or_admin', 'profiles.profiles_update_self_or_admin',
    'quiz_attempts.quiz_admin_read', 'quiz_attempts.quiz_insert_own', 'quiz_attempts.quiz_select_own_or_admin',
    'user_roles.roles_admin_manage', 'user_roles.roles_select_self_or_admin'];
begin
  if current_user <> 'postgres' then
    raise exception 'STOP (Stage C state check): run as postgres (the SQL Editor role), not %. Nothing was committed.', current_user;
  end if;

  -- P1. Relations in public: exactly the 8 Stage C tables (no Phase 2 object, view or sequence).
  select string_agg(relname || ':' || relkind::text, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f');
  if v_list is distinct from 'certificates:r, courses:r, lesson_progress:r, lessons:r, modules:r, profiles:r, quiz_attempts:r, user_roles:r' then
    v_problems := v_problems || ('P1 relations: ' || coalesce(v_list, 'none'));
  end if;

  -- P1b. Every relation in public is owned by postgres (the SQL Editor role that ran Stage C).
  select string_agg(relname || ' owner=' || relowner::regrole::text, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f')
    and relowner <> 'postgres'::regrole;
  if v_list is not null then v_problems := v_problems || ('P1b owners: ' || v_list); end if;

  -- P2. Functions in public: exactly the 3 Stage C functions, owned by postgres; the two SECURITY
  --     DEFINER ones pin search_path to ''; set_updated_at() has no setting (as created by Stage C).
  select string_agg(proname || '(' || oidvectortypes(proargtypes) || ') owner=' || proowner::regrole::text
                    || ' definer=' || prosecdef::text || ' config=' || coalesce(array_to_string(proconfig, ';'), ''),
                    '; ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace;
  if v_list is distinct from 'current_user_is_admin() owner=postgres definer=true config=search_path=""; '
                          || 'handle_new_user() owner=postgres definer=true config=search_path=""; '
                          || 'set_updated_at() owner=postgres definer=false config=' then
    v_problems := v_problems || ('P2 functions: ' || coalesce(v_list, 'none'));
  end if;

  -- P2b. Function definitions are byte-for-byte those of the initial schema: md5 of
  --      pg_get_functiondef(), as recorded by supabase/reports/schema_comparison.sql on both local
  --      images and matched by the development C3 report.
  select string_agg(proname || '=' || md5(pg_get_functiondef(oid)), ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace;
  if v_list is distinct from 'current_user_is_admin=21c0492037f8bb0c165b6e9bcd32d6fe, '
                          || 'handle_new_user=cec40ff59fbbe6ec1e2cdd09ca3575a7, set_updated_at=4d6804d5850641a33867814c9e76a714' then
    v_problems := v_problems || ('P2b function definitions: ' || coalesce(v_list, 'none'));
  end if;

  -- P3. Table privileges of anon, authenticated and PUBLIC: exactly the 15 explicit grants, none held WITH
  --     GRANT OPTION (v4.4: an entry with the grant option reads "... WITH GRANT OPTION" and no longer matches).
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) x
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_c3_table_grants) e) then
    v_problems := v_problems || ('P3 table privileges: ' || array_to_string(v_actual, '; '));
  end if;

  -- P4. Column-level privileges in public for anon, authenticated or PUBLIC: none.
  select string_agg(e, '; ' order by e) into v_list from (
    select c.relname || '.' || a.attname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end
           || ' ' || x.privilege_type as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid cross join lateral aclexplode(a.attacl) x
    where c.relnamespace = 'public'::regnamespace and a.attacl is not null
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_list is not null then v_problems := v_problems || ('P4 column privileges: ' || v_list); end if;

  -- P5. Function EXECUTE for anon, authenticated and PUBLIC: exactly the C3 state, none held WITH GRANT OPTION
  --     (v4.4, as P3).
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.pronamespace = 'public'::regnamespace and x.privilege_type = 'EXECUTE'
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_c3_function_grants) e) then
    v_problems := v_problems || ('P5 function EXECUTE: ' || array_to_string(v_actual, '; '));
  end if;

  -- P6. RLS enabled on all 8 tables; exactly the 19 initial policies.
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p') and not relrowsecurity;
  if v_list is not null then v_problems := v_problems || ('P6 RLS disabled: ' || v_list); end if;
  select coalesce(array_agg(tablename || '.' || policyname order by tablename || '.' || policyname), '{}') into v_actual
  from pg_policies where schemaname = 'public';
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_c3_policies) e) then
    v_problems := v_problems || ('P6 policies: ' || array_to_string(v_actual, ', '));
  end if;

  -- P7. Triggers on auth.users (not internal): exactly on_auth_user_created -> handle_new_user, enabled.
  -- (function names via pg_proc, so the result does not depend on the session's search_path)
  select string_agg(t.tgname || '->' || f.pronamespace::regnamespace::text || '.' || f.proname || ':' || t.tgenabled::text, ', '
                    order by t.tgname) into v_list
  from pg_trigger t join pg_proc f on f.oid = t.tgfoid
  where t.tgrelid = 'auth.users'::regclass and not t.tgisinternal;
  if v_list is distinct from 'on_auth_user_created->public.handle_new_user:O' then
    v_problems := v_problems || ('P7 auth.users triggers: ' || coalesce(v_list, 'none'));
  end if;

  -- P7b. Triggers in public: exactly the three set_updated_at triggers of the initial schema.
  select string_agg(c.relname || '.' || t.tgname || '->' || f.pronamespace::regnamespace::text || '.' || f.proname || ':' || t.tgenabled::text, ', '
                    order by c.relname || '.' || t.tgname) into v_list
  from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_proc f on f.oid = t.tgfoid
  where c.relnamespace = 'public'::regnamespace and not t.tgisinternal;
  if v_list is distinct from 'courses.courses_set_updated_at->public.set_updated_at:O, lessons.lessons_set_updated_at->public.set_updated_at:O, '
                          || 'profiles.profiles_set_updated_at->public.set_updated_at:O' then
    v_problems := v_problems || ('P7b public triggers: ' || coalesce(v_list, 'none'));
  end if;

  -- P7c. Nobody but the owner can CREATE in schema public (anon, authenticated, PUBLIC have USAGE only).
  if has_schema_privilege('anon', 'public', 'CREATE') or has_schema_privilege('authenticated', 'public', 'CREATE')
     or exists (select 1 from pg_namespace n cross join lateral aclexplode(n.nspacl) x
                where n.nspname = 'public' and x.grantee = 0 and x.privilege_type = 'CREATE') then
    v_problems := v_problems || 'P7c CREATE on schema public is granted to anon, authenticated or PUBLIC'::text;
  end if;

  -- P8. Default privileges of postgres in public, for anon and authenticated. Exactly one of two states:
  --     (a) "dxtm-defaults" as observed on development before Stage D: tables MAINTAIN, REFERENCES,
  --         TRIGGER, TRUNCATE for each of them; nothing for sequences or functions;
  --     (b) "restricted": no entry at all, which is what a Stage D rollback deliberately leaves behind.
  --     Anything else (for example Supabase's full defaults) is refused, not normalised.
  select string_agg(e, ',' order by e) into v_list from (
    select d.defaclobjtype::text || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type as e
    from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
    where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 'public'::regnamespace
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_list is null then
    v_defaults := 'restricted';
  elsif v_list = 'r anon=MAINTAIN,r anon=REFERENCES,r anon=TRIGGER,r anon=TRUNCATE,'
              || 'r authenticated=MAINTAIN,r authenticated=REFERENCES,r authenticated=TRIGGER,r authenticated=TRUNCATE' then
    v_defaults := 'dxtm-defaults';
  else
    v_problems := v_problems || ('P8 default privileges in public: ' || v_list);
  end if;

  -- P9. No data: no account and no row in any of the 8 tables (nothing between C and D).
  select count(*) into v_rows from auth.users;
  if v_rows <> 0 then v_problems := v_problems || ('P9 auth.users rows: ' || v_rows); end if;
  foreach v_t in array v_tables loop
    execute format('select count(*) from public.%I', v_t) into v_rows;
    if v_rows <> 0 then v_problems := v_problems || ('P9 public.' || v_t || ' rows: ' || v_rows); end if;
  end loop;

  if cardinality(v_problems) > 0 then
    raise exception 'STOP (Stage C state check): the database is not in the expected Stage C state: %. Nothing was committed.',
      array_to_string(v_problems, ' | ');
  end if;
  raise notice 'STAGE C STATE CONFIRMED: 8 tables and 3 functions, all owned by postgres (function definitions match); '
    'exact privileges for PUBLIC, anon and authenticated (other roles not checked): 15 table grants, no column grants, '
    'C3 function EXECUTE, none held WITH GRANT OPTION, no CREATE on public; 19 policies, RLS on, 1 auth trigger, 3 updated_at triggers, no data; '
    'future-object defaults: %.', v_defaults;
end;
$$;
