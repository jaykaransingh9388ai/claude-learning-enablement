-- Stage D, part 20 (mandatory): safer defaults for FUTURE objects that postgres creates in schema public.
-- Schema-level entries can only remove what they themselves added: this removes the "Dxtm" table entry
-- for anon and authenticated (TRUNCATE, REFERENCES, TRIGGER, MAINTAIN on every new table) and makes sure
-- no schema-level entry gives them anything on new sequences or functions. Existing objects are not
-- touched by this part. Every future table, sequence or function then needs an explicit GRANT.
alter default privileges for role postgres in schema public revoke all on tables from anon, authenticated;
alter default privileges for role postgres in schema public revoke all on sequences from anon, authenticated;
alter default privileges for role postgres in schema public revoke all on functions from anon, authenticated;
