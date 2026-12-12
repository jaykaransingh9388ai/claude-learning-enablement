# Stage D v4: change log for independent review

> 2026-12-12. Sources commit **`8a5670b`**; generated files committed in **`0258233`**. It
> supersedes v3 (`7b54dc0` / `a6be7f9` / `c99db4b`).
> - **Nothing was executed.** No database, no Docker container, no Supabase project (Development or
>   Production), no Netlify, no administrator bootstrap, no merge, no deployment. The harness was
>   not run.
> - Only static checks were run: the builder file tests, the PostgreSQL 17 parser, `bash -n`,
>   shellcheck and file comparisons (`supabase/stage-d/logs/v4-*.log`).
> - The Phase 2 migration (`c23133c0…`) and rollback (`0ddbf2ce…`) are **unchanged**. No technical
>   dependency required changing them.

## 1. SQL change: Q11 in part 30 (your findings 1 and 2)

Only `supabase/stage-d/30_postcheck_stage_d_state.sql` changed. Every other part, the guard, the C2
file and the builder are byte-identical to v3.

| Check | v3 | v4 |
|---|---|---|
| Q11a direct table, sequence and function ACL entries of `service_role` | Privilege names only | Each entry carries ` WITH GRANT OPTION` when `aclexplode().is_grantable` is true. Expected list unchanged (`admin_allowlist SELECT`, `admin_role_events SELECT`), so any grant option fails |
| Q11b effective table, sequence and function privileges | No grant options | Also rejects `SELECT WITH GRANT OPTION` on the 2 admin tables. Any other grant option implies a privilege Q11b already rejects |
| **Q11c (new)** column ACLs | Not checked | No column ACL entry on any column of `admin_allowlist` or `admin_role_events` for PUBLIC, `service_role`, or any role `service_role` is a member of (directly or indirectly; inherited, or reachable only through `SET ROLE`), with or without grant option |
| **Q11d (new)** effective column privileges | Not checked | `has_column_privilege('service_role', …)` on every column of the 2 tables: SELECT must hold; INSERT, UPDATE, REFERENCES and all four WITH GRANT OPTION forms must not. This includes PUBLIC, table-level grants and inherited membership |
| Success notice | | Adds `no grant option, no column privileges (direct, PUBLIC or via membership), effective column privileges SELECT only`. Still contains `STAGE D STATE CONFIRMED` |

Q11c and Q11d overlap on purpose. Q11d is what the server would allow. Q11c also catches a column
grant to a role that `service_role` can only `SET ROLE` to, which `has_column_privilege` does not
count (case D-T3r).

Because each rollback file runs part 30 first, the stricter Q11 also guards the rollback.

## 2. Negative tests (your finding 3): `scripts/tests/test-stage-d.sh`

Six new rows in the post-check rejection table. Each builds a test-only copy of the S1 Stage D file
with the statement inserted just before part 30, and expects `STOP (Stage D state check)` plus every
listed text:

| Case | Inserted statement | Required in the STOP message | Your requirement |
|---|---|---|---|
| D-T3n | `grant update (granted_by) on public.admin_allowlist to service_role` | `Q11c …`, `admin_allowlist.granted_by service_role UPDATE`, `Q11d …` | Column-level UPDATE to `service_role` |
| D-T3o | `grant select on public.admin_allowlist to service_role with grant option` | `Q11a …`, `admin_allowlist SELECT WITH GRANT OPTION`, `Q11b …` | SELECT WITH GRANT OPTION |
| D-T3p | `grant select (user_id) on public.admin_allowlist to service_role with grant option` | `Q11c …`, `admin_allowlist.user_id service_role SELECT WITH GRANT OPTION`, `admin_allowlist.user_id SELECT WITH GRANT OPTION` | Grant option at column level (additional) |
| D-T3q | `create role d_t3q nologin; grant update (email) on public.admin_role_events to d_t3q; grant d_t3q to service_role with inherit true, set false` | `Q11d …`, `admin_role_events.email UPDATE`, `admin_role_events.email d_t3q UPDATE` | Column privilege through role membership |
| D-T3r | `create role d_t3r nologin; grant select (email) on public.admin_role_events to d_t3r with grant option; grant d_t3r to service_role with inherit false, set true` | `Q11c …`, `admin_role_events.email d_t3r SELECT WITH GRANT OPTION` | Membership usable only through `SET ROLE` (additional) |
| D-T3s | `grant references (reason) on public.admin_role_events to public` | `Q11d …`, `admin_role_events.reason REFERENCES`, `admin_role_events.reason PUBLIC REFERENCES` | Column privilege through PUBLIC |

**Database unchanged, after every D-T3 case (old and new)**, reported as its own case `<case>-x`:
1. the schema report and the all-grantees ACL inventory equal the baseline taken before the
   rejections;
2. the exact Stage C check (part 10) passes;
3. no role named `d_t3*` exists.

In v3 a passing `-x` check printed nothing. It now prints `PASS <case>-x`.

`D-T3s` also trips Q3 (PUBLIC column grants). Several checks can report one change, and all problems
are listed in one message.

## 3. ACL inventory (`supabase/reports/acl_inventory_all_grantees.sql`)

The inventory is used by the unchanged-database comparison, so two changes make that comparison
cover the new tests:
- Grant options are marked `grantable` on schemas, columns, functions and default privileges.
  Relations already were.
- Role attributes are listed for **every** role except the built-in `pg_*` roles, so a role left
  behind shows up. Before, only 6 named roles were listed.

Memberships of `service_role` were already listed. The report still only reads catalogs.

## 4. Files in this review package

| File | SHA-256 | v4 status |
|---|---|---|
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `8ff7083d…3965` | Changed |
| `scripts/tests/test-stage-d.sh` | `aed8a18b…99a2` | Changed |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5…9235` | Unchanged since v3 (requested) |
| `supabase/reports/acl_inventory_all_grantees.sql` | `943d36cb…f800` | Changed (requested) |
| `supabase/tests/stage_d_role_tests.sql` | `314f333d…b3b2` | Unchanged since v2.1 (requested) |
| 8 generated files | `STAGE_D_HASH_REGISTER.md` v4 | Rebuilt; line 1 and the part 30 lines differ from v3, nothing else |
| `STAGE_D_HASH_REGISTER.md` | — | v4; v3 hashes moved to "Superseded" |
| `STAGE_D_TEST_PLAN.md` | — | v4: D-T3n–s, `-x` description, v4 results |
| `STAGE_D_ACL_COVERAGE.md` | — | v3 of the document: §5a, inventory note |
| `STAGE_D_LOCAL_REHEARSAL.md` | — | Expected cases D-T3a–s and D-T3a-x–s-x |
| `STAGE_D_SECURITY_DESIGN.md` §3b, `supabase/stage-d/README.md` | — | One-sentence scope notes |
| `supabase/stage-d/logs/v4-*.log` | — | New; v2 and v3 logs unchanged |

## 5. Static check results (no database)

| Check | Result |
|---|---|
| Builder file tests | 147 passed, 0 failed |
| Parser (PostgreSQL 17, pglast 8.9) | 24 files OK, 0 failed |
| `bash -n` (harness, stack helper, builder, builder test) | OK |
| shellcheck 0.11.0 `-S warning` (harness, stack helper) | No warnings |
| Line 1 of the 8 generated files | Names `8a5670bd07e2`, no `+uncommitted` |
| Generated files equal a fresh build | 8/8 byte-identical |
| v3 → v4 difference in each generated file | Exactly the 54 changed lines of part 30, plus line 1 |
| Phase 2 migration and rollback | Unchanged since v3 |
| Every D-T3 expected label exists in part 30 | OK |

The harness's `-x` PASS line was added after these logs (commit after `0258233`). That change was
re-checked with `bash -n` and shellcheck (no warnings). It does not affect any generated file.

## 6. Stage C evidence (unchanged)

G1–G4 remain **pending**. No hosted query was re-run or requested. Stage C remains
**PASS WITH OBSERVATIONS**.

## 7. Limitations and open observations

1. **Nothing in v4 has been executed.** The parser checks syntax only. Whether the local image
   accepts every inserted test statement is shown only by the rehearsal. Examples are
   `grant … with inherit true, set false` (PostgreSQL 16+) and `postgres` granting membership in a
   role it created. A defect found there would be fixed in the harness, not by loosening Q11.
2. **Local results are not hosted validation.** On hosted Supabase, Q11c fails closed if
   `service_role` is a member of a role that holds column grants on the admin tables. This is an
   **assumption, not verified**: hosted `service_role` has no such membership.
3. **Not covered by Q11.** Table-level privileges that `service_role` could reach only through
   `SET ROLE` to a role it does not inherit. Q11c covers this for columns; Q11a/Q11b cover direct
   and inherited table privileges.
4. **Open observation (outside this request):** Q2–Q5 (part 30) and P3–P5 (part 10) compare only
   privilege names for PUBLIC, anon and authenticated, and ignore `is_grantable`. A grant option
   given to anon or authenticated would not be rejected there. PUBLIC cannot hold one.
   **Recommendation:** add the same ` WITH GRANT OPTION` suffix in a later version. This needs your
   decision; it is not implemented.
5. Carried over from v3: other roles and `service_role` elsewhere are not checked; no hosted
   all-grantees inventory exists; D-OPT-1's effect on later hosted extensions is unknown; cleanup
   after interruptions is verified only by reading the code.
