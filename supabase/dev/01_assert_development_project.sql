-- Claude Learning Hub: guard for development-only scripts.
-- Paste this block FIRST, directly after "begin;", in front of any migration, test, seed or
-- rollback run in the development project. If the project is not marked as development
-- (see 00_mark_development_project.sql), it raises an error and the transaction changes nothing.
do $$
begin
  if to_regnamespace('clh_env_development') is null then
    raise exception 'STOP: this is not the marked development project (schema clh_env_development is missing). Nothing was changed.';
  end if;
end;
$$;
