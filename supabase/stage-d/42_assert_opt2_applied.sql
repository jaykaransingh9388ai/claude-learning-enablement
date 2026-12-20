-- Stage D, part 42 (only in builds with D-OPT-2 approved): set_updated_at() pins search_path to ''.
-- Used at the end of the migration and as a rollback pre-flight.
do $$
begin
  if (select proconfig from pg_proc where oid = 'public.set_updated_at()'::regprocedure) is distinct from array['search_path=""'] then
    raise exception 'STOP (D-OPT-2 check): set_updated_at() search_path is not pinned to an empty value. Nothing was committed.';
  end if;
  raise notice 'D-OPT-2 CONFIRMED: set_updated_at() has an empty search_path.';
end;
$$;
