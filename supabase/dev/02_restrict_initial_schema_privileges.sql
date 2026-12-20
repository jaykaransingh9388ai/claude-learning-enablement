-- Claude Learning Hub: restrict the initial schema's table privileges to its explicit grants.
-- Part of the Stage C file (scripts/build-dev-sql.sh initial-schema). It runs AFTER
-- supabase/migrations/202612100001_initial_schema.sql, in the SAME transaction, before COMMIT.
--
-- Why: the migration grants only what the browser client needs (its last section), but tables
-- created by role postgres ALSO receive the default privileges of role postgres in schema public.
-- Depending on the project these give anon and authenticated:
--   * everything (arwdDxtm, the usual local Supabase default), or
--   * TRUNCATE, REFERENCES, TRIGGER and MAINTAIN (Dxtm), as observed on the development project at C1.
-- RLS does not apply to TRUNCATE, TRIGGER, REFERENCES or MAINTAIN. Phase 2 section 7 removes them,
-- but only at Stage D. This step removes them in Stage C itself, so they never exist after COMMIT.
--
-- What it does, on the 8 initial-schema tables only:
--   1. revoke ALL from anon and authenticated (also removes column-level privileges of those types);
--   2. re-grant exactly the migration's own explicit grants (copied verbatim from its last section);
--   3. fail closed: if anon, authenticated or PUBLIC then hold anything other than exactly those
--      grants (table or column level), raise an exception, so the whole Stage C transaction rolls
--      back and nothing is created.
-- It changes no default privileges, no RLS policy, no function and no role outside these tables.
-- service_role is not changed (it bypasses RLS by design and is not used by the browser).

revoke all on
  public.profiles, public.user_roles, public.courses, public.modules, public.lessons,
  public.lesson_progress, public.quiz_attempts, public.certificates
from anon, authenticated;

-- Exactly the grants of 202612100001_initial_schema.sql ("Grant only the table privileges required by
-- the browser client").
grant select on public.courses, public.modules, public.lessons to anon, authenticated;
grant select, update on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select, insert, update on public.lesson_progress to authenticated;
grant select, insert on public.quiz_attempts to authenticated;
grant select on public.certificates to authenticated;

do $$
declare
  v_expected text[] := array[
    'certificates authenticated SELECT',
    'courses anon SELECT', 'courses authenticated SELECT',
    'lesson_progress authenticated INSERT', 'lesson_progress authenticated SELECT', 'lesson_progress authenticated UPDATE',
    'lessons anon SELECT', 'lessons authenticated SELECT',
    'modules anon SELECT', 'modules authenticated SELECT',
    'profiles authenticated SELECT', 'profiles authenticated UPDATE',
    'quiz_attempts authenticated INSERT', 'quiz_attempts authenticated SELECT',
    'user_roles authenticated SELECT'];
  v_actual text[];
  v_columns text[];
  v_extra text[];
  v_missing text[];
begin
  select coalesce(array_agg(e order by e), '{}') into v_actual from (
    select c.relname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type as e
    from pg_class c cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) x
    where c.oid in ('public.profiles'::regclass, 'public.user_roles'::regclass, 'public.courses'::regclass,
                    'public.modules'::regclass, 'public.lessons'::regclass, 'public.lesson_progress'::regclass,
                    'public.quiz_attempts'::regclass, 'public.certificates'::regclass)
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  select coalesce(array_agg(e order by e), '{}') into v_columns from (
    select c.relname || '.' || a.attname || ' ' || case x.grantee when 0 then 'PUBLIC' else x.grantee::regrole::text end || ' ' || x.privilege_type as e
    from pg_attribute a join pg_class c on c.oid = a.attrelid
    cross join lateral aclexplode(a.attacl) x
    where c.relnamespace = 'public'::regnamespace and a.attacl is not null
      and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated'))) s;
  select coalesce(array_agg(e order by e), '{}') into v_extra from unnest(v_actual) e where e <> all (v_expected);
  select coalesce(array_agg(e order by e), '{}') into v_missing from unnest(v_expected) e where e <> all (v_actual);
  if cardinality(v_extra) > 0 or cardinality(v_missing) > 0 or cardinality(v_columns) > 0 then
    raise exception 'STOP: initial-schema table privileges are not exactly the explicit grants. Unexpected: %. Missing: %. Column-level: %. The whole transaction is rolled back; nothing was created.',
      v_extra, v_missing, v_columns;
  end if;
  raise notice 'TABLE PRIVILEGES RESTRICTED: anon and authenticated hold exactly the initial schema''s % explicit grants.', cardinality(v_expected);
end;
$$;
