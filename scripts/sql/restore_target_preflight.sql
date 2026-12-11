-- Claude Learning Hub: is a LOCAL restore target fresh? (READ-ONLY: a single SELECT)
-- Run by scripts/supabase-restore-verify.sh before anything is restored, with row_security = off and
-- an empty search_path. Every output line is a reason the target is NOT fresh:
--   kind <TAB> object <TAB> detail
-- No output means the target looks like a freshly started local Supabase stack.
--
-- What a fresh stack may contain, and is therefore NOT reported:
--   * the Storage service's own triggers on storage tables (see "trigger" below);
--   * Supabase's own schemas (same list as scripts/sql/backup_manifest.sql) and their contents;
--   * rows in auth.schema_migrations and storage.migrations (written by the Auth and Storage services);
--   * objects that belong to an extension;
--   * Supabase's own roles.
-- What is reported:
--   rows        any row in a table of public, auth, storage, or any other non-platform schema
--   schema      any non-platform schema other than public, auth and storage (e.g. a leftover clh_env)
--   public      any relation, function or type in public (not just tables)
--   trigger     any non-internal trigger on an auth table, and any on a storage table other than the
--               Storage service's own (function in schema storage owned by supabase_storage_admin).
--               The backup's own triggers are replayed onto auth.users; an extra one would survive
--               the restore and is NOT caught by the schema comparison if its function is in auth.
--   policy      any row-level security policy on an auth or storage table
--   role        any role that is not one of Supabase's own (roles.sql would collide with it)
with platform(nsp) as (
  values ('information_schema'), ('graphql'), ('graphql_public'), ('pgsodium'), ('pgsodium_masks'), ('pgtle'),
         ('repack'), ('tiger'), ('tiger_data'), ('topology'), ('vault'), ('etl'), ('extensions'), ('pgbouncer'),
         ('realtime'), ('supabase_migrations'), ('_analytics'), ('_realtime'), ('_supavisor'), ('cron'), ('net'),
         ('supabase_functions'), ('dbdev'), ('pgmq')
),
is_platform as (
  select n.oid, n.nspname,
         (n.nspname ~ '^(pg_|_timescaledb_|timescaledb_)' or n.nspname in (select nsp from platform)) as platform
  from pg_namespace n
),
ext_owned as (
  select objid, classid from pg_depend where deptype = 'e'
),
tables as (
  select c.oid, n.nspname, format('%I.%I', n.nspname, c.relname) as qname
  from pg_class c join is_platform n on n.oid = c.relnamespace
  where c.relkind in ('r', 'p') and not c.relispartition and not n.platform
    and (n.nspname, c.relname) not in (('auth', 'schema_migrations'), ('storage', 'migrations'))
    and not exists (select 1 from ext_owned e where e.classid = 'pg_class'::regclass and e.objid = c.oid)
)
select 'rows' as kind, t.qname as object,
       (xpath('/row/n/text()', query_to_xml(format('select count(*) as n from %s', t.qname), false, true, '')))[1]::text || ' rows' as detail
from tables t
where (xpath('/row/n/text()', query_to_xml(format('select count(*) as n from %s', t.qname), false, true, '')))[1]::text <> '0'

union all
select 'schema', format('%I', n.nspname), 'non-platform schema'
from is_platform n
where not n.platform and n.nspname not in ('public', 'auth', 'storage')

union all
select 'public', format('public.%I', c.relname), 'relation (relkind ' || c.relkind::text || ')'
from pg_class c
where c.relnamespace = 'public'::regnamespace
  and not exists (select 1 from ext_owned e where e.classid = 'pg_class'::regclass and e.objid = c.oid)

union all
select 'public', format('public.%I(%s)', p.proname, pg_get_function_identity_arguments(p.oid)), 'function'
from pg_proc p
where p.pronamespace = 'public'::regnamespace
  and not exists (select 1 from ext_owned e where e.classid = 'pg_proc'::regclass and e.objid = p.oid)

union all
select 'public', format('public.%I', t.typname), 'type (typtype ' || t.typtype::text || ')'
from pg_type t
where t.typnamespace = 'public'::regnamespace
  and t.typtype in ('c', 'd', 'e', 'r', 'm')
  and (t.typrelid = 0 or (select c.relkind from pg_class c where c.oid = t.typrelid) = 'c')
  and not exists (select 1 from ext_owned e where e.classid = 'pg_type'::regclass and e.objid = t.oid)

union all
select 'trigger', format('%I.%I: %I', n.nspname, c.relname, tg.tgname), 'calls ' || tg.tgfoid::regprocedure::text
from pg_trigger tg
join pg_class c on c.oid = tg.tgrelid
join pg_namespace n on n.oid = c.relnamespace
where n.nspname in ('auth', 'storage') and not tg.tgisinternal
  -- The Storage service creates its own triggers on its tables (e.g. updated_at maintenance): a
  -- function in schema storage owned by supabase_storage_admin, on a table owned by it. Those belong
  -- to a fresh stack. Everything else (any trigger on an auth table, or any other trigger on a
  -- storage table) is reported.
  and not (n.nspname = 'storage'
           and c.relowner = to_regrole('supabase_storage_admin')
           and exists (select 1 from pg_proc f
                       where f.oid = tg.tgfoid
                         and f.pronamespace = 'storage'::regnamespace
                         and f.proowner = to_regrole('supabase_storage_admin')))

union all
select 'policy', format('%I.%I: %I', n.nspname, c.relname, po.polname), 'row-level security policy'
from pg_policy po
join pg_class c on c.oid = po.polrelid
join pg_namespace n on n.oid = c.relnamespace
where n.nspname in ('auth', 'storage')

union all
select 'role', format('%I', r.rolname), 'not a Supabase role'
from pg_roles r
where r.rolname !~ '^(pg_|supabase_|cli_login_)'
  and r.rolname not in ('anon', 'authenticated', 'authenticator', 'dashboard_user', 'pgbouncer', 'postgres',
                        'service_role', 'pgsodium_keyholder', 'pgsodium_keyiduser', 'pgsodium_keymaker', 'pgtle_admin')

order by 1, 2;
