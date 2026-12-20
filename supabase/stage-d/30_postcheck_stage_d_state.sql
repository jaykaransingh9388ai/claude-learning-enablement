-- Stage D, part 30: exact Stage D state check (the part that is the same for every option combination;
-- options are checked by parts 41 and 42). Used twice:
--   * in the Stage D migration, as the final check before COMMIT;
--   * in the Stage D rollback, as a pre-flight (the rollback runs only on exactly this state).
-- Any difference raises an exception and the whole transaction is rolled back.
-- Scope (v4.4): privileges are exact for PUBLIC, anon and authenticated, and none of theirs may be held WITH
-- GRANT OPTION (Q2, Q3, Q5; Q4 allows no entry at all); service_role is checked only on the objects Phase 2
-- hardens for it (Q11a-e); ownership is checked for every relation and function in public.
do $$
declare
  v_list text;
  v_actual text[];
  v_problems text[] := '{}';
  v_tables text := 'admin_allowlist, admin_role_events, certificates, courses, lesson_progress, lessons, modules, profiles, '
                || 'quiz_answer_keys, quiz_attempts, quiz_options, quiz_questions, quizzes, user_roles';
  -- Table privileges of anon, authenticated and PUBLIC after Phase 2 section 1 and 7 (41 entries).
  v_table_grants text[] := array[
    'admin_allowlist authenticated SELECT', 'admin_role_events authenticated SELECT',
    'certificates authenticated SELECT',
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
  v_column_grants text[] := array[
    'certificates.revoked_at authenticated UPDATE', 'certificates.revoked_reason authenticated UPDATE',
    'profiles.avatar_url authenticated UPDATE', 'profiles.display_name authenticated UPDATE'];
  -- Function EXECUTE of anon, authenticated and PUBLIC after Phase 2 section 9 (13 entries).
  v_function_grants text[] := array[
    'admin_list_learners() authenticated',
    'complete_lesson(uuid) authenticated',
    'current_user_is_admin() anon', 'current_user_is_admin() authenticated',
    'issue_certificate_if_eligible(uuid) authenticated',
    'lesson_is_published(uuid) anon', 'lesson_is_published(uuid) authenticated',
    'quiz_is_published(uuid) anon', 'quiz_is_published(uuid) authenticated',
    'start_lesson(uuid) authenticated',
    'submit_quiz(uuid, jsonb) authenticated',
    'verify_certificate(text) anon', 'verify_certificate(text) authenticated'];
  v_definer text := 'admin_list_learners, bootstrap_admin, complete_lesson, current_user_is_admin, enforce_single_admin, '
                 || 'handle_new_user, handle_user_updated, is_designated_admin, issue_certificate_if_eligible, '
                 || 'lesson_is_published, mirror_admin_allowlist, quiz_is_published, revoke_admin, start_lesson, '
                 || 'submit_quiz, validate_admin_allowlist, verify_certificate';
  v_invoker text := 'admin_email, remove_option_from_answer_key, set_updated_at, validate_answer_key, validate_quiz';
  v_policies text[] := array[
    'admin_allowlist.admin_allowlist_admin_read', 'admin_role_events.admin_role_events_admin_read',
    'certificates.certificates_admin_revoke', 'certificates.certificates_read_own_or_admin',
    'courses.courses_admin_manage', 'courses.courses_read_published',
    'lesson_progress.progress_select_own_or_admin',
    'lessons.lessons_admin_manage', 'lessons.lessons_read_published',
    'modules.modules_admin_manage', 'modules.modules_read_published',
    'profiles.profiles_select_self_or_admin', 'profiles.profiles_update_self_or_admin',
    'quiz_answer_keys.quiz_answer_keys_admin_only',
    'quiz_attempts.quiz_select_own_or_admin',
    'quiz_options.quiz_options_admin_manage', 'quiz_options.quiz_options_read_published',
    'quiz_questions.quiz_questions_admin_manage', 'quiz_questions.quiz_questions_read_published',
    'quizzes.quizzes_admin_manage', 'quizzes.quizzes_read_published',
    'user_roles.roles_select_self_or_admin'];
begin
  -- Q0. Before any statement that names them: every object this check names must exist (the 14 tables,
  --     the identity sequence, the 2 admin functions, role service_role). On a database without them (for
  --     example a Stage C database given to the rollback), stop here with a clear message instead of a raw
  --     "does not exist" error from a later check. When all exist, nothing is skipped: every check below runs.
  select string_agg(o, ', ' order by o) into v_list from (
    select 'public.' || t as o from unnest(string_to_array(v_tables, ', ')) t where to_regclass('public.' || t) is null
    union all select 'public.admin_role_events_id_seq' where to_regclass('public.admin_role_events_id_seq') is null
    union all select 'public.bootstrap_admin(uuid)' where to_regprocedure('public.bootstrap_admin(uuid)') is null
    union all select 'public.revoke_admin(uuid, text)' where to_regprocedure('public.revoke_admin(uuid, text)') is null
    union all select 'role service_role' where to_regrole('service_role') is null) s;
  if v_list is not null then
    raise exception 'STOP (Stage D state check): Q0 required Stage D objects missing: %. This database is not in the Stage D state. Nothing was committed.',
      v_list;
  end if;

  -- Q1. Relations: the 14 tables and the one identity sequence; nothing else.
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'f');
  if v_list is distinct from v_tables then v_problems := v_problems || ('Q1 tables: ' || coalesce(v_list, 'none')); end if;
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind = 'S';
  if v_list is distinct from 'admin_role_events_id_seq' then v_problems := v_problems || ('Q1 sequences: ' || coalesce(v_list, 'none')); end if;

  -- Q1b. Every relation in public (14 tables, 1 sequence) is owned by postgres.
  select string_agg(relname || ' owner=' || relowner::regrole::text, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p', 'v', 'm', 'S', 'f')
    and relowner <> 'postgres'::regrole;
  if v_list is not null then v_problems := v_problems || ('Q1b owners: ' || v_list); end if;

  -- Q2. Table privileges (exact; any extra privilege, e.g. TRUNCATE or MAINTAIN, is a failure). v4.4: an entry
  --     held WITH GRANT OPTION reads "... WITH GRANT OPTION" and no longer matches the expected list.
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) x
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_table_grants) e) then
    v_problems := v_problems || ('Q2 table privileges: ' || array_to_string(v_actual, '; '));
  end if;

  -- Q3. Column privileges (exact; v4.4: none held WITH GRANT OPTION, as Q2).
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || '.' || a.attname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end
           || ' ' || x.privilege_type
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid cross join lateral aclexplode(a.attacl) x
    where c.relnamespace = 'public'::regnamespace and a.attacl is not null
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_column_grants) e) then
    v_problems := v_problems || ('Q3 column privileges: ' || array_to_string(v_actual, '; '));
  end if;

  -- Q4. Sequence privileges: none for anon, authenticated or PUBLIC.
  select string_agg(e, '; ' order by e) into v_list from (
    select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('s', c.relowner))) x
    where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_list is not null then v_problems := v_problems || ('Q4 sequence privileges: ' || v_list); end if;

  -- Q5. Function EXECUTE (exact; v4.4: none held WITH GRANT OPTION, as Q2).
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.pronamespace = 'public'::regnamespace and x.privilege_type = 'EXECUTE'
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_function_grants) e) then
    v_problems := v_problems || ('Q5 function EXECUTE: ' || array_to_string(v_actual, '; '));
  end if;

  -- Q6. The 22 functions: owner postgres; 17 SECURITY DEFINER, 5 invoker; every one except
  --     set_updated_at() pins search_path to '' (set_updated_at is checked by part 22).
  select string_agg(proname, ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace and prosecdef;
  if v_list is distinct from v_definer then v_problems := v_problems || ('Q6 SECURITY DEFINER functions: ' || coalesce(v_list, 'none')); end if;
  select string_agg(proname, ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace and not prosecdef;
  if v_list is distinct from v_invoker then v_problems := v_problems || ('Q6 invoker functions: ' || coalesce(v_list, 'none')); end if;
  select string_agg(proname || ' owner=' || proowner::regrole::text, ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace and proowner <> 'postgres'::regrole;
  if v_list is not null then v_problems := v_problems || ('Q6 owners: ' || v_list); end if;
  select string_agg(proname || ' config=' || coalesce(array_to_string(proconfig, ';'), 'none'), ', ' order by proname) into v_list
  from pg_proc where pronamespace = 'public'::regnamespace and proname <> 'set_updated_at'
    and proconfig is distinct from array['search_path=""'];
  if v_list is not null then v_problems := v_problems || ('Q6 search_path not pinned: ' || v_list); end if;

  -- Q7. RLS on every table; exactly the 22 policies.
  select string_agg(relname, ', ' order by relname) into v_list
  from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p') and not relrowsecurity;
  if v_list is not null then v_problems := v_problems || ('Q7 RLS disabled: ' || v_list); end if;
  select coalesce(array_agg(tablename || '.' || policyname order by tablename || '.' || policyname), '{}') into v_actual
  from pg_policies where schemaname = 'public';
  if v_actual is distinct from (select array_agg(e order by e) from unnest(v_policies) e) then
    v_problems := v_problems || ('Q7 policies: ' || array_to_string(v_actual, ', '));
  end if;

  -- Q8. auth.users triggers: exactly sign-up and the admin email check, both enabled.
  -- (function names via pg_proc, so the result does not depend on the session's search_path)
  select string_agg(t.tgname || '->' || f.pronamespace::regnamespace::text || '.' || f.proname || ':' || t.tgenabled::text, ', '
                    order by t.tgname) into v_list
  from pg_trigger t join pg_proc f on f.oid = t.tgfoid
  where t.tgrelid = 'auth.users'::regclass and not t.tgisinternal;
  if v_list is distinct from 'on_auth_user_created->public.handle_new_user:O, on_auth_user_updated_check_admin->public.handle_user_updated:O' then
    v_problems := v_problems || ('Q8 auth.users triggers: ' || coalesce(v_list, 'none'));
  end if;

  -- Q9. No CREATE on schema public for anon, authenticated or PUBLIC.
  if has_schema_privilege('anon', 'public', 'CREATE') or has_schema_privilege('authenticated', 'public', 'CREATE')
     or exists (select 1 from pg_namespace n cross join lateral aclexplode(n.nspacl) x
                where n.nspname = 'public' and x.grantee = 0 and x.privilege_type = 'CREATE') then
    v_problems := v_problems || 'Q9 CREATE on schema public is granted to anon, authenticated or PUBLIC'::text;
  end if;

  -- Q10. Future-object defaults of postgres in public: nothing for anon or authenticated (tables,
  --      sequences, functions). Defaults of other roles (e.g. supabase_admin) are not changed by Stage D.
  select string_agg(e, ',' order by e) into v_list from (
    select d.defaclobjtype::text || ' ' || x.grantee::regrole::text || '=' || x.privilege_type as e
    from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
    where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 'public'::regnamespace
      and x.grantee <> 0 and x.grantee::regrole::text in ('anon', 'authenticated')) s;
  if v_list is not null then v_problems := v_problems || ('Q10 default privileges in public: ' || v_list); end if;

  -- Q11. service_role on the objects Phase 2 hardens for it (sections 1 and 9). Checked five ways:
  --      (a) its direct table/sequence/function ACL entries are exactly SELECT on the two admin tables,
  --          WITHOUT grant option (an entry WITH GRANT OPTION is reported as such and fails);
  --      (b) its EFFECTIVE table/sequence/function privileges (has_*_privilege, which include PUBLIC and
  --          inherited role membership) agree, and SELECT on the admin tables is not held WITH GRANT OPTION;
  --      (c) no column ACL entry on the two admin tables is granted to service_role, to PUBLIC, or to any
  --          role service_role is a member of (directly or indirectly, inherited OR only usable through
  --          SET ROLE), with or without grant option;
  --      (d) its EFFECTIVE column privileges (has_column_privilege, which include table-level grants, PUBLIC
  --          and inherited membership) on every column of the two admin tables are SELECT only, and not
  --          WITH GRANT OPTION.
  --      (e) (v4.4) no table, sequence or function ACL entry on the five admin objects (the two admin tables,
  --          their sequence, bootstrap_admin(uuid), revoke_admin(uuid, text)) is held by a role service_role is
  --          a member of (pg_has_role MEMBER: directly or indirectly, whether the membership is inherited or
  --          usable only through SET ROLE), any privilege, with or without grant option. service_role's own
  --          entries are Q11a's; PUBLIC's count in Q11b. This closes the v4.1 gap (privileges reachable only
  --          through SET ROLE); it also fails on an inherited membership that grants anything on these objects.
  --      service_role is NOT checked on any other object (see STAGE_D_ACL_COVERAGE.md).
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || ' ' || x.privilege_type || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) x
    where c.oid in ('public.admin_allowlist'::regclass, 'public.admin_role_events'::regclass, 'public.admin_role_events_id_seq'::regclass)
      and x.grantee = 'service_role'::regrole
    union all
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || x.privilege_type || case when x.is_grantable then ' WITH GRANT OPTION' else '' end
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.oid in ('public.bootstrap_admin(uuid)'::regprocedure, 'public.revoke_admin(uuid, text)'::regprocedure)
      and x.grantee = 'service_role'::regrole) s;
  if v_actual is distinct from array['admin_allowlist SELECT', 'admin_role_events SELECT'] then
    v_problems := v_problems || ('Q11a service_role direct privileges on admin objects: ' || array_to_string(v_actual, '; '));
  end if;
  if not has_table_privilege('service_role', 'public.admin_allowlist', 'SELECT')
     or not has_table_privilege('service_role', 'public.admin_role_events', 'SELECT')
     or has_table_privilege('service_role', 'public.admin_allowlist', 'INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN,SELECT WITH GRANT OPTION')
     or has_table_privilege('service_role', 'public.admin_role_events', 'INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN,SELECT WITH GRANT OPTION')
     or has_sequence_privilege('service_role', 'public.admin_role_events_id_seq', 'USAGE,SELECT,UPDATE')
     or has_function_privilege('service_role', 'public.bootstrap_admin(uuid)', 'EXECUTE')
     or has_function_privilege('service_role', 'public.revoke_admin(uuid, text)', 'EXECUTE') then
    v_problems := v_problems || 'Q11b service_role effective privileges on admin objects are not SELECT-only / none (or held WITH GRANT OPTION)'::text;
  end if;
  select string_agg(e, '; ' order by e) into v_list from (
    select c.relname || '.' || a.attname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end
           || ' ' || x.privilege_type || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid cross join lateral aclexplode(a.attacl) x
    where c.oid in ('public.admin_allowlist'::regclass, 'public.admin_role_events'::regclass)
      and a.attnum > 0 and not a.attisdropped and a.attacl is not null
      -- PUBLIC (grantee OID 0) is not a role: CASE keeps OID 0 away from pg_has_role(), whatever order
      -- the planner evaluates conditions in. Only real role OIDs from the ACL reach pg_has_role().
      and case when x.grantee = 0 then true else pg_has_role('service_role', x.grantee, 'MEMBER') end) s;
  if v_list is not null then
    v_problems := v_problems || ('Q11c service_role column privileges (direct, PUBLIC or via membership) on admin tables: ' || v_list);
  end if;
  select string_agg(e, '; ' order by e) into v_list from (
    select c.relname || '.' || a.attname || ' ' || p.priv as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid
    cross join unnest(array['INSERT', 'UPDATE', 'REFERENCES', 'SELECT WITH GRANT OPTION', 'INSERT WITH GRANT OPTION',
                            'UPDATE WITH GRANT OPTION', 'REFERENCES WITH GRANT OPTION']) p(priv)
    where c.oid in ('public.admin_allowlist'::regclass, 'public.admin_role_events'::regclass)
      and a.attnum > 0 and not a.attisdropped
      and has_column_privilege('service_role', c.oid, a.attnum, p.priv)
    union all
    select c.relname || '.' || a.attname || ' SELECT missing'
    from pg_attribute a join pg_class c on c.oid = a.attrelid
    where c.oid in ('public.admin_allowlist'::regclass, 'public.admin_role_events'::regclass)
      and a.attnum > 0 and not a.attisdropped
      and not has_column_privilege('service_role', c.oid, a.attnum, 'SELECT')) s;
  if v_list is not null then
    v_problems := v_problems || ('Q11d service_role effective column privileges on admin tables are not SELECT-only: ' || v_list);
  end if;
  select string_agg(e, '; ' order by e) into v_list from (
    select c.relname || ' ' || x.grantee::regrole::text || ' ' || x.privilege_type
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) x
    where c.oid in ('public.admin_allowlist'::regclass, 'public.admin_role_events'::regclass, 'public.admin_role_events_id_seq'::regclass)
      -- CASE keeps PUBLIC (OID 0) and service_role itself away from pg_has_role() (see Q11c).
      and case when x.grantee = 0 then false when x.grantee = 'service_role'::regrole then false
               else pg_has_role('service_role', x.grantee, 'MEMBER') end
    union all
    select p.proname || '(' || oidvectortypes(p.proargtypes) || ') ' || x.grantee::regrole::text || ' ' || x.privilege_type
           || case when x.is_grantable then ' WITH GRANT OPTION' else '' end
    from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
    where p.oid in ('public.bootstrap_admin(uuid)'::regprocedure, 'public.revoke_admin(uuid, text)'::regprocedure)
      and case when x.grantee = 0 then false when x.grantee = 'service_role'::regrole then false
               else pg_has_role('service_role', x.grantee, 'MEMBER') end) s;
  if v_list is not null then
    v_problems := v_problems || ('Q11e privileges on admin objects held by a role service_role is a member of (SET ROLE or inherited): ' || v_list);
  end if;

  if cardinality(v_problems) > 0 then
    raise exception 'STOP (Stage D state check): the result is not the expected Stage D state: %. Nothing was committed.',
      array_to_string(v_problems, ' | ');
  end if;
  raise notice 'STAGE D STATE CONFIRMED: 14 tables + 1 sequence, all owned by postgres; 22 functions (17 definer, search_path pinned); '
    'exact privileges for PUBLIC, anon and authenticated: 41 table grants, 4 column grants, no sequence grants, 13 function grants, '
    'none held WITH GRANT OPTION, '
    'no CREATE on public, future-object defaults of postgres restricted; service_role on admin objects: SELECT on the 2 admin tables only, '
    'no grant option, no column privileges (direct, PUBLIC or via membership), effective column privileges SELECT only, '
    'nothing on their sequence, no EXECUTE on bootstrap_admin/revoke_admin, nothing on these objects through a role service_role '
    'is a member of (SET ROLE or inherited) (service_role not checked elsewhere; other roles not checked); '
    '22 policies, RLS on, 2 auth triggers.';
end;
$$;
