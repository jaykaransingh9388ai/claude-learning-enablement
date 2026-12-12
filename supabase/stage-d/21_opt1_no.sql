-- Stage D, part 21, D-OPT-1 DECLINED: no role-wide change. New functions created by postgres keep
-- PostgreSQL's built-in PUBLIC EXECUTE; each future migration must revoke it explicitly (as Phase 2
-- section 9 does). This build contains no statement and no assertion about the role-wide default.
do $$ begin raise notice 'D-OPT-1 DECLINED: role-wide function defaults neither changed nor checked.'; end; $$;
