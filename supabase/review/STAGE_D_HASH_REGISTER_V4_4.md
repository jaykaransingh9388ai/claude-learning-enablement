# Stage D SHA-256 hash register, v4.4

> **Version 4.4, 2026-12-12. Supersedes v4.2/v4.3 (`STAGE_D_HASH_REGISTER_V4_2.md`, kept unchanged as the v4.2 record apart from a "superseded" banner).**
> - Nothing in v4.4 has been executed against any database. Run 4 is not approved yet.
> - **Sources commit: `8c68b86f8cf2`.** The generated files name it on line 1 and were committed in `e2ce92363abc`.
> - To reproduce them byte for byte, check out `8c68b86f8cf2` with a clean tree and run the builder. A build at a later commit differs only on line 1.
> - **Decisions (2026-12-12): D-OPT-1 = YES, D-OPT-2 = YES.** The hosted pair (checklist line 7) is therefore `stage-d-opt1yes-opt2yes` and `stage-d-rollback-opt1yes-opt2yes`. All 8 are listed because the rehearsal tests every combination.

## Generated files (`supabase/stage-d/generated/`)

| File | Lines | SHA-256 |
|---|---|---|
| **`stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`** (selected) | 1706 | `369e3e2c375cbdc9674336a220e023aa3e942a41162b274309b5ad79140baac5` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1702 | `9d5f8f12c2f37697cee82972bd3aec844f8e39b6a8444f993ff1f8995ec16c81` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1689 | `2ad4dbe72258963cc01bfa5aaea08f031a111ac918ad3d90a537031418986ed4` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1685 | `0a0368377b869f69dee3fd68176117c75db265e7e48a6eb4c37bd08d253015b3` |
| **`stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`** (selected) | 1002 | `ca4f5cfd8cbeae78503f94ccca574361adc5a33305a9a328c4a13235702af430` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 997 | `fc0c27511edc76fdcf89eb91cafbeb5429678027a68e422145c9d71f9b9b3d5d` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 970 | `42425162206e6e42728d0217f4b810bb256d51849be9af36532af3f027d626ea` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 965 | `cb138d6c980672d8f0c09198cb3208fb05b6336831d7011e27713501f392f988` |

**Independent verification** (`supabase/stage-d/logs/v4.4-static-checks.log`):
- **Reconstruction.** Each file was rebuilt from its v4.3 version (= v4.2 generated) without the builder: the old parts 10 and 30 were each found exactly once and replaced by the new ones, and the commit id on line 1 was replaced. The result equals the v4.4 file byte for byte, for all 8.
- **Fresh build.** A second build at `e2ce92363abc` equals the committed files, line 1 excepted.
- Every file is 33 lines longer than in v4.2: part 10 adds 4 lines and part 30 adds 29.

## Sources at `8c68b86f8cf2`

| File | SHA-256 | Status |
|---|---|---|
| `supabase/stage-d/10_preflight_stage_c_state.sql` | `02c14fc9bf6b5389bb25d4fbf16a03dd3342a9a37241a0abff689f99132a04bd` | **Changed in v4.4**: P3 and P5 grant options (v3–v4.3: `9ddfdcbb…d245`) |
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `aa4fb2c4a63cdd1afcff0d0789653177dfc140d89038ac9d44ff70a26a9c9747` | **Changed in v4.4**: Q2, Q3 and Q5 grant options; Q11e (v4.2/v4.3: `8d9f83e7…debcc`) |
| `supabase/migrations/202612110001_phase2_security_hardening.sql` | `c23133c0949a4fde37ef8944c9a6c90ebbc8b8266c86c53785ac41007c4f8dbb` | **Unchanged** (as reviewed) |
| `supabase/rollback/202612110001_phase2_security_hardening_down.sql` | `0ddbf2ce3ef4a8a08be0d1cba8eec507c3ef7c48040c17751bd247f8d89df3c5` | **Unchanged**; never run alone |
| `scripts/build-dev-sql.sh` | `fd1fc2d3becd4bf7f6688c50283052bf6b21214e28ad3b184e166ec38abd29a4` | Unchanged since v4.2 |
| `supabase/stage-d/50_rollback_refuse_if_data.sql` | `6cb3728d4d472f03113f2e7b600a008d3f66816eb3bf2be67eaed7eb4cdc68d6` | Unchanged |
| Parts 20, 21 (both), 22, 41, 42 (both), 52, 53, 54 | as in the v4.1 register | Unchanged since v2 (checked: no diff since `2b6cb740b0b3`) |
| `supabase/dev/01_assert_development_project.sql` (guard) | `88885ab07c6d23eb0a3064723782b518591078d780701bd0be7da2be946ae36b` | Unchanged |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` | Unchanged |

## Rehearsal tooling

| File | SHA-256 | Status |
|---|---|---|
| `scripts/tests/test-stage-d.sh` (harness) | `ff563ac81631318a542c04ad7c2ffb36ba2d329478c3f287f6924a8c9cdc7885` | **Changed in v4.4**: new cases, `!` absence texts, `-x` checks (v4.3: `10d716c8…8f58`) |
| `scripts/tests/run-stage-d-rehearsal.sh` (driver) | `328f7e70dd320f78093423fb55e082209396a64ac6737d90fb117c068fdec014` | Unchanged since v4.3 |
| `scripts/tests/test-run-stage-d-driver.sh` | `ce09e12c165c17a4ee2cfaa2fb4f03e7d781d51aaa2ea4a7876251dfa83a8704` | Unchanged since v4.3 |
| `scripts/tests/test-build-stage-d.sh` | `13a0a26c5a60f316376811b890c677c83f299f91dd398165d3d4b1750cd22208` | Unchanged since v4.2 |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` | Unchanged since v3 |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` | Unchanged since v2.1 |
| `supabase/reports/acl_inventory_all_grantees.sql` | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` | Unchanged since v4 |
| `scripts/tests/parse-check-sql.py` | `6c2a9f086a11c77af77c7947ceec1ad88bf833ec96663a42aea9c9106ff6afb5` | Unchanged |

## Test counts and IDs (v4.4, confirmed against the harness source)

| Loop or group | v4.3 | v4.4 | IDs added in v4.4 |
|---|---|---|---|
| D-T2 rows (`D-T2-count`) | 15 | **17** | D-T2n (P3 grant option), D-T2o (P5 grant option) |
| D-T3 rows (`D-T3-count`) | 19 | **27** | D-T3t, D-T3u, D-T3v, D-T3w, D-T3x, D-T3x2, D-T3y, D-T3z |
| D-T16 rows per stack (`<stack>-D-T16-count`) | 15 | **15** | — |
| New `-x` cases | — | **92** | D-T2a-x … D-T2o-x (16 new; D-T2h2-x existed), D-T2k-x, D-T2j-x, D-T3t-x … D-T3z-x (8), `<stack>-D-T16-<table>-x` (60), `<stack>-D-T15a2-x` (4), `<stack>-D-T15a1-x` (2, S3/S4) |
| Expected `RESULT` per image | 224 (observed, run 3) | **326** (derived from the code, not observed) | +102 |

**Change from the counts proposed in the closure package** (D-T2 16, D-T3 24):
- **D-T2o** was added so that P5 has a grant-option case, as P3 does.
- **Q11e has 4 cases instead of 1** (D-T3x, D-T3x2, D-T3y, D-T3z), so that the table, sequence and function routes and an indirect chain are each tested, as your review asked.

**Proof that nothing was removed:** the 49 table rows of v4.3 are all present, byte-identical, among the 59 of v4.4, and no literal case ID was removed (`v4.4-static-checks.log`, "no weakening").

## Static-check logs (v4.4)

| File | SHA-256 |
|---|---|
| `supabase/stage-d/logs/v4.4-static-checks.log` | `a71605a64f67d419e8e121226c2f7cc537689d3a3dbee198603ae1419715d873` |
| `supabase/stage-d/logs/v4.4-parse-check.log` | `071526f890482cfb633852218ef77a2b29e8d459c8d1bf6754ed8edaa653c916` |
| `supabase/stage-d/logs/v4.4-test-build-stage-d.log` | `03e9b3ee756e365bc1dcc2a5ffd88053add26d4473178e98bb7a15704a3423fd` |
| `supabase/stage-d/logs/v4.4-test-run-driver.log` | `1071d05554763313c5c30b9235a33bfd50034e2fdcd20da7d767594a629e4748` |

## Rehearsal evidence (unchanged)

- Runs 1 and 2: as in `STAGE_D_HASH_REGISTER_V4_2.md` and `STAGE_D_REHEARSAL_RUN2_FAILURE_REPORT.md`.
- Run 3 (v4.3, PASS — Local Rehearsal): `STAGE_D_REHEARSAL_RUN3_REPORT.md` §4.
- None of these files changed since `f6d9ee0` (checked in the static log).

**Run 3 does not cover v4.4.**
