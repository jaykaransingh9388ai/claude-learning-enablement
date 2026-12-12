> **Superseded by `STAGE_D_HASH_REGISTER_V4_2.md` (v4.2). Kept unchanged below as the v4.1 record.**

# Stage D SHA-256 hash register

> **Version 4.1, 2026-12-12 (supersedes v4).** Every file below was produced in the repository only;
> none has been executed against any database, and the rehearsal harness has not been run.
>
> **Sources commit: `9b17448`** (`9b1744829585`). The generated files
> were committed separately in `1f76b39`. To reproduce them byte for byte, check out `9b17448` with
> a clean tree and run the builder. A build at any later commit has a different line 1, and
> therefore a different hash, even if no source changed. The test log lists other hashes because the
> test builds in a temporary copy that is not clean (`+uncommitted`).
>
> v4 -> v4.1: only part 30 changed (Q11c uses CASE to keep PUBLIC away from `pg_has_role()`; one
> comment). In each generated file, line 1 and those 6 lines differ, nothing else (checked, see
> `v4.1-static-checks.log`). The Phase 2 migration and rollback are unchanged.

## Generated files (review copies in `supabase/stage-d/generated/`)

| File | Lines | SHA-256 |
|---|---|---|
| `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1658 | `22f6c141c86a6b8049cf99addabeaa62571929b8fe338d52f62090703b43836c` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1654 | `7597079dc8f0a64a950bdee6127ceaafb0aa2cb782617ce9a7177e8cd7ef04d5` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1641 | `79b74e8cfedb22b27f57fff703808df7729ab1b9daae07566c0dd4e51c7b96c3` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1637 | `7c89235d77d1323875fd5ddbf42a97ca8d9582222271f8db41f4e151ba310674` |
| `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 954 | `3fc3601ff65fb542d1df9f4cf92b30e32175f598c428b578d97335a6788ec888` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 949 | `a434dff05896c726c5832c689a55d7fa72a06dd874a20dd74f5001d73871cd45` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 922 | `c561bc5a44115e1e56c6a57cc9c723a0c91d3e2d088521c7d9e26267fa8cb0f0` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 917 | `c4e4fb8aca73846f3b438cbc82cabfb0715355933480df99665d12a91533c158` |

Use only the pair whose options match your D-OPT-1 and D-OPT-2 decisions.

## Sources (at `9b17448`)

| File | SHA-256 | Status |
|---|---|---|
| `supabase/migrations/202612110001_phase2_security_hardening.sql` | `c23133c0949a4fde37ef8944c9a6c90ebbc8b8266c86c53785ac41007c4f8dbb` | Unchanged (as reviewed) |
| `supabase/rollback/202612110001_phase2_security_hardening_down.sql` | `0ddbf2ce3ef4a8a08be0d1cba8eec507c3ef7c48040c17751bd247f8d89df3c5` | Unchanged; never run alone (F5) |
| `supabase/dev/01_assert_development_project.sql` (guard) | `88885ab07c6d23eb0a3064723782b518591078d780701bd0be7da2be946ae36b` | Unchanged |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` | Unchanged (C2 file) |
| `supabase/stage-d/10_preflight_stage_c_state.sql` | `9ddfdcbbcbd4189a502c261bba69260d453630d797049a2399788f5be45ad184` | Unchanged since v3 (changed in v3: P1b, notice; v2: `54ae3cee…cac26`) |
| `supabase/stage-d/20_restrict_future_object_defaults.sql` | `365bf30436b1597220855a48ec51832755cc69c9b672188b7b4bae461da02aca` | Unchanged since v2 |
| `supabase/stage-d/21_opt1_yes_apply.sql` | `a283dd3629bf67937f38898c88e7843765af78633a279bbd0983e645e8cd21f4` | Unchanged since v2 |
| `supabase/stage-d/21_opt1_no.sql` | `a664196a2529a5b5e4ebe017b39bc2f2a19a1c3b18b0c37dc0221ef77116b3b3` | Unchanged since v2 |
| `supabase/stage-d/22_opt2_yes_apply.sql` | `544b3e4baa5173185d4de264cb11215a8c628c8629010343c231ed392c9d2761` | Unchanged since v2 |
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `c0bc9f0c2d354b221d39f2860015026f0483fdaede997408ecd193e1cbb090c7` | **Changed in v4.1** (Q11c CASE for PUBLIC; comment on SET ROLE table-level scope; v4: `8ff7083d…3965`). **Changed in v4** (Q11a grant option, Q11b SELECT WITH GRANT OPTION, new Q11c and Q11d, notice; v3: `6b32f89d…79b99`; v2: `0d6e8870…4b871`) |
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

## Superseded: v4 generated files (sources commit `8a5670b`; must not be used)

| File | Lines | SHA-256 |
|---|---|---|
| `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1654 | `543d4d89f91314c172909bb21d5e0f10b5129cf29b50f124e7f61d6a1d0d36f4` |
| `stage-d-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 1650 | `8e7e24528723e68dc7d9abf7e4bf11d8ed097dd77f64a3c85b96d21eec828d17` |
| `stage-d-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 1637 | `619ac48583e0a9df364072f7f4f027bd33ae2a522df512c61f5fa2ef2202bb6f` |
| `stage-d-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 1633 | `331ee60cbb9cf55c48ad238f97b906c173b6755b4eefc9592a83ebbfcf9cca38` |
| `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 950 | `4e9c327b18175a770d333885e456684caf069fffa5062da584a7c98e4c34f875` |
| `stage-d-rollback-opt1yes-opt2no-efvgqmkjscwwmosathan.sql` | 945 | `34b3b0c184251073d68b7b4ad5d8b76d9a5e110471b4536791def6cd2797534b` |
| `stage-d-rollback-opt1no-opt2yes-efvgqmkjscwwmosathan.sql` | 918 | `9411d0f5ac276e008c198797b5bee58c89cdee2ccf62f1f2aeeea2fe56f098ed` |
| `stage-d-rollback-opt1no-opt2no-efvgqmkjscwwmosathan.sql` | 913 | `97ce3e241bed90eb611708375f7fde96225f64650dbd8f212227e27d2e319ba4` |

## Superseded: v3 generated files (sources commit `7b54dc0`; must not be used)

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
git checkout 9b17448 && scripts/build-dev-sql.sh stage-d efvgqmkjscwwmosathan --opt1=yes --opt2=yes
```

Use your chosen options. The builder prints the SHA-256, which must equal the table above. It
refuses to overwrite an existing file in `dev-run/`.

## Rehearsal tooling, v4.1 (not part of any generated file)

| File | SHA-256 | Status |
|---|---|---|
| `scripts/tests/test-stage-d.sh` (harness) | `0770c1e32d31edf1ac158d1901abdffe9d2070f2e8c22b1fa2898ea5d54041c6` | **Changed in v4.1**: D-T3s also requires the Q11c label (v4: `aed8a18b…99a2`). **Changed in v4**: rows D-T3n to D-T3s; every D-T3 case also checks that no test role remains (v3: `bd2c034e…733d3`) |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` | Unchanged since v3 (v3 change: `down` also removes anonymous volumes; before: `c5f8a39f…25f48`) |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` | Unchanged since v2.1 |
| `supabase/reports/acl_inventory_all_grantees.sql` | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` | **Changed in v4**: grant options marked ("grantable") on schemas, columns, functions and default privileges (relations already were); attributes listed for every role except `pg_*` (before: 6 named roles) (v3/v2.1: `d7dc5628…8bb33`) |

All four files are in the v4 review package. Static-check logs for v4.1:
`supabase/stage-d/logs/v4.1-static-checks.log`, `v4.1-parse-check.log`, `v4.1-test-build-stage-d.log`.
(The v2, v3 and v4 logs are kept unchanged beside them.)

## Rehearsal tooling, v3 (historical; superseded by the table above)

| File | SHA-256 |
|---|---|
| `scripts/tests/test-stage-d.sh` | `bd2c034e3d5e8f2d64329ab2837daaf060a793d0989caec243540af6ad1733d3` |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` |
| `supabase/reports/acl_inventory_all_grantees.sql` | `d7dc5628135477bea658fa5bbc8db59305ce7213b404b63ab80d6f67e118bb33` |
| `supabase/stage-d/30_postcheck_stage_d_state.sql` (source) | `6b32f89d0bb8dd94058bf7ab82bbef233c433523d49fa3142373e67c51479b99` |

## v2.1 additions (historical; superseded by the table above)

| File | SHA-256 |
|---|---|
| `scripts/tests/test-stage-d.sh` | `72d60b3ec153aa56682aad6a86b8b09cc244a2d690b51689d4dd12c989d311ee` |
| `supabase/tests/stage_d_role_tests.sql` | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` |
| `supabase/reports/acl_inventory_all_grantees.sql` | `d7dc5628135477bea658fa5bbc8db59305ce7213b404b63ab80d6f67e118bb33` |
