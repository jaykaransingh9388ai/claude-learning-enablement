# Stage D approval checklist

> **Version 1, 2026-12-12.** Each line is a separate approval, given in order. Nothing in Stage D
> runs on the development project before line 7. Production is never in scope.

| # | What you approve | Kind | Changes anything? | Prerequisite |
|---|---|---|---|---|
| 1 | Stage C closure: send or archive the C3 checker output, C3 export hash and schema-comparison output (`STAGE_C_FINAL_AUDIT.md` §8) | Evidence | No | — |
| 2 | Stage D design (`STAGE_D_SECURITY_DESIGN.md`), including decisions **D-OPT-1** (no PUBLIC EXECUTE on future functions; recommended) and **D-OPT-2** (pin `set_updated_at` search_path; optional) | Review | No | 1 |
| 3 | Implement: builder actions `stage-d` / `stage-d-rollback`, the new D tests (D-T6…D-T18), finalised SQL | Repository change (branch only) | Repository only | 2 |
| 4 | Local rehearsal L1–L4 on throwaway Docker stacks (no hosted access) | Local execution | No hosted change | 3 |
| 5 | Independent review of the final package: SQL, hashes, local results | Review | No | 4 |
| 6 | D0/D0r: you build the Stage D files from the approved commit and check the hashes, line 1 and the reference | Local build | No | 5 |
| 7 | D1: read-only pre-check snapshot on development (environment snapshot + schema report) | Hosted, read-only | No | 6 |
| 8 | **D2: run the Stage D file on development** (one transaction; guard; pre-flight; Phase 2; defaults; post-check) | **Hosted write** | **Yes** | 7 |
| 9 | D3: hosted tests: `phase2_security_tests.sql` and the D tests (each ends in ROLLBACK) | Hosted, read-only in effect | No (rolled back) | 8 |
| 10 | D4: read-only post-check snapshot + schema report + checker | Hosted, read-only | No | 9 |
| 11 | Stage D closure report | Evidence | No | 10 |
| — | Rollback (only if needed): the corrected `stage-d-rollback` file, never the old one | Hosted write | Yes | Its own approval |

**Out of scope for Stage D** (each needs its own later stage and approval):
- creating or bootstrapping the administrator (Stage E);
- the frontend changes;
- merging or deploying;
- Netlify;
- Production.
