-- Stage D rollback, part 53 (only in builds with D-OPT-2 approved): return set_updated_at() to its exact
-- Stage C definition (no search_path setting). It is an existing object, not a future-object default,
-- so the rollback restores it; the final Stage C state check compares its definition fingerprint.
alter function public.set_updated_at() reset search_path;
