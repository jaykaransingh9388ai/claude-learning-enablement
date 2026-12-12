# Stage D SHA-256 hash register

> **Version 3, 2026-12-12 (supersedes v2.1).** Every file below was produced in the repository only;
> none has been executed against any database.
>
> **Sources commit: `7b54dc0`** (`7b54dc088569`). The generated files name it on line 1. To
> reproduce them byte for byte, check out that commit with a clean tree and run the builder. A build
> at a later commit has a different line 1, and therefore a different hash, even if no source
> changed. The test log lists other hashes because the test builds in a temporary copy that is not
> clean (`+uncommitted`).

## Generated files (review copies in `supabase/stage-d/generated/`)

| File | Lines | SHA-256 |
|---|---|---|
| `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1618 | `4d95e33a7aad792b03efaab1c4a4ee12319cce613805f97b3b3374383db1af0e` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1614 | `a3a490ab908d17e9f9c4f13490d1165c91d5820ce2b73182c3f65a4a63d70c38` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1601 | `74f34c1aca60d206cadf04e9bd38f9215931fdee3a90138ce4383b08f4afbefd` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1597 | `83b17c9d04e4bdd69bfc61a7361d2fbdeee8057a4159f7195a5ed21343f26bd6` |
| `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 914 | `0d2fa7f454b5725b9b30724354ae4ab518fd9213638180b5012a10357b7a04ae` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 909 | `a4b03c0ed89c4769fca70d0ba6eb8a9b7d43b37907506a58ed6d148af941d704` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 882 | `dfb017f9234345ec2aa87af8e10b3914d2bb5f49f848d4447875f4e3d2d73121` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 877 | `df9ca1090d8e94c6d4cb575c4f66ac3847a41e61868162fde69a89ba0513a28e` |

Use only the pair whose options match your D-OPT-1 and D-OPT-2 decisions.

## Sources (at `7b54dc0`)

| File | SHA-256 | Status |
|---|---|---|
| `supabase/migrations/202612110001_phase2_security_hardening.sql` | `c23133c0949a4fde37ef8944c9a6c90ebbc8b8266c86c53785ac41007c4f8dbb` | Unchanged (as reviewed) |
| `supabase/rollback/202612110001_phase2_security_hardening_down.sql` | `0ddbf2ce3ef4a8a08be0d1cba8eec507c3ef7c48040c17751bd247f8d89df3c5` | Unchanged; never run alone (F5) |
| `supabase/dev/01_assert_development_project.sql` (guard) | `88885ab07c6d23eb0a3064723782b518591078d780701bd0be7da2be946ae36b` | Unchanged |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` | Unchanged (C2 file) |
| `supabase/stage-d/10_preflight_stage_c_state.sql` | `9ddfdcbbcbd4189a502c261bba69260d453630d797049a2399788f5be45ad184` | **Changed in v3** (P1b, notice; v2: `54ae3cee…cac26`) |
| `supabase/stage-d/20_restrict_future_object_defaults.sql` | `365bf30436b1597220855a48ec51832755cc69c9b672188b7b4bae461da02aca` | Unchanged since v2 |
| `supabase/stage-d/21_opt1_yes_apply.sql` | `a283dd3629bf67937f38898c88e7843765af78633a279bbd0983e645e8cd21f4` | Unchanged since v2 |
| `supabase/stage-d/21_opt1_no.sql` | `a664196a2529a5b5e4ebe017b39bc2f2a19a1c3b18b0c37dc0221ef77116b3b3` | Unchanged since v2 |
| `supabase/stage-d/22_opt2_yes_apply.sql` | `544b3e4baa5173185d4de264cb11215a8c628c8629010343c231ed392c9d2761` | Unchanged since v2 |
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `6b32f89d0bb8dd94058bf7ab82bbef233c433523d49fa3142373e67c51479b99` | **Changed in v3** (Q1b, Q11, notice; v2: `0d6e8870…4b871`) |
| `supabase/stage-d/41_assert_opt1_applied.sql` | `ba1ce118a2fe58604b57aef2808fb298ce76779b819671b2b79343fd55644558` | Unchanged since v2 |
| `supabase/stage-d/42_assert_opt2_applied.sql` | `019890dc64672ec12de8e26693fd91c00de5c88f8491943460b46627d785b6a5` | Unchanged since v2 |
| `supabase/stage-d/42_assert_opt2_declined.sql` | `1626a4f7e26097773dba2d5a0bf6141a4e918f34eccb79e3c9586fa8649725a1` | Unchanged since v2 |
| `supabase/stage-d/50_rollback_refuse_if_data.sql` | `6cb3728d4d472f03113f2e7b600a008d3f66816eb3bf2be67eaed7eb4cdc68d6` | Unchanged since v2 |
| `supabase/stage-d/52_rollback_restore_c3_function_privileges.sql` | `8cf0db4c795caf1bf22136831ba9492b4113c01fb6ba70dc4dd7c1904cc880ef` | Unchanged since v2 |
| `supabase/stage-d/53_rollback_reset_opt2.sql` | `6a97d468880762c1cbfa48da9e6f1ebd7cf0392bdf1a202c1fcb7cbe045c22a7` | Unchanged since v2 |
| `supabase/stage-d/54_assert_future_defaults_restricted.sql` | `db302a322c32cd0d8ceae0a2f4ec0198ed0d64df10b7ec4e9b585593efff6973` | Unchanged since v2 |
| `scripts/build-dev-sql.sh` | `ceca26af270c7f5bc97a3b6e3aeed34b68109d7783560aadd854d938e4c76091` | Changed (v1 at `d6fc385`: `2cb44344b3ce06d2d928dcf19368f61cdf3a2d349be642d3fc0812b2ada41b8a`); the other actions give identical output |
| `scripts/tests/test-build-stage-d.sh` | `2f79cef004627b1d48b136aec472226dc960d718d2a8769c96c9bb1bcd4c5504` | Unchanged since v2 |
| `scripts/tests/parse-check-sql.py` | `6c2a9f086a11c77af77c7947ceec1ad88bf833ec96663a42aea9c9106ff6afb5` | Unchanged since v2 |

## Superseded: v2 / v2.1 generated files (sources commit `6d48bd3`; must not be used)

| File | Lines | SHA-256 |
|---|---|---|
| `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1568 | `12fc6077f5b8628282413bd458f1f54c6ed236df412c6f24573709591ebd8dec` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1564 | `d0aeb148aa2caaa36751051d38d2c1d21b98a7ca998f0c9f711f38ca21c1d3c4` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1551 | `a91e29e901434d6b8abb44b61db5b44b36bb216da9724169d092aa978dec8618` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1547 | `fd1901386705f82ad0b3f1d655dd09f97031670a589f601330f2f75c762e39c8` |
| `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 864 | `ee16ab20f516e1319e09ff8a7f3940802dbf484adc405bfc82f235ffec1dd33b` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 859 | `4e036d5dc6c46c1236a7da04306090acbf41db92edf4c429820234190e112696` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 832 | `14d6e87757b12047315af49097e0e9d67986923e10537ea09d62c8b879c0de98` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 827 | `07fde5aac82fa6a51689e044dfde90b244d8802fe1fad2dd7bfd3d45c12989b5` |

## Superseded (v1, commit `76f5623`; must not be used)

| File | SHA-256 |
|---|---|
| `supabase/stage-d/STAGE_D_PHASE2_MIGRATION.sql` (draft with placeholders; removed) | `d2ff959d…88ab1` |
| `supabase/stage-d/STAGE_D_PHASE2_ROLLBACK.sql` (draft with placeholders; removed) | `67968904…e0c32` |

## How to check

To reproduce the generated files at the sources commit:

```bash
git checkout 7b54dc0 && scripts/build-dev-sql.sh stage-d efvgqmkjscwwmosathan --opt1=yes --opt2=yes
```

Use your chosen options. The builder prints the SHA-256, which must equal the table above. It
refuses to overwrite an existing file in `dev-run/`.

## Rehearsal tooling, v3 (not part of any generated file)

| File | SHA-256 | Status |
|---|---|---|
| `scripts/tests/test-stage-d.sh` (harness) | `bd2c034e3d5e8f2d64329ab2837daaf060a793d0989caec243540af6ad1733d3` | Changed in v3 (v2.1: `72d60b3e…311ee`) |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` | Changed in v3: `down` also removes the containers' anonymous volumes (before: `c5f8a39f…25f48`) |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` | Unchanged since v2.1 |
| `supabase/reports/acl_inventory_all_grantees.sql` | `d7dc5628135477bea658fa5bbc8db59305ce7213b404b63ab80d6f67e118bb33` | Unchanged since v2.1 |

Static-check logs for v3: `supabase/stage-d/logs/v3-static-checks.log`, `v3-parse-check.log`,
`v3-test-build-stage-d.log`. (The v2 logs are kept unchanged beside them.)

## v2.1 additions (historical; superseded by the table above)

| File | SHA-256 |
|---|---|
| `scripts/tests/test-stage-d.sh` | `72d60b3ec153aa56682aad6a86b8b09cc244a2d690b51689d4dd12c989d311ee` |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` |
| `supabase/reports/acl_inventory_all_grantees.sql` | `d7dc5628135477bea658fa5bbc8db59305ce7213b404b63ab80d6f67e118bb33` |
