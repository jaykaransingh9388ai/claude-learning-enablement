-- Claude Learning Hub, Phase 2: post-migration privilege and state verification
-- READ-ONLY: a single SELECT, changes nothing. Run it in the SQL Editor after the migration has
-- been committed. It returns one row per check: status PASS / FAIL / INFO, expected, actual.
-- Row 0 is the overall verdict. INFO rows are facts to compare by hand (for example with the
-- Stage 2 pre-flight counts); they never make the verdict fail.
--
-- It confirms, from the PostgreSQL catalogs (not from information_schema, which hides rows
-- from roles that do not own them):
--   * the browser roles anon and authenticated, and PUBLIC, hold EXACTLY the intended table,
--     column, sequence and function privileges, and in particular no TRUNCATE, TRIGGER,
--     REFERENCES or direct writes to learner records, roles or certificates;
--   * service_role cannot write the admin allowlist or audit log, or call bootstrap/revoke;
--   * RLS is on for every table, the policy set is exactly the intended one, and the
--     triggers and single-admin indexes exist;
--   * admin state is consistent and the display-name back-fill left nothing to fill.
-- Learner emails are masked; only the designated admin email is shown in full.
with
-- ---------------------------------------------------------------- tables
rel as (
  select c.oid, c.relname, c.relkind, c.relowner, c.relacl, c.relrowsecurity
  from pg_class c
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
),
tgrant as (
  select r.relname,
         case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as grantee,
         x.privilege_type
  from rel r cross join lateral aclexplode(coalesce(r.relacl, acldefault('r', r.relowner))) x
),
t_actual as (
  select grantee, relname, string_agg(privilege_type, ',' order by privilege_type) as privs
  from tgrant where grantee in ('anon', 'authenticated', 'PUBLIC') group by 1, 2
),
t_expected(grantee, relname, privs) as (
  values
    ('anon', 'courses', 'SELECT'), ('anon', 'modules', 'SELECT'), ('anon', 'lessons', 'SELECT'),
    ('anon', 'quizzes', 'SELECT'), ('anon', 'quiz_questions', 'SELECT'), ('anon', 'quiz_options', 'SELECT'),
    ('authenticated', 'courses', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'modules', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'lessons', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'quizzes', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'quiz_questions', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'quiz_options', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'quiz_answer_keys', 'DELETE,INSERT,SELECT,UPDATE'),
    ('authenticated', 'profiles', 'SELECT'), ('authenticated', 'user_roles', 'SELECT'),
    ('authenticated', 'lesson_progress', 'SELECT'), ('authenticated', 'quiz_attempts', 'SELECT'),
    ('authenticated', 'certificates', 'SELECT'), ('authenticated', 'admin_allowlist', 'SELECT'),
    ('authenticated', 'admin_role_events', 'SELECT')
),
t_diff as (
  select coalesce(a.grantee, e.grantee) || ' on ' || coalesce(a.relname, e.relname)
         || ': expected ' || coalesce(e.privs, 'none') || ', has ' || coalesce(a.privs, 'none') as d
  from t_actual a full join t_expected e on e.grantee = a.grantee and e.relname = a.relname
  where a.privs is distinct from e.privs
),
-- ---------------------------------------------------------------- columns
cgrant as (
  select r.relname || '.' || a.attname || ' ' || x.privilege_type || ' to '
         || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as g
  from rel r
  join pg_attribute a on a.attrelid = r.oid and a.attnum > 0 and not a.attisdropped and a.attacl is not null
  cross join lateral aclexplode(a.attacl) x
  where x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated')
),
c_expected(g) as (
  values ('certificates.revoked_at UPDATE to authenticated'), ('certificates.revoked_reason UPDATE to authenticated'),
         ('profiles.avatar_url UPDATE to authenticated'), ('profiles.display_name UPDATE to authenticated')
),
-- ---------------------------------------------------------------- sequences
sgrant as (
  select c.relname || ' ' || x.privilege_type || ' to '
         || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as g
  from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('s', c.relowner))) x
  where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'
    and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated')
         or (c.relname = 'admin_role_events_id_seq' and x.grantee::regrole::text = 'service_role'))
),
-- ---------------------------------------------------------------- functions
fn as (
  select p.oid, p.proname || '(' || oidvectortypes(p.proargtypes) || ')' as sig, p.prosecdef, p.proconfig, p.proowner, p.proacl
  from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and not exists (select 1 from pg_depend d where d.classid = 'pg_proc'::regclass and d.objid = p.oid and d.deptype = 'e')
),
fgrant as (
  select f.sig, case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end as grantee
  from fn f cross join lateral aclexplode(coalesce(f.proacl, acldefault('f', f.proowner))) x
  where x.privilege_type = 'EXECUTE'
),
f_expected(grantee, sig) as (
  values
    ('anon', 'current_user_is_admin()'), ('anon', 'lesson_is_published(uuid)'),
    ('anon', 'quiz_is_published(uuid)'), ('anon', 'verify_certificate(text)'),
    ('authenticated', 'current_user_is_admin()'), ('authenticated', 'lesson_is_published(uuid)'),
    ('authenticated', 'quiz_is_published(uuid)'), ('authenticated', 'verify_certificate(text)'),
    ('authenticated', 'start_lesson(uuid)'), ('authenticated', 'complete_lesson(uuid)'),
    ('authenticated', 'issue_certificate_if_eligible(uuid)'), ('authenticated', 'submit_quiz(uuid, jsonb)'),
    ('authenticated', 'admin_list_learners()')
),
f_diff as (
  select coalesce(a.grantee, e.grantee) || ' ' || case when a.sig is null then 'MISSING EXECUTE on ' else 'UNEXPECTED EXECUTE on ' end
         || coalesce(a.sig, e.sig) as d
  from (select * from fgrant where grantee in ('anon', 'authenticated', 'PUBLIC')) a
  full join f_expected e on e.grantee = a.grantee and e.sig = a.sig
  where a.sig is null or e.sig is null
),
-- ---------------------------------------------------------------- policies, triggers, indexes
pol as (
  select tablename || '.' || policyname || ' ' || cmd || ' ' || array_to_string(roles, ',') as p
  from pg_policies where schemaname = 'public'
),
p_expected(p) as (
  values
    ('admin_allowlist.admin_allowlist_admin_read SELECT authenticated'),
    ('admin_role_events.admin_role_events_admin_read SELECT authenticated'),
    ('certificates.certificates_admin_revoke UPDATE authenticated'),
    ('certificates.certificates_read_own_or_admin SELECT authenticated'),
    ('courses.courses_admin_manage ALL authenticated'),
    ('courses.courses_read_published SELECT anon,authenticated'),
    ('lesson_progress.progress_select_own_or_admin SELECT authenticated'),
    ('lessons.lessons_admin_manage ALL authenticated'),
    ('lessons.lessons_read_published SELECT anon,authenticated'),
    ('modules.modules_admin_manage ALL authenticated'),
    ('modules.modules_read_published SELECT anon,authenticated'),
    ('profiles.profiles_select_self_or_admin SELECT authenticated'),
    ('profiles.profiles_update_self_or_admin UPDATE authenticated'),
    ('quiz_answer_keys.quiz_answer_keys_admin_only ALL authenticated'),
    ('quiz_attempts.quiz_select_own_or_admin SELECT authenticated'),
    ('quiz_options.quiz_options_admin_manage ALL authenticated'),
    ('quiz_options.quiz_options_read_published SELECT anon,authenticated'),
    ('quiz_questions.quiz_questions_admin_manage ALL authenticated'),
    ('quiz_questions.quiz_questions_read_published SELECT anon,authenticated'),
    ('quizzes.quizzes_admin_manage ALL authenticated'),
    ('quizzes.quizzes_read_published SELECT anon,authenticated'),
    ('user_roles.roles_select_self_or_admin SELECT authenticated')
),
trg as (
  select n.nspname || '.' || c.relname || '.' || t.tgname as t, t.tgenabled
  from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace
  where not t.tgisinternal and (n.nspname = 'public' or (n.nspname = 'auth' and c.relname = 'users'))
),
tr_expected(t) as (
  values
    ('auth.users.on_auth_user_created'), ('auth.users.on_auth_user_updated_check_admin'),
    ('public.admin_allowlist.admin_allowlist_mirror'), ('public.admin_allowlist.admin_allowlist_validate'),
    ('public.courses.courses_set_updated_at'), ('public.lessons.lessons_set_updated_at'),
    ('public.profiles.profiles_set_updated_at'), ('public.quiz_answer_keys.quiz_answer_keys_set_updated_at'),
    ('public.quiz_answer_keys.quiz_answer_keys_validate'), ('public.quiz_options.quiz_options_cleanup_answer_key'),
    ('public.quiz_questions.quiz_questions_set_updated_at'), ('public.quizzes.quizzes_set_updated_at'),
    ('public.quizzes.quizzes_validate'), ('public.user_roles.user_roles_enforce_single_admin')
),
-- ---------------------------------------------------------------- data (guarded: works before the migration too)
users_m as (
  select au.id, au.email_confirmed_at, au.deleted_at, lower(au.email) = 'jaykaransingh9388@gmail.com' as is_designated,
         case when lower(au.email) = 'jaykaransingh9388@gmail.com' then au.email
              else left(split_part(au.email, '@', 1), 2) || '***@' || split_part(au.email, '@', 2) end as email_masked
  from auth.users au
),
allow as (
  select v.x0::text::uuid as user_id
  from (select case when to_regclass('public.admin_allowlist') is null then null
                    else query_to_xml('select user_id from public.admin_allowlist', false, false, '') end as doc) q
  cross join lateral unnest(xpath('/table/row/user_id/text()', q.doc)) v(x0)
),
checks(n, check_name, status, expected, actual) as (
  -- 1. Table privileges
  select 1, 'Table privileges for anon, authenticated and PUBLIC are exactly the intended matrix',
         case when not exists (select 1 from t_diff) then 'PASS' else 'FAIL' end,
         'anon: SELECT on 6 published-content tables; authenticated: SELECT/INSERT/UPDATE/DELETE on 7 content tables (RLS: admin only), SELECT on the other 7; PUBLIC: none',
         coalesce((select string_agg(d, '; ' order by d) from t_diff), 'matches')
  union all
  select 2, 'No TRUNCATE, TRIGGER or REFERENCES for anon, authenticated or PUBLIC on any public table or view',
         case when not exists (select 1 from tgrant where grantee in ('anon', 'authenticated', 'PUBLIC')
                                 and privilege_type in ('TRUNCATE', 'TRIGGER', 'REFERENCES')) then 'PASS' else 'FAIL' end,
         'none',
         coalesce((select string_agg(grantee || ' ' || privilege_type || ' on ' || relname, '; ' order by relname, grantee, privilege_type)
                   from tgrant where grantee in ('anon', 'authenticated', 'PUBLIC') and privilege_type in ('TRUNCATE', 'TRIGGER', 'REFERENCES')), 'none')
  union all
  select 3, 'No direct INSERT/UPDATE/DELETE by anon/authenticated on profiles, user_roles, lesson_progress, quiz_attempts, certificates, admin_allowlist, admin_role_events',
         case when not exists (select 1 from tgrant where grantee in ('anon', 'authenticated', 'PUBLIC')
                                 and privilege_type in ('INSERT', 'UPDATE', 'DELETE')
                                 and relname in ('profiles', 'user_roles', 'lesson_progress', 'quiz_attempts', 'certificates', 'admin_allowlist', 'admin_role_events'))
              then 'PASS' else 'FAIL' end,
         'none (writes go through SECURITY DEFINER functions; only the column grants in check 4 remain)',
         coalesce((select string_agg(grantee || ' ' || privilege_type || ' on ' || relname, '; ' order by relname, grantee, privilege_type)
                   from tgrant where grantee in ('anon', 'authenticated', 'PUBLIC') and privilege_type in ('INSERT', 'UPDATE', 'DELETE')
                     and relname in ('profiles', 'user_roles', 'lesson_progress', 'quiz_attempts', 'certificates', 'admin_allowlist', 'admin_role_events')), 'none')
  union all
  select 4, 'Column-level grants for anon, authenticated and PUBLIC are exactly the intended four',
         case when (select coalesce(array_agg(g order by g), '{}') from cgrant) = (select array_agg(g order by g) from c_expected) then 'PASS' else 'FAIL' end,
         (select string_agg(g, '; ' order by g) from c_expected),
         coalesce((select string_agg(g, '; ' order by g) from cgrant), 'none')
  union all
  select 5, 'No sequence privileges for anon, authenticated or PUBLIC; none for service_role on admin_role_events_id_seq',
         case when not exists (select 1 from sgrant) then 'PASS' else 'FAIL' end,
         'none', coalesce((select string_agg(g, '; ' order by g) from sgrant), 'none')
  union all
  select 6, 'service_role can only read admin_allowlist and admin_role_events',
         case when (select coalesce(string_agg(relname || ':' || privilege_type, ',' order by relname, privilege_type), '')
                    from tgrant where grantee = 'service_role' and relname in ('admin_allowlist', 'admin_role_events'))
                   = 'admin_allowlist:SELECT,admin_role_events:SELECT' then 'PASS' else 'FAIL' end,
         'admin_allowlist: SELECT; admin_role_events: SELECT',
         coalesce((select string_agg(relname || ': ' || privs, '; ' order by relname) from (
           select relname, string_agg(privilege_type, ',' order by privilege_type) as privs from tgrant
           where grantee = 'service_role' and relname in ('admin_allowlist', 'admin_role_events') group by 1) s), 'none')
  union all
  select 7, 'service_role privileges on the other tables (Supabase standard: it bypasses RLS and is never sent to browsers)',
         'INFO', 'unchanged by Phase 2',
         coalesce((select string_agg(relname || ': ' || privs, '; ' order by relname) from (
           select relname, string_agg(privilege_type, ',' order by privilege_type) as privs from tgrant
           where grantee = 'service_role' and relname not in ('admin_allowlist', 'admin_role_events') group by 1) s), 'none')
  union all
  -- 2. Functions
  select 8, 'Function EXECUTE for anon, authenticated and PUBLIC is exactly the intended list',
         case when not exists (select 1 from f_diff) then 'PASS' else 'FAIL' end,
         'anon: current_user_is_admin, lesson_is_published, quiz_is_published, verify_certificate; authenticated: those 4 + start_lesson, complete_lesson, issue_certificate_if_eligible, submit_quiz, admin_list_learners; PUBLIC: none',
         coalesce((select string_agg(d, '; ' order by d) from f_diff), 'matches')
  union all
  select 9, 'Only the database owner can execute bootstrap_admin and revoke_admin',
         case when exists (select 1 from fn where sig = 'bootstrap_admin(uuid)') and exists (select 1 from fn where sig = 'revoke_admin(uuid, text)')
                   and not exists (select 1 from fgrant g join fn f on f.sig = g.sig
                                   where g.sig in ('bootstrap_admin(uuid)', 'revoke_admin(uuid, text)')
                                     and g.grantee <> (select f2.proowner::regrole::text from fn f2 where f2.sig = g.sig))
              then 'PASS' else 'FAIL' end,
         'both functions exist; EXECUTE held by their owner only',
         coalesce((select string_agg(distinct g.sig || ' to ' || g.grantee, '; ') from fgrant g
                   where g.sig in ('bootstrap_admin(uuid)', 'revoke_admin(uuid, text)')), 'functions missing')
  union all
  select 10, 'Every SECURITY DEFINER function in public pins search_path',
         case when not exists (select 1 from fn where prosecdef and not exists (select 1 from unnest(proconfig) c where c like 'search_path=%'))
              then 'PASS' else 'FAIL' end,
         'none without search_path',
         coalesce((select string_agg(sig, '; ' order by sig) from fn where prosecdef
                     and not exists (select 1 from unnest(proconfig) c where c like 'search_path=%')), 'none')
  union all
  -- 3. RLS, policies, triggers, indexes
  select 11, 'Row Level Security is enabled on every table in public',
         case when not exists (select 1 from rel where relkind in ('r', 'p') and not relrowsecurity)
                   and (select count(*) from rel where relkind in ('r', 'p')) = 14 then 'PASS' else 'FAIL' end,
         '14 tables, all with RLS',
         (select count(*) from rel where relkind in ('r', 'p')) || ' tables; without RLS: '
           || coalesce((select string_agg(relname, ', ' order by relname) from rel where relkind in ('r', 'p') and not relrowsecurity), 'none')
  union all
  select 12, 'No views or foreign tables in public (they could bypass RLS through the API)',
         case when not exists (select 1 from rel where relkind in ('v', 'm', 'f')) then 'PASS' else 'FAIL' end,
         'none', coalesce((select string_agg(relname, ', ' order by relname) from rel where relkind in ('v', 'm', 'f')), 'none')
  union all
  select 13, 'Policy set is exactly the intended 22 policies (table.policy command roles)',
         case when (select coalesce(array_agg(p order by p), '{}') from pol) = (select array_agg(p order by p) from p_expected) then 'PASS' else 'FAIL' end,
         '22 policies; no learner INSERT/UPDATE policies on progress, attempts or certificates',
         (select count(*) from pol) || ' policies'
           || coalesce('; missing: ' || (select string_agg(p, ', ' order by p) from p_expected where p not in (select p from pol)), '')
           || coalesce('; unexpected: ' || (select string_agg(p, ', ' order by p) from pol where p not in (select p from p_expected)), '')
  union all
  select 14, 'All 14 intended triggers exist and are enabled (auth.users and public)',
         case when not exists (select 1 from tr_expected e where not exists (select 1 from trg where trg.t = e.t and trg.tgenabled <> 'D'))
              then 'PASS' else 'FAIL' end,
         (select string_agg(t, ', ' order by t) from tr_expected),
         coalesce('missing or disabled: ' || (select string_agg(e.t, ', ' order by e.t) from tr_expected e
                    where not exists (select 1 from trg where trg.t = e.t and trg.tgenabled <> 'D')), 'all present')
           || coalesce('; other triggers: ' || (select string_agg(t, ', ' order by t) from trg where t not in (select t from tr_expected)), '')
  union all
  select 15, 'Single-administrator unique indexes exist',
         case when to_regclass('public.admin_allowlist_single_row_idx') is not null
                   and to_regclass('public.user_roles_single_admin_idx') is not null then 'PASS' else 'FAIL' end,
         'admin_allowlist_single_row_idx, user_roles_single_admin_idx',
         concat_ws(', ', to_regclass('public.admin_allowlist_single_row_idx')::text, to_regclass('public.user_roles_single_admin_idx')::text)
  union all
  -- 4. Admin state
  select 16, 'Admin state: at most one allowlisted user, who is the verified designated account, and user_roles admins mirror the allowlist',
         case when to_regclass('public.admin_allowlist') is null then 'FAIL'
              when (select count(*) from allow) <= 1
                   and not exists (select 1 from allow a left join users_m u on u.id = a.user_id
                                   where u.id is null or not u.is_designated or u.email_confirmed_at is null or u.deleted_at is not null)
                   and (select coalesce(array_agg(user_id order by user_id), '{}') from allow)
                       = (select coalesce(array_agg(user_id order by user_id), '{}') from public.user_roles where role = 'admin')
              then 'PASS' else 'FAIL' end,
         '0 or 1 allowlisted (0 until bootstrap_admin is run, unless carried over); same user(s) as user_roles admin',
         'allowlisted: ' || coalesce((select string_agg(u.email_masked, ', ') from allow a left join users_m u on u.id = a.user_id), 'none')
           || '; user_roles admin: ' || coalesce((select string_agg(u.email_masked, ', ') from public.user_roles r
                                                   join users_m u on u.id = r.user_id where r.role = 'admin'), 'none')
  union all
  -- 5. Back-fill
  select 17, 'Display-name back-fill: no empty name that could be filled from full_name remains',
         case when (select count(*) from public.profiles p join auth.users u on u.id = p.id
                    where p.display_name = '' and coalesce(btrim(u.raw_user_meta_data ->> 'full_name'), '') <> ''
                      and char_length(btrim(u.raw_user_meta_data ->> 'full_name')) <= 100) = 0 then 'PASS' else 'FAIL' end,
         '0',
         (select count(*) from public.profiles p join auth.users u on u.id = p.id
          where p.display_name = '' and coalesce(btrim(u.raw_user_meta_data ->> 'full_name'), '') <> ''
            and char_length(btrim(u.raw_user_meta_data ->> 'full_name')) <= 100)::text
  union all
  select 18, 'Profile name constraint present (NOT VALID: existing rows not checked, new writes limited to 100 characters)',
         case when exists (select 1 from pg_constraint where conrelid = 'public.profiles'::regclass and conname = 'profiles_display_name_length')
              then 'PASS' else 'FAIL' end,
         'profiles_display_name_length present',
         coalesce((select conname || case when convalidated then ' (validated)' else ' (NOT VALID)' end
                   from pg_constraint where conrelid = 'public.profiles'::regclass and conname = 'profiles_display_name_length'), 'missing')
  union all
  select 19, 'Profiles still empty / names over 100 characters (compare with pre-flight keys 12-14)', 'INFO',
         'empty = pre-flight empty_display_name minus the filled ones; over-100 unchanged',
         'empty: ' || (select count(*) from public.profiles where display_name = '')
           || '; longer than 100: ' || (select count(*) from public.profiles where char_length(display_name) > 100)
  union all
  -- 6. Data counts (must equal the Stage 2 pre-flight numbers)
  select 20, 'Record counts (must equal the pre-flight report: keys 04, 06, 07, 12)', 'INFO',
         'identical to pre-flight',
         'auth.users ' || (select count(*) from auth.users) || '; profiles ' || (select count(*) from public.profiles)
           || '; user_roles ' || (select count(*) from public.user_roles)
           || '; courses ' || (select count(*) from public.courses) || '; modules ' || (select count(*) from public.modules)
           || '; lessons ' || (select count(*) from public.lessons)
           || '; lesson_progress ' || (select count(*) from public.lesson_progress)
           || ' (completed ' || (select count(*) from public.lesson_progress where status = 'completed') || ')'
           || '; quiz_attempts ' || (select count(*) from public.quiz_attempts)
           || '; certificates ' || (select count(*) from public.certificates)
  union all
  -- 7. Context (not changed by Phase 2)
  select 21, 'Schema public privileges (anon/authenticated need USAGE only; not changed by Phase 2)', 'INFO', 'USAGE',
         (select string_agg(case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type, '; ' order by 1)
          from pg_namespace n cross join lateral aclexplode(n.nspacl) x
          where n.nspname = 'public' and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated')))
  union all
  select 22, 'Default privileges for FUTURE objects in public (Supabase grants these; every later migration must revoke them per object)', 'INFO',
         'reminder only',
         coalesce((select string_agg(d.defaclrole::regrole::text || ' creates ' || case d.defaclobjtype when 'r' then 'tables' when 'S' then 'sequences' when 'f' then 'functions' when 'T' then 'types' else d.defaclobjtype::text end || ': '
                                     || (select string_agg(distinct case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end, ',')
                                         from aclexplode(d.defaclacl) x
                                         where x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated')), '; ')
                   from pg_default_acl d where d.defaclnamespace = 'public'::regnamespace), 'none')
)
select n, check_name, status, expected, actual from (
  select 0 as n, 'OVERALL' as check_name,
         case when exists (select 1 from checks where status = 'FAIL') then 'FAIL' else 'PASS' end as status,
         'no FAIL rows' as expected,
         coalesce('failed checks: ' || (select string_agg(n::text, ', ' order by n) from checks where status = 'FAIL'), 'all checks passed') as actual
  union all
  select * from checks
) r
order by n;
