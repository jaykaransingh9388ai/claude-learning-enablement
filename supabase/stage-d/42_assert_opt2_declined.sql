-- Stage D, part 42 (only in builds with D-OPT-2 declined): set_updated_at() is exactly as Stage C
-- created it (no configuration setting), so a declined option can never be applied silently.
-- Used at the end of the migration and as a rollback pre-flight.
do $$
begin
  if (select proconfig from pg_proc where oid = 'public.set_updated_at()'::regprocedure) is not null then
    raise exception 'STOP (D-OPT-2 declined check): set_updated_at() has a configuration setting it should not have. Nothing was committed.';
  end if;
  raise notice 'D-OPT-2 DECLINED CONFIRMED: set_updated_at() unchanged (no search_path setting).';
end;
$$;
