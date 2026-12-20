-- Stage D, part 21, D-OPT-1 APPROVED: new functions created by postgres (in ANY schema) are no longer
-- executable by PUBLIC by default. This is role-wide: PostgreSQL only allows removing the built-in
-- PUBLIC EXECUTE with a default that has no "in schema". Existing functions are not changed.
-- Checked by part 41.
alter default privileges for role postgres revoke execute on functions from public;
