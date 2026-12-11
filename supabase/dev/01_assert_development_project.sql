-- Claude Learning Hub: development-only guard. Fails closed.
-- It must run INSIDE the same transaction as the script it protects, immediately after `begin;`.
-- Do not paste it by hand: scripts/build-dev-sql.sh <action> <dev-project-ref> produces the
-- complete, ready-to-paste file (begin; guard; script; commit;) with the reference filled in.
--
-- The guard passes only if ALL of these hold; otherwise it raises an error, the transaction is
-- aborted, and nothing in the protected script is committed:
--   1. The expected reference typed for this run is 20 lowercase letters and is not production.
--   2. The marker table clh_env.environment_marker exists and holds exactly one row.
--   3. That row says environment = development and its project_ref equals the expected reference.
--   4. The live database cluster identifier (pg_control_system().system_identifier) equals the
--      identifier recorded when the marker was created. A marker copied or restored into another
--      project (including production) therefore fails, because that project has a different cluster.
--   5. The identifier can be read at all. If it cannot (permissions, platform change), it fails.
-- What it cannot do: SQL cannot see the project reference in the dashboard URL. The link between
-- "this database" and "the reference" is made once, by you, when the marker is created in the
-- project whose dashboard URL you checked; from then on (4) ensures the marker only vouches for
-- that same database. If Supabase ever rebuilds the database (for example a restore or a major
-- version upgrade), the identifier changes and the guard fails closed until the marker is
-- re-created through a separately reviewed procedure.
do $$
declare
  v_expected_ref   constant text := 'REPLACE_WITH_DEV_PROJECT_REF';
  v_production_ref constant text := 'mxnwudtbfzytphxkcsvv';
  v_sysid bigint;
  v_n integer;
  v_marker record;
begin
  if v_expected_ref !~ '^[a-z]{20}$' then
    raise exception 'GUARD STOP: the expected development reference is not set (or is not 20 lowercase letters).';
  end if;
  if v_expected_ref = v_production_ref then
    raise exception 'GUARD STOP: % is the PRODUCTION project.', v_production_ref;
  end if;
  if to_regclass('clh_env.environment_marker') is null then
    raise exception 'GUARD STOP: no development marker in this database. This is not the marked development project.';
  end if;
  select count(*) into v_n from clh_env.environment_marker;
  if v_n <> 1 then
    raise exception 'GUARD STOP: the marker table holds % rows, expected exactly 1.', v_n;
  end if;
  select * into strict v_marker from clh_env.environment_marker;
  if v_marker.environment is distinct from 'development' then
    raise exception 'GUARD STOP: the marker does not say development.';
  end if;
  if v_marker.project_ref is distinct from v_expected_ref then
    raise exception 'GUARD STOP: this database is marked as project %, but you expected %.', v_marker.project_ref, v_expected_ref;
  end if;
  begin
    select system_identifier into strict v_sysid from pg_control_system();
  exception when others then
    raise exception 'GUARD STOP: cannot read the database cluster identifier (%), so identity cannot be verified.', sqlerrm;
  end;
  if v_sysid is null or v_sysid is distinct from v_marker.cluster_system_identifier then
    raise exception 'GUARD STOP: the marker was created in a different database cluster (recorded %, this one %). It was copied or restored here; this is not the verified development database.',
      v_marker.cluster_system_identifier, coalesce(v_sysid::text, 'unknown');
  end if;
  raise notice 'GUARD PASSED: development project %, database cluster %, marked at %.', v_marker.project_ref, v_sysid, v_marker.marked_at;
end;
$$;
