-- Stage D, part 41 (only in builds with D-OPT-1 approved): the role-wide default of postgres for
-- functions exists and gives nothing to PUBLIC. Used at the end of the migration, as a rollback
-- pre-flight, and at the end of the rollback (the rollback keeps this safer default).
do $$
begin
  if not exists (
    select 1 from pg_default_acl d
    where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 0 and d.defaclobjtype = 'f'
      and not exists (select 1 from aclexplode(d.defaclacl) x where x.grantee = 0)) then
    raise exception 'STOP (D-OPT-1 check): the role-wide default that removes PUBLIC EXECUTE on new functions of postgres is missing. Nothing was committed.';
  end if;
  raise notice 'D-OPT-1 CONFIRMED: new functions of postgres are not executable by PUBLIC unless granted.';
end;
$$;
