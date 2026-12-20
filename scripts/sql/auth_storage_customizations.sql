-- Claude Learning Hub: export of OUR objects that live on Supabase-managed schemas (READ-ONLY).
-- `supabase db dump` (schema) excludes the auth and storage schemas entirely, so it silently
-- omits triggers we create on auth.users (on_auth_user_created, on_auth_user_updated_check_admin)
-- and any RLS policies on storage tables. This query generates replayable SQL for them.
-- Included: non-internal triggers on auth.* / storage.* tables whose trigger function is NOT in the
-- auth or storage schema (i.e. ours), and every RLS policy on storage.* tables.
-- Output: one SQL statement block per row; scripts/supabase-backup.sh writes it to
-- auth_storage_customizations.sql, which every restore procedure applies last.
select ddl from (
  select 1 as ord, n.nspname || '.' || c.relname || '.' || t.tgname as k,
         format('DROP TRIGGER IF EXISTS %I ON %I.%I;', t.tgname, n.nspname, c.relname) || E'\n'
         || pg_get_triggerdef(t.oid) || ';'
         || case t.tgenabled when 'D' then E'\n' || format('ALTER TABLE %I.%I DISABLE TRIGGER %I;', n.nspname, c.relname, t.tgname) else '' end as ddl
  from pg_trigger t
  join pg_class c on c.oid = t.tgrelid
  join pg_namespace n on n.oid = c.relnamespace
  join pg_proc p on p.oid = t.tgfoid
  where not t.tgisinternal and n.nspname in ('auth', 'storage')
    and p.pronamespace not in ('auth'::regnamespace, 'storage'::regnamespace)
  union all
  select 2, schemaname || '.' || tablename || '.' || policyname,
         format('DROP POLICY IF EXISTS %I ON %I.%I;', policyname, schemaname, tablename) || E'\n'
         || format('CREATE POLICY %I ON %I.%I AS %s FOR %s TO %s', policyname, schemaname, tablename, permissive, cmd,
                   (select string_agg(case when r = 'public' then 'public' else quote_ident(r) end, ', ') from unnest(roles) r))
         || coalesce(' USING (' || qual || ')', '') || coalesce(' WITH CHECK (' || with_check || ')', '') || ';'
  from pg_policies where schemaname = 'storage'
) s
order by ord, k;
