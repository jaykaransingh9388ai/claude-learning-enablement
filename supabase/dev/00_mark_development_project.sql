-- Claude Learning Hub: mark a Supabase project as the DEVELOPMENT project.
-- Run ONCE, ONLY in the new project "claude-learning-hub-dev", right after creating it,
-- after checking in the dashboard URL that the project reference is the development one.
-- NEVER run this in the production project (mxnwudtbfzytphxkcsvv).
--
-- It creates an empty schema that nothing uses. The schema is not exposed by the API
-- (only "public" and "graphql_public" are, by default), holds no data and has no grants.
-- 01_assert_development_project.sql refuses to continue unless this marker exists, so a
-- script pasted into the wrong project's SQL Editor stops before changing anything.
begin;
do $$
begin
  if exists (select 1 from auth.users) then
    raise exception 'This project already has users. A brand-new development project has none. Stopping: check you are in claude-learning-hub-dev.';
  end if;
end;
$$;
create schema if not exists clh_env_development;
revoke all on schema clh_env_development from public;
comment on schema clh_env_development is 'Marker: this is the claude-learning-hub-dev DEVELOPMENT project. Never create this in production.';
commit;
select 'development marker present' as result where to_regnamespace('clh_env_development') is not null;
