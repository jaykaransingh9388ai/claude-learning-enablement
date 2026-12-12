# Stage D package: change log v1 → v2

> v1: commit `76f5623`. v2 sources: commit `6d48bd3`; generated files and this log: the commit that
> follows it. Each change answers one item of "Independent Review Feedback — Stage D v1 Corrections
> Required". Nothing was executed against any database.

| # | Feedback item | v1 | v2 |
|---|---|---|---|
| 1 | Optional decisions consistent | D-OPT-1 and D-OPT-2 were asserted unconditionally, so in effect mandatory | Each is a **required build option**, `--opt1=yes|no` and `--opt2=yes|no`, with no default. **Yes:** the statement plus its check. **No:** D-OPT-1 has no statement and no check (a notice only); D-OPT-2 is checked as still unchanged. All other checks are identical in every combination (part 30). The test proves each option's text is present or absent (File tests, section 3) |
| 2 | Exact pre-flight | Partial checks | `10_preflight_stage_c_state.sql` checks the role, P1 relations, P2 functions, P2b definition fingerprints, P3 exactly the 15 table grants, P4 no column grants and P5 exact C3 function EXECUTE (P3–P5 for `PUBLIC`, `anon` and `authenticated` only; other roles are not checked, see `STAGE_D_ACL_COVERAGE.md`), P6 RLS and the 19 policies, P7 auth trigger, P7b `updated_at` triggers, P7c no CREATE on `public`, P8 defaults (`dxtm-defaults`, or `restricted` after a Stage D rollback), and P9 no data. It runs after the unchanged guard (marker and cluster). It lists every difference and normalises nothing |
| 3 | Builder actions and complete files | Drafts with placeholders | `build-dev-sql.sh stage-d` and `stage-d-rollback`. All 8 assembled files are in `supabase/stage-d/generated/`. The builder enforces: one `begin;` and one `commit;`; no transaction control in any part; no CASCADE; never overwrite; production reference refused. The other actions give identical output (tested) |
| 4 | Rollback against the real source | Wrapper draft | The source rollback is included **unchanged** except its `begin;`/`commit;` lines. It is preceded by a data refusal over 14 tables and `auth.users`, the exact Stage D check and the option checks. It is followed by the unchanged C2 restriction (the 15 grants), the C3 function grants, an opt2 reset, the exact Stage C check, and checks that the defaults are kept. The design §6 lists every object the source drops |
| 5 | Test coverage | 18 tests | About 60 tests in groups A–H, each marked File, Parse, Role, Auth, Sim or Catalog. They cover both options, both default configurations, exact pre-flight and post-check rejections, all 14 tables, future tables/sequences/functions, real sign-up, learner and admin, rollback with and without data, and defaults after rollback |
| 6 | Stage C evidence categories | Single "Reported" label | Four columns: reviewed by ChatGPT, available to Claude, archived, needs archival. No C3 query is requested again. Status stays PASS WITH OBSERVATIONS |
| 7 | Frontend mapping | Not provided | Design §8. The current site makes **no** table write and only reads `profiles` and `user_roles`. The 6 functions are for future pages. No frontend change was made |
| 8 | Deliverables | — | Audit, risk register (F10–F16 new), design, test plan, checklist (decisions as separate lines), parts and builder, generated files, test logs, hash register, this log |

**Behaviour change in the builder outside Stage D:** extra arguments after `<ref>` are now refused
(exit 2) for every action, where they used to be ignored. The generated output of every existing
action is unchanged (test section 6).

**Not done (by instruction):** local database rehearsal, and any hosted step.

## v2.1 (review of v2): documents, harness and instructions. Stage D SQL unchanged

The 8 generated files and their hashes (`STAGE_D_HASH_REGISTER.md`) are **unchanged**. No SQL part
changed.

| # | Review item | Change |
|---|---|---|
| 1 | ACL coverage | New `STAGE_D_ACL_COVERAGE.md`: what is exact (PUBLIC, anon, authenticated) and what is excluded, with the reasons. New read-only `supabase/reports/acl_inventory_all_grantees.sql`. Wording corrected in the design, audit, change log and README. Gap ACL-1 (`service_role` hardening not asserted) and optional fixes ACL-1 to ACL-3 proposed for your decision |
| 2 | Stage C evidence | `supabase/evidence/stage-c/README.md` (archive slots G1–G3, hash and reconciliation steps). `BACKUP_RESTORE_EVIDENCE.md` 9.11: the reported C3 results and a draft G4 record for your confirmation. No query was run |
| 3 | Local rehearsal | `STAGE_D_LOCAL_REHEARSAL.md` (prerequisites, commands, expected results, cleanup, the manual core path). Harness `scripts/tests/test-stage-d.sh` (5 stacks per image: 4 option builds in `dxtm-defaults`, plus Supabase defaults) and `supabase/tests/stage_d_role_tests.sql`. Both prepared, **not run** |
| 4 | D-OPT-1 | `STAGE_D_OPT1_IMPACT.md`. New tests D-T12e (existing functions outside `public` unchanged), D-T12f (other creating role unaffected) and D-T12g (extension created by `postgres`, observed) |
| — | Test plan | D-T7 corrected: a denied ANALYZE is only a WARNING and VACUUM cannot run in a transaction, so both are covered by the MAINTAIN privilege. D-T15b and D-T17d compare **all-grantees** inventories |
