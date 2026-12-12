-- Stage D rollback, part 52: undo the part of the Phase 2 rollback's step 4 that goes beyond the Stage C
-- state. Step 4 grants EXECUTE on handle_new_user() and set_updated_at() to anon and authenticated as
-- well as PUBLIC; Stage C left PUBLIC only (variant dxtm-defaults). current_user_is_admin() is already
-- back to anon and authenticated by step 4. Table privileges are restored by the unchanged Stage C file
-- supabase/dev/02_restrict_initial_schema_privileges.sql, which runs just before this part.
revoke execute on function public.handle_new_user(), public.set_updated_at() from anon, authenticated;
