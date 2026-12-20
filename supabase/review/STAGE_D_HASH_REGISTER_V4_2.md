# Stage D SHA-256 hash register, v4.2

> **Superseded by `STAGE_D_HASH_REGISTER_V4_4.md` (v4.4, sources `8c68b86f8cf2`). Kept unchanged below as the v4.2/v4.3 record; its generated files must no longer be used.**

> **Version 4.2, 2026-12-12. Supersedes v4.1 (`STAGE_D_HASH_REGISTER.md`, kept unchanged as the
> v4.1 record).** Nothing here has been executed against any database. No rehearsal has been run on
> v4.2.
>
> **Sources commit: `fa20480`** (`fa20480b8e8b`). The generated files name it on line 1 and were
> committed in `d933a40`. To reproduce them byte for byte, check out `fa20480` with a clean tree and
> run the builder. A build at any later commit has a different line 1, and therefore a different
> hash, even if no source changed.

## Generated files (`supabase/stage-d/generated/`)

| File | Lines | SHA-256 |
|---|---|---|
| `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1673 | `f43c38783ec0cf4fd9015d1af982da9cd165a681b63377f37634fdc2bb11a0f8` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1669 | `276ec9305c029f132a250aadd5c446497a967a4264817229a39ba186557341a2` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1656 | `e0e44e091144293b80ff4ab11fc872303a90fa3a77a4dc3f5ec7952a39102613` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1652 | `4fffc77c05611b99ddbc74ac53a18bb12dc69860f4be328961f6ea1321ab7396` |
| `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 969 | `4bc60bbd3f43931cfa5be534b1a60a55103b51ae8439101ad285304af1b8585f` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 964 | `37dc2761a6ca4ad1316b068faf479d65af7501cbcc1e86528aaa072292b8962b` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 937 | `f1ae1e2c41e8f2226f8f3eef253f9a874d4bcaabd8cde7fce5f8e6eaed041328` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 932 | `118b823bf7efd13c468370de9f965b777519721ec314a2c10c14e75308a7aacc` |

**Comparison with v4.1** (checked byte for byte, `supabase/stage-d/logs/v4.2-static-checks.log`):
- **Apply files:** each equals the v4.1 file with the new part 30, line 1 excepted.
- **Rollback files:** each equals the v4.1 file with the new part 30 moved before part 50, and with
  the one header line describing the order updated, line 1 excepted.
- Nothing else differs.

## Sources at `fa20480`

| File | SHA-256 | Status |
|---|---|---|
| `supabase/migrations/202612110001_phase2_security_hardening.sql` | `c23133c0949a4fde37ef8944c9a6c90ebbc8b8266c86c53785ac41007c4f8dbb` | **Unchanged** (as reviewed) |
| `supabase/rollback/202612110001_phase2_security_hardening_down.sql` | `0ddbf2ce3ef4a8a08be0d1cba8eec507c3ef7c48040c17751bd247f8d89df3c5` | **Unchanged**; never run alone |
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `8d9f83e75c9ee8a2c700c1d50c4e910aa3ad6bc0a69277ac94a93a2c2c9debcc` | **Changed in v4.2**: Q0 added (v4.1: `c0bc9f0c…90c7`) |
| `scripts/build-dev-sql.sh` | `fd1fc2d3becd4bf7f6688c50283052bf6b21214e28ad3b184e166ec38abd29a4` | **Changed in v4.2**: rollback order 30 → 50 (v4.1: `ceca26af…76091`). Other actions give identical output |
| `supabase/stage-d/50_rollback_refuse_if_data.sql` | `6cb3728d4d472f03113f2e7b600a008d3f66816eb3bf2be67eaed7eb4cdc68d6` | Unchanged (only its position moved) |
| `supabase/stage-d/10_preflight_stage_c_state.sql` | `9ddfdcbbcbd4189a502c261bba69260d453630d797049a2399788f5be45ad184` | Unchanged since v3 |
| Parts 20, 21 (both), 22, 41, 42 (both), 52, 53, 54 | as in v4.1 register | Unchanged since v2 |
| `supabase/dev/01_assert_development_project.sql` (guard) | `88885ab07c6d23eb0a3064723782b518591078d780701bd0be7da2be946ae36b` | Unchanged |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` | Unchanged |

## Rehearsal tooling

| File | SHA-256 | Status |
|---|---|---|
| `scripts/tests/test-stage-d.sh` (harness) | `06a1a73def5a425d0f0c6a33a15b7814680a30e5696434cd4702d1104e701397` | **Changed in v4.2** (R1, R2, D-T16a) (v4.1: `0770c1e3…41c6`) |
| `scripts/tests/test-build-stage-d.sh` | `13a0a26c5a60f316376811b890c677c83f299f91dd398165d3d4b1750cd22208` | **Changed in v4.2**: expects the new rollback order (v4.1: `2f79cef0…c5504`) |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` | Unchanged since v3 |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` | Unchanged since v2.1 |
| `supabase/reports/acl_inventory_all_grantees.sql` | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` | Unchanged since v4 |
| `scripts/tests/parse-check-sql.py` | `6c2a9f086a11c77af77c7947ceec1ad88bf833ec96663a42aea9c9106ff6afb5` | Unchanged |

## Run 1 evidence (unchanged since `a861fad`)

| File | SHA-256 |
|---|---|
| `supabase/stage-d/rehearsal/run1-17.12.0.002-885-b8f8rdwe.tar.gz` | `1908e1cd281c1fe671c4b8705ffcb9280e6ce945202a25eac342ab18e5577098` |
| `supabase/stage-d/rehearsal/run1-17.12.0.002-RESULTS.txt` | `7865f01056926adbac71f9e75b2a8789a0063757cc994f63f48e76ec31420d15` |
| `supabase/stage-d/rehearsal/run1-17.12.0.002-console.log` | `e9609fd4cdb58b0ef53fd78244b4a2c74988509d44ec6e2ca84e79d63aba5351` |

## Superseded: v4.1 generated files (sources `9b17448`; must not be used)

The v4.1 hashes are in `STAGE_D_HASH_REGISTER.md`, which is kept unchanged apart from its new
"superseded" banner.

Static-check logs for v4.2:
- `supabase/stage-d/logs/v4.2-static-checks.log`
- `v4.2-parse-check.log`
- `v4.2-test-build-stage-d.log`
