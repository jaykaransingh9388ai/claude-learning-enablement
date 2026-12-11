-- Claude Learning Hub: schema comparison report (READ-ONLY: a single SELECT, changes nothing).
-- Produces one row per database object with its full definition, so two projects (or a project
-- and a restored copy) can be compared line by line. It contains no table data and no personal data.
--
-- How to use:
--   SQL Editor: run it, Export -> CSV, save as e.g. production_schema.csv / development_schema.csv.
--   psql:       psql "<url>" -X -q -tA -F $'\t' -c 'set search_path = ''''' -f supabase/reports/schema_comparison.sql > report.tsv
--   Compare:    scripts/compare-schema-reports.sh a.tsv b.tsv   (or any diff tool on the sorted files)
-- For definitions to be comparable, run it with an empty search_path (the psql line above does;
-- in the SQL Editor run `set search_path = '';` in the same query first). Otherwise names in
-- definitions may or may not be schema-qualified depending on the session.
--
-- Scope: everything in schema public, plus customisations on Supabase-managed schemas (every
-- non-internal trigger on auth.* tables; every trigger on storage.* tables except the Storage
-- service's own, see the trigger section; the definition, security, settings, owner and EXECUTE
-- privileges of every function such a trigger calls outside public ("trigger_function"); RLS
-- policies on storage.*), plus schema privileges
-- and installed extensions. It does NOT cover Supabase-managed objects in auth, storage, realtime,
-- etc. (they are versioned by Supabase), roles and memberships (cluster-wide), Auth settings,
-- API settings, or Storage files.
--
-- Columns: category | object | definition
with
pub_rel as (
  select c.oid, c.relname, c.relkind, c.relowner, c.relacl, c.relrowsecurity, c.relforcerowsecurity
  from pg_class c where c.relnamespace = 'public'::regnamespace
),
-- Triggers listed by this report (see the "trigger" section below for the rules).
listed_trg as (
  select t.oid, t.tgfoid, t.tgname, t.tgenabled, n.nspname, c.relname
  from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace
  join pg_proc p on p.oid = t.tgfoid
  where not t.tgisinternal
    and (n.nspname in ('public', 'auth')
         or (n.nspname = 'storage'
             and not (c.relowner = to_regrole('supabase_storage_admin')
                      and p.pronamespace = 'storage'::regnamespace
                      and p.proowner = to_regrole('supabase_storage_admin'))))
),
rows(category, object, definition) as (
  -- Extensions (versions may legitimately differ between projects created at different times)
  select 'extension', e.extname, e.extversion || ' in ' || e.extnamespace::regnamespace::text
  from pg_extension e
  union all
  -- Schema privileges for the schemas the app touches
  select 'schema_privilege', n.nspname,
         coalesce((select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type
                                     || case when x.is_grantable then '*' else '' end as e
                   from aclexplode(coalesce(n.nspacl, acldefault('n', n.nspowner))) x) s), '')
         || ' owner=' || n.nspowner::regrole::text
  from pg_namespace n where n.nspname in ('public', 'auth', 'storage', 'extensions')
  union all
  -- Enum and other user-defined types in public
  select 'type', t.typname,
         case t.typtype when 'e' then 'enum(' || (select string_agg(quote_literal(enumlabel), ',' order by enumsortorder) from pg_enum where enumtypid = t.oid) || ')'
                        when 'd' then 'domain ' || format_type(t.typbasetype, t.typtypmod)
                        else 'type ' || t.typtype::text end
  from pg_type t
  where t.typnamespace = 'public'::regnamespace and t.typtype in ('e', 'd')
  union all
  -- Tables, views and sequences: kind, owner, RLS flags
  select 'relation', r.relname,
         'kind=' || r.relkind::text || ' owner=' || r.relowner::regrole::text
         || case when r.relkind in ('r', 'p') then ' rls=' || r.relrowsecurity || ' force_rls=' || r.relforcerowsecurity else '' end
  from pub_rel r where r.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
  union all
  -- Columns: type, nullability, default, identity, generated expression
  select 'column', r.relname || '.' || a.attname,
         format_type(a.atttypid, a.atttypmod)
         || case when a.attnotnull then ' not null' else '' end
         || coalesce(' default ' || pg_get_expr(d.adbin, d.adrelid), '')
         || case a.attidentity when 'a' then ' identity always' when 'd' then ' identity by default' else '' end
         || case a.attgenerated when 's' then ' generated stored' else '' end
  from pub_rel r
  join pg_attribute a on a.attrelid = r.oid and a.attnum > 0 and not a.attisdropped
  left join pg_attrdef d on d.adrelid = a.attrelid and d.adnum = a.attnum
  where r.relkind in ('r', 'p', 'v', 'm', 'f')
  union all
  -- Constraints (primary keys, unique, foreign keys, checks, exclusion) incl. NOT VALID state
  select 'constraint', r.relname || '.' || co.conname,
         pg_get_constraintdef(co.oid) || case when co.convalidated then '' else ' [NOT VALID]' end
  from pg_constraint co join pub_rel r on r.oid = co.conrelid
  union all
  -- Indexes (including unique and partial indexes)
  select 'index', i.relname, pg_get_indexdef(i.oid)
  from pg_index x join pg_class i on i.oid = x.indexrelid join pub_rel r on r.oid = x.indrelid
  union all
  -- Triggers. Internal triggers (tgisinternal: those PostgreSQL creates for foreign keys and other
  -- constraints) are never listed; the constraints themselves are listed under "constraint".
  --   public tables:  every trigger.
  --   auth tables:    every trigger, whatever schema its function is in. The Auth service creates no
  --                   triggers on its tables, so anything here is someone's customisation.
  --   storage tables: every trigger EXCEPT the Storage service's own. A trigger counts as the Storage
  --                   service's own only when ALL of these hold: the table is owned by
  --                   supabase_storage_admin, the trigger function is in schema storage, and that
  --                   function is owned by supabase_storage_admin (the role the service runs its
  --                   migrations as). Any other trigger on a storage table is listed. Being in the
  --                   storage or auth schema is never, on its own, a reason to leave a trigger out.
  -- The same exemption is used by scripts/sql/restore_target_preflight.sql.
  select 'trigger', lt.nspname || '.' || lt.relname || '.' || lt.tgname,
         pg_get_triggerdef(lt.oid) || ' [enabled=' || lt.tgenabled::text || ']'
  from listed_trg lt
  union all
  -- Functions called by a listed trigger and living OUTSIDE public (e.g. in auth or storage).
  -- A trigger line only names its function, so without this a change to the function's body,
  -- security, settings, owner or EXECUTE privileges would be invisible. Functions in public are
  -- already covered by "function" and "function_privilege". Functions not called by a listed
  -- trigger (the Auth service's own auth.* functions, the Storage service's own trigger functions,
  -- which the trigger rules exempt) are NOT listed: they are managed and versioned by Supabase.
  select 'trigger_function', p.oid::regprocedure::text,
         'md5=' || md5(pg_get_functiondef(p.oid)) || ' security_definer=' || p.prosecdef
         || ' volatility=' || p.provolatile::text || ' config=' || coalesce(array_to_string(p.proconfig, ';'), '')
         || ' owner=' || p.proowner::regrole::text
         || ' execute=' || coalesce((select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type as e
                                     from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x) s), '')
  from pg_proc p
  where p.oid in (select tgfoid from listed_trg) and p.pronamespace <> 'public'::regnamespace
  union all
  -- Views and materialized views
  select 'view', r.relname, pg_get_viewdef(r.oid, true)
  from pub_rel r where r.relkind in ('v', 'm')
  union all
  -- Sequences: parameters and ownership
  select 'sequence', r.relname,
         format_type(s.seqtypid, null) || ' start ' || s.seqstart || ' increment ' || s.seqincrement
         || ' min ' || s.seqmin || ' max ' || s.seqmax || ' cache ' || s.seqcache || case when s.seqcycle then ' cycle' else '' end
         || coalesce(' owned_by ' || (select dr.relname || '.' || da.attname from pg_depend dp
                                      join pg_class dr on dr.oid = dp.refobjid
                                      join pg_attribute da on da.attrelid = dp.refobjid and da.attnum = dp.refobjsubid
                                      where dp.classid = 'pg_class'::regclass and dp.objid = r.oid and dp.deptype in ('a', 'i') limit 1), '')
  from pub_rel r join pg_sequence s on s.seqrelid = r.oid
  union all
  -- Functions: full definition hash, security, settings, owner
  select 'function', p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
         'md5=' || md5(pg_get_functiondef(p.oid)) || ' security_definer=' || p.prosecdef
         || ' volatility=' || p.provolatile::text || ' config=' || coalesce(array_to_string(p.proconfig, ';'), '')
         || ' owner=' || p.proowner::regrole::text
  from pg_proc p where p.pronamespace = 'public'::regnamespace and p.prokind in ('f', 'p')
  union all
  -- RLS policies on public and storage tables
  select 'policy', schemaname || '.' || tablename || '.' || policyname,
         permissive || ' ' || cmd || ' to ' || array_to_string(roles, ',')
         || coalesce(' using ' || qual, '') || coalesce(' check ' || with_check, '')
  from pg_policies where schemaname in ('public', 'storage')
  union all
  -- Table, view and sequence privileges (all grantees, sorted)
  select 'privilege', r.relname,
         coalesce((select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type
                                     || case when x.is_grantable then '*' else '' end as e
                   from aclexplode(coalesce(r.relacl, acldefault(case when r.relkind = 'S' then 's'::"char" else 'r'::"char" end, r.relowner))) x) s), '')
  from pub_rel r where r.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
  union all
  -- Column-level privileges
  select 'column_privilege', r.relname || '.' || a.attname,
         (select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type as e
          from aclexplode(a.attacl) x) s)
  from pub_rel r join pg_attribute a on a.attrelid = r.oid and a.attnum > 0 and not a.attisdropped and a.attacl is not null
  union all
  -- Function EXECUTE privileges
  select 'function_privilege', p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
         coalesce((select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type as e
                   from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x) s), '')
  from pg_proc p where p.pronamespace = 'public'::regnamespace and p.prokind in ('f', 'p')
  union all
  -- Default privileges that will apply to FUTURE objects in public
  select 'default_privilege', d.defaclrole::regrole::text || ' ' || d.defaclobjtype::text,
         (select string_agg(e, ',' order by e) from (select case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || '=' || x.privilege_type as e
          from aclexplode(d.defaclacl) x) s)
  from pg_default_acl d where d.defaclnamespace = 'public'::regnamespace
)
select category, object, regexp_replace(coalesce(definition, ''), '\s+', ' ', 'g') as definition from rows
order by 1, 2, 3;
