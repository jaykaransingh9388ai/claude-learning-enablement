-- Claude Learning Hub: backup manifest (READ-ONLY: a single SELECT).
-- Run by scripts/supabase-backup.sh in a read-only session with row_security = off (so a table
-- whose rows would be hidden by RLS makes the query fail instead of being counted short).
-- Output, tab-separated, one line per table:
--   class   qualified_table   row_count   md5_of_rows   columns
-- class:
--   covered            in the backup scope (public, auth, storage): counted and checksummed
--   platform-excluded  managed by Supabase, deliberately not in the backup (auth.schema_migrations, storage.migrations)
--   uncovered          a table in some OTHER non-platform schema: the backup would miss it (backup fails)
--   platform           a Supabase-managed schema (listed only, not counted)
-- md5_of_rows: md5 over every row's text form (non-generated columns, in column order), sorted with
-- the "C" collation so it does not depend on the server's locale.
with t as (
  select n.nspname, c.relname,
         format('%I.%I', n.nspname, c.relname) as qname,
         case
           when (n.nspname, c.relname) in (('auth', 'schema_migrations'), ('storage', 'migrations')) then 'platform-excluded'
           when n.nspname in ('public', 'auth', 'storage') then 'covered'
           when n.nspname ~ '^(pg_|_timescaledb_|timescaledb_)' or n.nspname in (
                'information_schema', 'graphql', 'graphql_public', 'pgsodium', 'pgsodium_masks', 'pgtle', 'repack',
                'tiger', 'tiger_data', 'topology', 'vault', 'etl', 'extensions', 'pgbouncer', 'realtime',
                'supabase_migrations', '_analytics', '_realtime', '_supavisor', 'cron', 'net', 'supabase_functions',
                'dbdev', 'pgmq') then 'platform'
           else 'uncovered'
         end as class,
         (select string_agg(format('%I', a.attname), ',' order by a.attnum)
          from pg_attribute a
          where a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped and a.attgenerated = '') as cols
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where c.relkind in ('r', 'p') and not c.relispartition
    and n.nspname not in ('pg_catalog', 'information_schema', 'pg_toast')
)
select t.class, t.qname,
       coalesce((xpath('/row/n/text()', x.doc))[1]::text, ''),
       coalesce((xpath('/row/h/text()', x.doc))[1]::text, ''),
       coalesce(t.cols, '')
from t
cross join lateral (
  select case
           when t.class = 'covered' then query_to_xml(format(
             'select count(*) as n, md5(coalesce(string_agg(r::text, E''\n'' order by r::text collate "C"), '''')) as h from (select %s from %s) r',
             t.cols, t.qname), false, true, '')
           when t.class = 'uncovered' then query_to_xml(format('select count(*) as n from %s', t.qname), false, true, '')
         end as doc
) x
order by t.class, t.qname;
