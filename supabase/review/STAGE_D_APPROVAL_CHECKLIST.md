# Stage D approval checklist

> **Version 2.1, 2026-12-12 (v1: commit `76f5623`).** v2.1 adds line 4a, and makes line 5 point to
> `STAGE_D_LOCAL_REHEARSAL.md`.
> - Each line is a separate approval, given in order.
> - Nothing in Stage D runs on the development project before line 9.
> - Production is never in scope.

| # | What you approve | Kind | Changes anything? | Prerequisite |
|---|---|---|---|---|
| 1 | **Independent review of this v2 package:** the parts in `supabase/stage-d/`; the builder; the 8 generated files; File and Parse test logs; hash register; documents | Review | No | — |
| 2 | **Decision D-OPT-1:** role-wide, no PUBLIC EXECUTE on future functions of `postgres` (recommended). Answer *yes* or *no*; it selects `--opt1=yes|no` | Decision | No | 1 |
| 3 | **Decision D-OPT-2:** pin `set_updated_at()` search_path (recommended, low value). Answer *yes* or *no*; it selects `--opt2=yes|no` | Decision | No | 1 |
| 4 | **Stage C closure evidence:** archive the C3 snapshot export, the full C3 checker output and the C1 → C3 comparison output **you already have**, plus one line recording the C3 approval (`STAGE_C_FINAL_AUDIT.md` §8, G1–G4). **No query is re-run** | Evidence | No | — (can be done any time before 9) |
| 4a | **Decision ACL-1 to ACL-3** (`STAGE_D_ACL_COVERAGE.md` §5): add a `service_role` check and a table-ownership check to part 30, and reword the notices. *Yes* means a small v3 SQL change, rebuilt and re-reviewed before line 5. *No* means the exclusions stand as documented | Decision | No | 1 |
| 5 | Local rehearsal L1–L4, exactly as in `STAGE_D_LOCAL_REHEARSAL.md`: both images, all 4 builds, both default configurations, rollback and re-application. **Needs its own approval** | Local execution | No hosted change | 1, 4a |
| 6 | Independent review of the local results | Review | No | 5 |
| 7 | D0/D0r: you build **only** the selected pair, `stage-d` and `stage-d-rollback` with the same `--opt1/--opt2`, from the approved commit. Check both hashes against the hash register, then check line 1 (commit and options) and the reference | Local build | No | 2, 3, 6 |
| 8 | D1 (optional): read-only snapshot on development. The Stage D pre-flight re-checks the exact C3 state anyway | Hosted, read-only | No | 7 |
| 9 | **D2: run the selected Stage D file on development** (one transaction: guard; exact Stage C check; Phase 2; future-object defaults; chosen options; exact Stage D check) | **Hosted write** | **Yes** | 4, 7 (8) |
| 10 | D3: hosted tests: `phase2_security_tests.sql` and the Stage D test file (each ends in ROLLBACK) | Hosted, no lasting change | No (rolled back) | 9 |
| 11 | D4: read-only post-check: snapshot, schema report and checker | Hosted, read-only | No | 10 |
| 12 | Stage D closure report | Evidence | No | 11 |
| — | Rollback, only if needed and only while the database is empty: the matching `stage-d-rollback` file, built with the **same** options. Never the old `rollback` action or the source file (F5) | Hosted write | Yes | Its own approval |

**Out of scope for Stage D** (each needs its own later stage and approval):
- creating or bootstrapping the administrator (Stage E);
- the frontend changes (none is needed for the current site; design §8);
- merging or deploying;
- Netlify;
- Production.
