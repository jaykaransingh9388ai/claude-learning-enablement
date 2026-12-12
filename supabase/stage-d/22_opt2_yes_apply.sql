-- Stage D, part 22, D-OPT-2 APPROVED: pin the search_path of the trigger function set_updated_at().
-- Its body only calls now() (pg_catalog, always searched), so behaviour is unchanged. Checked by part 42.
alter function public.set_updated_at() set search_path = '';
