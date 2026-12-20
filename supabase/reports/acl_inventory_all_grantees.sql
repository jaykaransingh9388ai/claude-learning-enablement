-- Claude Learning Hub: ALL-GRANTEES privilege inventory (read-only).
-- Lists every privilege entry, for EVERY grantee (not only PUBLIC, anon and authenticated), on:
--   schemas (all non-system schemas), relations, columns and functions in schema public (with owners),
--   every default-privilege entry of every role (global and per schema), memberships of the API roles,
--   and the attributes of EVERY role except the built-in pg_* roles (so a role left behind is listed).
-- Every entry held WITH GRANT OPTION is marked "grantable" in the note (v4).
-- Implicit privileges are made explicit: a NULL ACL is expanded with acldefault() (owner privileges and,
-- for functions, PUBLIC EXECUTE), and is marked "implicit".
-- It only reads catalogs; it changes nothing. Output: one row per entry, tab-separated:
--   category  object  grantee  privilege  note
-- Use: psql "<local url>" -X -qAt -F $'\t' -f supabase/reports/acl_inventory_all_grantees.sql
-- (Local rehearsal only, unless a hosted read-only run is separately approved.)
with
gname as (
  select 0::oid as oid, 'PUBLIC'::text as name
  union all select oid, rolname::text from pg_roles
),
schemas as (
  select 'schema'::text as category, n.nspname::text as object, g.name as grantee, x.privilege_type as privilege,
         case when n.nspacl is null then 'implicit' else '' end || ' owner=' || n.nspowner::regrole::text
         || case when x.is_grantable then ' grantable' else '' end as note
  from pg_namespace n
  cross join lateral aclexplode(coalesce(n.nspacl, acldefault('n', n.nspowner))) x
  join gname g on g.oid = x.grantee
  where n.nspname !~ '^pg_' and n.nspname <> 'information_schema'
),
rels as (
  select case c.relkind when 'S' then 'sequence' when 'v' then 'view' when 'm' then 'matview' else 'table' end,
         'public.' || c.relname, g.name, x.privilege_type,
         case when c.relacl is null then 'implicit' else '' end || ' owner=' || c.relowner::regrole::text
         || case when x.is_grantable then ' grantable' else '' end
  from pg_class c
  cross join lateral aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) x
  join gname g on g.oid = x.grantee
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
),
cols as (
  select 'column', 'public.' || c.relname || '.' || a.attname, g.name, x.privilege_type,
         case when x.is_grantable then 'grantable' else '' end
  from pg_attribute a join pg_class c on c.oid = a.attrelid
  cross join lateral aclexplode(a.attacl) x
  join gname g on g.oid = x.grantee
  where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attnum > 0 and not a.attisdropped
),
funcs as (
  select 'function', 'public.' || p.proname || '(' || oidvectortypes(p.proargtypes) || ')', g.name, x.privilege_type,
         case when p.proacl is null then 'implicit' else '' end || ' owner=' || p.proowner::regrole::text
         || ' definer=' || p.prosecdef::text || case when x.is_grantable then ' grantable' else '' end
  from pg_proc p
  cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) x
  join gname g on g.oid = x.grantee
  where p.pronamespace = 'public'::regnamespace
),
defaults as (
  select 'default_privilege', d.defaclrole::regrole::text || ' '
         || case when d.defaclnamespace = 0 then '(all schemas)' else d.defaclnamespace::regnamespace::text end
         || ' ' || d.defaclobjtype::text, g.name, x.privilege_type,
         case when x.is_grantable then 'grantable' else '' end
  from pg_default_acl d
  cross join lateral aclexplode(d.defaclacl) x
  join gname g on g.oid = x.grantee
),
members as (
  select 'membership', r.rolname::text, m.rolname::text, 'MEMBER',
         'inherit=' || am.inherit_option::text || ' set=' || am.set_option::text || ' admin=' || am.admin_option::text
  from pg_auth_members am join pg_roles r on r.oid = am.roleid join pg_roles m on m.oid = am.member
  where r.rolname in ('anon', 'authenticated', 'service_role', 'postgres')
     or m.rolname in ('anon', 'authenticated', 'service_role', 'postgres', 'authenticator')
),
attrs as (
  select 'role_attributes', rolname::text, rolname::text,
         'super=' || rolsuper::text || ' bypassrls=' || rolbypassrls::text || ' inherit=' || rolinherit::text
         || ' login=' || rolcanlogin::text || ' createrole=' || rolcreaterole::text, ''
  from pg_roles
  where rolname !~ '^pg_'
)
select * from (
  select * from schemas union all select * from rels union all select * from cols union all select * from funcs
  union all select * from defaults union all select * from members union all select * from attrs
) s(category, object, grantee, privilege, note)
order by category, object, grantee, privilege;
