# Stage D v4.4 change log

> **2026-12-12. Package prepared for independent review. Nothing executed:**
> - no Docker run, no local database, no Run 4;
> - no hosted Supabase query (Development or Production);
> - no Netlify change, no administrator bootstrap, no merge, no deployment.
>
> **Approved scope (your message of 2026-12-12):**
> - P-1, P-2b and D-T3t;
> - D-OPT-1 = YES and D-OPT-2 = YES.
>
> **Commits:**
> - sources `8c68b86f8cf2`;
> - generated files `e2ce92363abc`;
> - documents and logs: the commit that adds this file.
>
> The Phase 2 migration (`c23133c0…`) and rollback (`0ddbf2ce…`) are unchanged.

## 1. P-1: grant options of PUBLIC, anon and authenticated

| Part | Check | Change |
|---|---|---|
| 10 (pre-flight) | P3 table privileges | The entry text gains ` WITH GRANT OPTION` when `is_grantable` |
| 10 | P5 function EXECUTE | Same |
| 30 (post-check, also the rollback's pre-flight) | Q2 table, Q3 column, Q5 function | Same |
| 10, 30 | P4, Q4 | Unchanged: any entry already fails |

**Effect:** the expected lists are untouched and contain no grant options. A privilege that is expected but held WITH GRANT OPTION therefore no longer matches, and the check stops the transaction.

The success notices now say "none held WITH GRANT OPTION".

## 2. P-2b: Q11e (SET ROLE coverage), with its exact scope

Q11e is new, in part 30, after Q11d. It fails on any object-level ACL entry that meets all of these:
- **on exactly these 5 objects:**
  - `public.admin_allowlist` and `public.admin_role_events` (tables);
  - `public.admin_role_events_id_seq` (sequence);
  - `public.bootstrap_admin(uuid)` and `public.revoke_admin(uuid, text)` (functions);
- **for any privilege, with or without grant option:**
  - tables: SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER, MAINTAIN;
  - sequence: USAGE, SELECT, UPDATE;
  - functions: EXECUTE;
- **held by a role `service_role` is a member of** (`pg_has_role(..., 'MEMBER')`): directly or through a chain, whether the membership is inherited, usable only through SET ROLE, or neither;
- **excluding** `service_role`'s own entries (Q11a checks them exactly) and PUBLIC (Q11b; Q2/Q5).

A NULL ACL is read as the built-in default, so the owner's implicit entry counts, as in Q11a.

The message reads:

```
Q11e privileges on admin objects held by a role service_role is a member of (SET ROLE or inherited): <object> <role> <privilege>[ WITH GRANT OPTION]
```

It also fails on an **inherited** membership that grants even SELECT, which Q11b would allow. This is deliberate: Phase 2 grants `service_role` directly, and any other route is unexpected.

**Fail-closed hosted assumption:** if the hosted platform made `service_role` a member of a role holding anything on these objects, Stage D stops and commits nothing. Locally, `service_role` is a member of no role on either image (run 3 inventory).

The full table is in `STAGE_D_ACL_COVERAGE.md` §5b.

## 3. New negative tests

| ID | What it does | Required | Must be absent |
|---|---|---|---|
| D-T2n | anon SELECT on `courses` WITH GRANT OPTION (undone with `revoke grant option for`) | `STOP (Stage C state check)`, `courses anon SELECT WITH GRANT OPTION` | — |
| D-T2o | anon EXECUTE on `current_user_is_admin()` WITH GRANT OPTION (undone) | `STOP (Stage C state check)`, `current_user_is_admin() anon WITH GRANT OPTION` | — |
| D-T3t | PUBLIC column SELECT on `admin_role_events.reason` | Q11c label, `admin_role_events.reason PUBLIC SELECT`, `Q3 column privileges` | Q11d, Q11b, Q11e |
| D-T3u | anon SELECT on `courses` WITH GRANT OPTION | `Q2 table privileges`, `courses anon SELECT WITH GRANT OPTION` | — |
| D-T3v | authenticated UPDATE (`profiles.display_name`) WITH GRANT OPTION | `Q3 column privileges`, `profiles.display_name authenticated UPDATE WITH GRANT OPTION` | — |
| D-T3w | anon EXECUTE on `verify_certificate(text)` WITH GRANT OPTION | `Q5 function EXECUTE`, `verify_certificate(text) anon WITH GRANT OPTION` | — |
| D-T3x | `d_t3x` (INSERT on `admin_allowlist`) → `service_role`, inherit false, set true | Q11e label, `admin_allowlist d_t3x INSERT` | Q11a, Q11b, Q11c, Q11d |
| D-T3x2 | Chain `d_t3x2a` (DELETE WITH GRANT OPTION on `admin_role_events`) → `d_t3x2b` (inherit, set) → `service_role` (set only) | Q11e label, `admin_role_events d_t3x2a DELETE WITH GRANT OPTION` | Q11a, Q11b, Q11c, Q11d |
| D-T3y | `d_t3y` (USAGE on the sequence) → `service_role`, set only | Q11e label, `admin_role_events_id_seq d_t3y USAGE` | Q4, Q11a, Q11b |
| D-T3z | `d_t3z` (EXECUTE on `bootstrap_admin(uuid)`) → `service_role`, set only | Q11e label, `bootstrap_admin(uuid) d_t3z EXECUTE` | Q5, Q11a, Q11b |

**SET ROLE premise (D-T3x, D-T3x2, D-T3y, D-T3z).** Each statement ends with a DO block that, in the same transaction and before the post-check runs, requires all of these:
- `pg_has_role('service_role', <role>, 'SET')` is true;
- `pg_has_role(..., 'USAGE')` is false;
- the role holds the privilege;
- `service_role`'s own effective privilege is false.

Otherwise it raises `D-T3… premise not met`, and the case fails because the Q11e text is missing. A PASS therefore shows two things:
1. the privilege is reachable only by SET ROLE;
2. Q11e alone refuses it. The absent texts show the other checks do not fire.

**Harness support:** a required text starting with `!` must be absent from the output (`expect_stop`). No v4.3 text starts with `!`, so existing cases behave exactly as before.

## 4. An unchanged-database check for every negative test

**Existing before v4.4:** D-T3*-x, D-T1e-x, D-T16a-x, D-T16-x (after all 15), D-T17a-x and S5-D-T2-x.

**Added in v4.4:**

| Case | Check |
|---|---|
| D-T2a-x … D-T2o-x | Now reported for **every** D-T2 row; before, only a failure, or D-T2h2-x, was printed. Each checks that, after the undo, the schema report and the all-grantees ACL inventory equal the baseline, and that the Stage C check passes |
| D-T2k-x | The non-postgres refusal: the same comparison |
| D-T2j-x | Second application refused, on the Stage D database: state before and after equal, and the exact Stage D check passes |
| `<stack>-D-T16-<table>-x` | After **each** data refusal and **before** the test row is removed: the state equals the state before the refusals, and the exact Stage D check passes. The overall D-T16-x is kept |
| `<stack>-D-T15a2-x` (all stacks), `<stack>-D-T15a1-x` (S3, S4) | Wrong-option rollback refused: state unchanged and the exact Stage D check passes |

The snapshot (schema report and ACL inventory) contains no row counts or sequence values, so a test row does not affect the per-row D-T16 comparison.

## 5. Final test counts and IDs

| | v4.3 | v4.4 |
|---|---|---|
| `D-T2-count` | 15 | **17** |
| `D-T3-count` | 19 | **27** |
| `<stack>-D-T16-count` | 15 | **15** |
| PASS lines per image | 224 (run 3, observed) | **326** (derived from the code; to be confirmed by Run 4) |

**The 102 additional PASS lines:**

| Group | Lines |
|---|---|
| D-T2n and D-T2o | 2 |
| D-T2 `-x` lines | 16 |
| D-T2k-x | 1 |
| D-T3t–z and D-T3x2, with their `-x` cases | 16 |
| D-T2j-x | 1 |
| D-T16 per-table `-x` (15 × 4) | 60 |
| D-T15a2-x (×4) and D-T15a1-x (×2) | 6 |

**Change from the closure package's estimate (D-T2 16, D-T3 24):**
- D-T2o was added so that P5 has its own grant-option case;
- Q11e has 4 cases instead of 1, so that the table, sequence and function routes and an indirect chain are each validated.

Nothing was removed. The full ID list is in `STAGE_D_HASH_REGISTER_V4_4.md` and `STAGE_D_TEST_PLAN.md`.

## 6. No weakening (checked in `v4.4-static-checks.log`)

**SQL parts.** The only lines removed from parts 10 and 30 are:
- comments;
- the five select expressions, each replaced by the same expression with the grant-option suffix;
- two notice lines, which were extended.

No line touching an expected list (`v_c3_*`, `v_table_grants`, `v_column_grants`, `v_function_grants`, Q11a's array) was added or removed.

**Harness.** The removed lines are:
- the header comment;
- the old `expect_stop` loop, now extended with `!`;
- the D-T2h2-x line, now an if/else that also reports the others;
- the two count values, now higher;
- the one-line D-T2j call, now with its `-x` check.

All 49 v4.3 test-table rows are present byte-identical, and no case ID was removed.

**Unchanged since v4.3:** the Phase 2 migration and rollback, the builder, the guard, the other parts, the stack helper, the driver, the reports and `stage_d_role_tests.sql`.

## 7. Generated files and verification

All 8 files were rebuilt from sources `8c68b86f8cf2` and committed in `e2ce92363abc`.

They were verified independently of the builder: each v4.3 file, with only parts 10 and 30 swapped and the commit id on line 1 changed, equals the v4.4 file byte for byte. A fresh build also equals them, line 1 excepted.

The hashes are in `STAGE_D_HASH_REGISTER_V4_4.md`. The selected pair (`opt1yes-opt2yes`) is:
- apply: `369e3e2c…aac5`;
- rollback: `ca4f5cfd…f430`.

## 8. Static results

| Check | Result |
|---|---|
| `bash -n`, 6 scripts | OK |
| shellcheck 0.11.0 `-S warning` | No warnings |
| Builder tests | 147/147 |
| Driver stub tests | 32/32 |
| Parser (pglast, PostgreSQL 17 grammar, PL/pgSQL bodies included) | 55/55: 24 package files and 31 test statements (D-T2n/o change and undo, all 27 D-T3 statements) |
| Run 1–3 evidence | Unchanged |

**Logs:**
- `supabase/stage-d/logs/v4.4-static-checks.log`
- `v4.4-parse-check.log`
- `v4.4-test-build-stage-d.log`
- `v4.4-test-run-driver.log`

## 9. Limitations (honest status)

- **Nothing in v4.4 has run against PostgreSQL.** Parsing proves syntax only. Run 4 will be the first time each of these is evaluated:
  - `pg_has_role(…, 'SET')`;
  - `has_table_privilege(…, 'DELETE WITH GRANT OPTION')`;
  - `revoke grant option for …` restoring the exact baseline;
  - the expected total of 326.

  If any differs, Run 4 stops and I report it. Nothing would be adjusted without your approval.
- **Q3 cannot be made absent in D-T3t:** Q3 checks every PUBLIC column grant exactly, and isolating Q11c from it would weaken Q3. This is documented.
- **Q11e covers 5 objects only.** `service_role` elsewhere, and other roles' privileges (apart from PUBLIC, anon and authenticated), remain outside the checks (`STAGE_D_ACL_COVERAGE.md` §5b).
- **Hosted unknowns:**
  - `service_role`'s memberships and the platform's grants are known only locally;
  - Q11e and the grant-option checks fail closed if the hosted state differs.
- **Stage C G1–G4 remain open.** They must be reconciled before any hosted write (checklist line 4 before line 9).

## 10. Documents updated

- **New:**
  - `STAGE_D_V4_4_CHANGELOG.md` (this file);
  - `STAGE_D_HASH_REGISTER_V4_4.md`.
- **Updated:**
  - `STAGE_D_TEST_PLAN.md`: v4.4 header and rows;
  - `STAGE_D_ACL_COVERAGE.md`: §5b;
  - `STAGE_D_SECURITY_DESIGN.md`;
  - `STAGE_D_LOCAL_REHEARSAL.md`: run 4 command, v4.4 IDs and counts;
  - `STAGE_D_APPROVAL_CHECKLIST.md`:
    - line 1 now reviews v4.4;
    - lines 2 and 3 decided YES;
    - new lines 5a (Run 4) and 6a (its review);
    - line 7 needs 6a;
  - `supabase/stage-d/README.md`;
  - `STAGE_D_HASH_REGISTER_V4_2.md`: "superseded" banner only.
