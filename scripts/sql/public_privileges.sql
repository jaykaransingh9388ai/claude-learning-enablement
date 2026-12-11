-- Claude Learning Hub: exact privileges of every object in schema public, as replayable SQL (READ-ONLY).
-- Why: a new Supabase project has DEFAULT PRIVILEGES that grant everything on newly created objects
-- to anon, authenticated and service_role. pg_dump (and therefore `supabase db dump`) records
-- privileges only as differences from PostgreSQL's built-in defaults, so restoring a dump into a
-- Supabase project silently ADDS those broad grants back (tested: it undid Phase 2's revokes).
-- This file is applied LAST on restore: for every table, view, sequence and function in public it
-- revokes everything from PUBLIC and the API roles, then grants back exactly what the source had
-- (table, column and function privileges, including WITH GRANT OPTION). Owner privileges are untouched.
with rel as (
  select c.oid, c.relname, c.relkind, c.relowner, c.relacl,
         case when c.relkind = 'S' then 'SEQUENCE' else 'TABLE' end as kw
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
),
fn as (
  select p.oid, p.proowner, p.proacl,
         format('%s public.%I(%s)', case p.prokind when 'p' then 'PROCEDURE' else 'FUNCTION' end, p.proname, pg_get_function_identity_arguments(p.oid)) as obj
  from pg_proc p where p.pronamespace = 'public'::regnamespace and p.prokind in ('f', 'p')
),
stmts(ord, k, s) as (
  select 1, r.relname, format('REVOKE ALL ON %s public.%I FROM PUBLIC, anon, authenticated, service_role;', r.kw, r.relname)
  from rel r
  union all
  select 2, r.relname || x.privilege_type || x.grantee::text,
         format('GRANT %s ON %s public.%I TO %s%s;', x.privilege_type, r.kw, r.relname,
                case x.grantee when 0 then 'PUBLIC' else quote_ident(x.grantee::regrole::text) end,
                case when x.is_grantable then ' WITH GRANT OPTION' else '' end)
  from rel r cross join lateral aclexplode(coalesce(r.relacl, acldefault(case when r.relkind = 'S' then 's'::"char" else 'r'::"char" end, r.relowner))) x
  where x.grantee <> r.relowner
  union all
  select 3, r.relname || a.attname || x.privilege_type || x.grantee::text,
         format('GRANT %s (%I) ON TABLE public.%I TO %s%s;', x.privilege_type, a.attname, r.relname,
                case x.grantee when 0 then 'PUBLIC' else quote_ident(x.grantee::regrole::text) end,
                case when x.is_grantable then ' WITH GRANT OPTION' else '' end)
  from rel r join pg_attribute a on a.attrelid = r.oid and a.attnum > 0 and not a.attisdropped and a.attacl is not null
  cross join lateral aclexplode(a.attacl) x
  where x.grantee <> r.relowner
  union all
  select 4, f.obj, format('REVOKE ALL ON %s FROM PUBLIC, anon, authenticated, service_role;', f.obj)
  from fn f
  union all
  select 5, f.obj || x.grantee::text,
         format('GRANT EXECUTE ON %s TO %s%s;', f.obj,
                case x.grantee when 0 then 'PUBLIC' else quote_ident(x.grantee::regrole::text) end,
                case when x.is_grantable then ' WITH GRANT OPTION' else '' end)
  from fn f cross join lateral aclexplode(coalesce(f.proacl, acldefault('f', f.proowner))) x
  where x.grantee <> f.proowner
)
select s from stmts order by ord, k, s;
