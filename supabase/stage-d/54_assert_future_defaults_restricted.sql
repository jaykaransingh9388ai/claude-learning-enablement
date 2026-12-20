-- Stage D rollback, part 54: the safer future-object defaults set by Stage D part 20 are still in place
-- after the rollback (deliberately kept): no default privilege of postgres in public for anon or
-- authenticated on tables, sequences or functions.
do $$
declare
  v_list text;
begin
  select string_agg(e, ',' order by e) into v_list from (
    select d.defaclobjtype::text || ' ' || x.grantee::regrole::text || '=' || x.privilege_type as e
    from pg_default_acl d cross join lateral aclexplode(d.defaclacl) x
    where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 'public'::regnamespace
      and x.grantee <> 0 and x.grantee::regrole::text in ('anon', 'authenticated')) s;
  if v_list is not null then
    raise exception 'STOP (defaults check): future-object defaults in public are no longer restricted: %. Nothing was committed.', v_list;
  end if;
  raise notice 'FUTURE-OBJECT DEFAULTS PRESERVED: nothing for anon or authenticated on new tables, sequences or functions in public.';
end;
$$;
