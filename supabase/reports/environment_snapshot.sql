-- Claude Learning Hub: environment snapshot (READ-ONLY: a single SELECT, changes nothing)
-- Run it in the SQL Editor of a project and save the result (Export -> CSV). Run it in BOTH
-- projects (production read-only, development) to compare them, and before/after a backup
-- restore to compare row counts. It returns structure and counts only: no names, emails or
-- other personal data.
--
-- Rows to compare between production and development:
--   server_version, extensions, public_columns_fingerprint (+ public_columns), auth_users_columns,
--   triggers_on_auth_users, policies, browser_role_table_grants, function_execute_grants.
-- Rows that are expected to differ: is_development_marker_present, development_marker, counts_*.
--
-- LIMITATIONS (use the other tools for these):
--   * It is a quick fingerprint, not a schema comparison. It does not show indexes, constraints,
--     column defaults, views, sequences, function bodies, column/sequence privileges or default
--     privileges. For that use supabase/reports/schema_comparison.sql + scripts/compare-schema-reports.sh.
--   * Grants are shown only for anon, authenticated and PUBLIC; functions by name and argument types only.
--   * Row counts are a moment in time, and are not a backup check. Backups are verified only by
--     scripts/supabase-restore-verify.sh (restore + per-table checksums).
--   * It sees only the database: not Auth settings, API keys, Storage files, Edge Functions,
--     Netlify, or cluster-wide roles.
--   * Development marker (Stage B, schema clh_env, table clh_env.environment_marker), two rows:
--       development_marker             what the marker says, e.g.
--                                      'environment=development; project_ref=efvgqmkjscwwmosathan;
--                                       cluster_system_identifier matches this database'
--                                      or 'no clh_env schema', 'marker schema clh_env not usable by
--                                      <role>', 'clh_env schema without marker table', 'marker rows: N
--                                      (expected exactly 1)', 'marker table not readable by <role>',
--                                      'cluster identifier not readable by <role>'.
--       is_development_marker_present  true ONLY when that row is exactly the text above for the
--                                      development project efvgqmkjscwwmosathan: one marker row,
--                                      environment development, that project_ref, and the recorded
--                                      cluster_system_identifier equal to this database's
--                                      pg_control_system().system_identifier. Anything else is false.
--     It reads the marker only through checks that cannot fail, so the snapshot still runs in a
--     project without a marker (production: 'no clh_env schema', false). The snapshot cannot read
--     the project reference of the database it runs in; the cluster identifier recorded at Stage B is
--     what ties the marker to this database. The guard
--     (supabase/dev/01_assert_development_project.sql) remains what protects each write.
--   * Last run results are not stored anywhere; export and keep the CSV.
with
cnt as (
  -- Row count of a table, or null when the table does not exist (so the query never fails).
  select t.name,
         case when to_regclass(t.name) is null then null
              else (xpath('/row/n/text()', query_to_xml('select count(*) as n from ' || t.name, false, true, '')))[1]::text::bigint
         end as n
  from unnest(array[
    'auth.users', 'auth.identities', 'auth.sessions', 'auth.mfa_factors',
    'public.profiles', 'public.user_roles', 'public.courses', 'public.modules', 'public.lessons',
    'public.lesson_progress', 'public.quiz_attempts', 'public.certificates',
    'public.admin_allowlist', 'public.admin_role_events', 'public.quizzes', 'public.quiz_questions',
    'public.quiz_options', 'public.quiz_answer_keys',
    'storage.buckets', 'storage.objects']) as t(name)
),
cols as (
  select c.relname || '.' || a.attname || ':' || format_type(a.atttypid, a.atttypmod)
         || case when a.attnotnull then ' not null' else '' end as col
  from pg_attribute a join pg_class c on c.oid = a.attrelid
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p') and a.attnum > 0 and not a.attisdropped
),
mk as (
  -- The Stage B marker, described without ever failing (see LIMITATIONS above).
  select case
    when to_regnamespace('clh_env') is null then 'no clh_env schema'
    -- USAGE first: without it even looking up a name inside clh_env raises "permission denied".
    when not has_schema_privilege('clh_env', 'USAGE') then 'marker schema clh_env not usable by ' || current_user
    when to_regclass('clh_env.environment_marker') is null then 'clh_env schema without marker table'
    when not has_table_privilege('clh_env.environment_marker', 'SELECT') then 'marker table not readable by ' || current_user
    when not has_function_privilege('pg_catalog.pg_control_system()', 'EXECUTE') then 'cluster identifier not readable by ' || current_user
    else (xpath('/row/d/text()', query_to_xml(
      'select case when count(*) <> 1 then ''marker rows: '' || count(*) || '' (expected exactly 1)''
                   else ''environment='' || min(environment) || ''; project_ref='' || min(project_ref)
                        || ''; cluster_system_identifier ''
                        || case when min(cluster_system_identifier) = (select system_identifier from pg_control_system())
                                then ''matches this database'' else ''DOES NOT MATCH this database'' end
              end as d
       from clh_env.environment_marker', false, true, '')))[1]::text
  end as d
),
mig as (
  select case when to_regclass('supabase_migrations.schema_migrations') is null then 'no CLI migration history table'
              else coalesce(array_to_string(xpath('/table/row/version/text()',
                     query_to_xml('select version from supabase_migrations.schema_migrations order by version', false, false, ''))::text[], ', '), 'empty')
         end as v
)
select n, item, value from (
  select 1 as n, 'snapshot_taken_at' as item, now()::text as value
  union all select 2, 'server_version', current_setting('server_version')
  union all select 3, 'current_user (SQL Editor runs as postgres)', current_user::text
  union all select 4, 'is_development_marker_present', coalesce((select d from mk)
              = 'environment=development; project_ref=efvgqmkjscwwmosathan; cluster_system_identifier matches this database', false)::text
  union all select 5, 'phase2_applied', (to_regclass('public.admin_allowlist') is not null)::text
  union all select 6, 'cli_migration_history', (select v from mig)
  union all select 7, 'extensions', (select string_agg(extname || ' ' || extversion || ' in ' || extnamespace::regnamespace::text, '; ' order by extname) from pg_extension)
  union all select 8, 'public_tables', (select string_agg(relname, ', ' order by relname) from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p'))
  union all select 9, 'public_columns_fingerprint', (select md5(string_agg(col, '|' order by col)) from cols)
  union all select 10, 'public_columns', (select string_agg(col, '; ' order by col) from cols)
  union all select 11, 'auth_users_columns_used_by_app', (select string_agg(attname, ', ' order by attname) from pg_attribute
              where attrelid = 'auth.users'::regclass and attname in ('id', 'email', 'email_confirmed_at', 'deleted_at', 'raw_user_meta_data') and not attisdropped)
  union all select 12, 'triggers_on_auth_users', (select coalesce(string_agg(tgname || ' -> ' || tgfoid::regproc::text, '; ' order by tgname), 'none')
              from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal)
  union all select 13, 'public_functions', (select coalesce(string_agg(proname || '(' || oidvectortypes(proargtypes) || ')', '; ' order by proname), 'none')
              from pg_proc where pronamespace = 'public'::regnamespace)
  union all select 14, 'policies', (select coalesce(string_agg(tablename || '.' || policyname || ' ' || cmd || ' ' || array_to_string(roles, ','), '; ' order by tablename, policyname), 'none')
              from pg_policies where schemaname = 'public')
  union all select 15, 'rls_disabled_tables', (select coalesce(string_agg(relname, ', ' order by relname), 'none')
              from pg_class where relnamespace = 'public'::regnamespace and relkind in ('r', 'p') and not relrowsecurity)
  union all select 16, 'browser_role_table_grants', (select coalesce(string_agg(g, '; ' order by g), 'none') from (
              select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' '
                     || string_agg(x.privilege_type, ',' order by x.privilege_type) as g
              from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) x
              where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm')
                and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))
              group by c.relname, x.grantee) s)
  union all select 17, 'function_execute_grants (anon, authenticated, PUBLIC)', (select coalesce(string_agg(g, '; ' order by g), 'none') from (
              select p.proname || ' ' || string_agg(case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end, ',' order by x.grantee) as g
              from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
              where p.pronamespace = 'public'::regnamespace and x.privilege_type = 'EXECUTE'
                and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))
              group by p.oid, p.proname) s)
  union all select 18, 'default_privileges_in_public', (select coalesce(string_agg(d.defaclrole::regrole::text || ' ' || d.defaclobjtype::text || ': ' || array_to_string(d.defaclacl, ','), '; '), 'none')
              from pg_default_acl d where d.defaclnamespace = 'public'::regnamespace)
  union all select 19, 'storage_buckets', (select case when to_regclass('storage.buckets') is null then 'no storage schema'
              else coalesce(array_to_string(xpath('/table/row/b/text()',
                     query_to_xml('select name || case when public then '' (public)'' else '' (private)'' end as b from storage.buckets order by name', false, false, ''))::text[], ', '), 'none') end)
  union all select 20, 'development_marker', coalesce((select d from mk), 'unknown')
  union all select 100 + row_number() over (order by name), 'counts_' || name, coalesce(n::text, 'table not present') from cnt
) r
order by n;
