# Stage D A3: results report (hosted Development, read-only D1a and D1b)

> **Outcome: PASS WITH DOCUMENTED OBSERVATION. SUBJECT TO USER ACCEPTANCE.** This is not a plain PASS.
> - **Checker v2 result as produced:** B1, B2, B4, B5 and B6 PASS; **B3 FAIL**. The FAIL is preserved, not overridden.
> - **Observation:** B3 fails only because the `note` field of two PUBLIC EXECUTE rows carries the D1b label `implicit`. The effective PUBLIC EXECUTE privilege on both functions is equivalent (sections 3 and 4).
> - **Not authorised by this report:** A4 (D2). A4 needs the owner's acceptance of this report and then a separate explicit approval.
> - **No SQL was re-run.** No permission was changed and no hosted setting was modified. Checker v2, the reference TSV, the D1a and D1b SQL and the migration SQL are all unchanged.
> - Date: 2026-12-12.
> - Labels used: **Observed**, **PostgreSQL interpretation**, **Security implication** and **Recommendation**.

## 1. Execution scope (owner-reported)

| Item | Status | Source |
|---|---|---|
| Approval | A3 only, given by the owner on 2026-12-12 (`STAGE_D_APPROVAL_CHECKLIST.md`, A3 status note) | Owner |
| Project | Development `efvgqmkjscwwmosathan` | Owner |
| D1a | Executed; reported as passing ("executed successfully") | Owner's report |
| D1b | Executed after D1a; exported as CSV directly from Supabase | Owner's report |
| Anything else run | Nothing else reported | Owner's report |

## 2. Evidence and hashes

| Item | SHA-256 | Verified by |
|---|---|---|
| D1a `check-efvgqmkjscwwmosathan.sql` (commit `3a6802b`) | `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852` | Reviewer: the commit-pinned download, before execution |
| D1b `acl_inventory_all_grantees.sql` (commit `8c68b86`) | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` | Reviewer: the commit-pinned download, before execution |
| Reference TSV `supabase/stage-d/a3-package/D1b-local-reference-stage-c.acl.tsv` (commit `0afc848`; 520 rows, 32,795 bytes) | `ccca34b0655e8f0f10e021818176f251643e7d8a9cc270bbbd9834db4f9628f3` | Reviewer: working copy, the committed blob and a fresh raw download all match |
| Checker v2 `scripts/tests/check-d1b-acl-export.py` (commit `36f8139`; 88 lines, 6,802 bytes) | `9a65a60f983d97511ead1849c3d574e3931310e1d695f5093a43e3dfda2ae544` | Reviewer |
| **D1b CSV export** (owner-reported: 31,797 bytes, 486 physical lines including the header `category,object,grantee,privilege,note`) | **Not yet received by the reviewer: to be recorded** | Owner (file to be supplied) |
| Owner's local hash outputs for D1a and D1b (package §4.3) | **Not yet received by the reviewer** | Owner |
| D1a result screenshot (`Success. No rows returned`, address, time) | **Not yet received by the reviewer** | Owner |
| D1b row count shown in Supabase, reconciled with the checker's B1 count | **Not yet received by the reviewer** | Owner |
| **Checker v2 output, verbatim** | **Not yet received by the reviewer.** Section 3 records the owner's summary until the verbatim text is supplied; it must then be pasted in unchanged | Owner |

**Evidence completeness condition.** The outcome above stays **provisional** until the "not yet received" items are supplied and recorded in this report:
- the CSV with its hash;
- the verbatim checker output;
- the D1a evidence;
- the two hash outputs;
- the row-count reconciliation.

The reviewer has not independently seen the CSV. The findings that depend on it (section 3 and P-1 to P-4) are the owner's verification, recorded as such.

## 3. Checker v2 result

**Owner-reported summary** (the verbatim output is to be inserted below when received):

| Check | Result | Note |
|---|---|---|
| B1 format | **PASS** | The data-row count and the export-format exception count are to be taken from the verbatim output |
| B2 `service_role` member of no role | **PASS** | |
| B3 API-role privileges on public objects equal the reference | **FAIL** | Two differences, each shown as a reference row "missing" and an export row "extra" |
| B4 no grant option for API roles | **PASS** | |
| B5 public objects equal the reference | **PASS** | |
| B6 no CREATE on `public` for API roles | **PASS** | |

**The B3 differences (owner-reported)**

| Function | Reference row (local Stage C) | Export row (hosted Development) |
|---|---|---|
| `public.handle_new_user()` | `function  public.handle_new_user()  PUBLIC  EXECUTE  " owner=postgres definer=true"` | the same, with note `"implicit owner=postgres definer=true"` |
| `public.set_updated_at()` | `function  public.set_updated_at()  PUBLIC  EXECUTE  " owner=postgres definer=false"` | the same, with note `"implicit owner=postgres definer=false"` |

```
[Verbatim checker v2 output: to be inserted unchanged when received]
```

### Why B3 fails

**Observed** (checker v2, lines 69–72):
- B3 builds the set of rows whose category is a public object and whose grantee is PUBLIC, anon or authenticated.
- It requires that set to be **identical, compared on all five fields, `note` included** (`e3 == r3` over whole rows).
- The two rows match in category, object, grantee and privilege. They differ only in `note`, by the leading word `implicit`.

**Interpretation:** the FAIL is produced by the `note` annotation, not by the privilege columns. The checker is unchanged and its result stands as recorded.

## 4. The four predictions (verified by the owner)

These were stated before the CSV was examined, as conditions that must **all** hold for the explanation in section 5 to be correct. The owner reports that all four are confirmed against the uploaded CSV and the reference TSV.

| # | Prediction | Result (owner-verified) |
|---|---|---|
| P-1 | `handle_new_user()` and `set_updated_at()` each have exactly two rows in the export, PUBLIC and `postgres`, both EXECUTE, both noted `implicit owner=postgres definer=…` | Confirmed |
| P-2 | The export has no `service_role` row for those two functions. The reference has one for each, which are INFO-only differences | Confirmed |
| P-3 | The export has no `default_privilege` row for `postgres public f` or `postgres (all schemas) f`. The reference has `postgres public f` → `postgres` EXECUTE and `service_role` EXECUTE | Confirmed |
| P-4 | The `current_user_is_admin()` rows carry no `implicit` label | Confirmed |

## 5. Analysis

### Observed
- **D1b query, lines 45–50:** for a function, D1b expands `coalesce(p.proacl, acldefault('f', p.proowner))`. It prefixes the note with `implicit` exactly when `p.proacl` is NULL. Lines 7–8 state this purpose.
- **No grant or revoke on these two functions:**
  - The initial migration `supabase/migrations/202612100001_initial_schema.sql` grants or revokes nothing on `handle_new_user()` or `set_updated_at()`.
  - The Stage C restriction `supabase/dev/02_restrict_initial_schema_privileges.sql` changes "no function" (its line 19).
- **`current_user_is_admin()` is handled explicitly:** `revoke all … from public; grant execute … to anon, authenticated;` (migration lines 152–153).
- **Local reference:** it has a schema-level default for functions created by `postgres` in `public`: EXECUTE to `postgres` and `service_role`. The hosted export has none (P-3).

### PostgreSQL interpretation
1. **A NULL privilege list is the built-in default.** When a function's `proacl` is NULL, PostgreSQL applies its built-in default: EXECUTE for **PUBLIC** and for the owner. D1b shows exactly those two entries and labels them `implicit` (P-1).
2. **Whether a list is stored is decided at creation.**
   - A new function receives a stored, non-NULL list only if a default-privilege entry applies to its creator and schema.
   - Otherwise its list stays NULL until the first GRANT or REVOKE on it.
3. **Locally,** the `postgres public f` default existed (P-3, reference side). So both functions were created with the stored list "built-in default plus `service_role`": PUBLIC, `postgres` and `service_role`, without the `implicit` label.
4. **On Development,** no such default exists (P-3). Nothing granted or revoked anything on these two functions afterwards. So their lists are NULL, and they show as `implicit`, with no `service_role` row (P-1, P-2).
5. **`current_user_is_admin()`** received an explicit REVOKE and GRANT in the migration, so its list is stored in both environments. No `implicit` label appears there (P-4).
6. **The two PUBLIC EXECUTE entries are equivalent.** Both environments grant EXECUTE to PUBLIC, without grant option (B4 PASS). One is stored explicitly and the other comes from the built-in default; the access they give is the same.
7. **D2 sees them as equal.** D2's own Stage C state check (part 10, P5) builds the same `coalesce(proacl, acldefault('f', proowner))` expansion. It compares only the function, the grantee and the grant option, with no annotation. Its expected list contains `handle_new_user() PUBLIC` and `set_updated_at() PUBLIC`. On this point the hosted state matches what D2 requires.

### Security implications
- **PUBLIC, anon and authenticated: no difference.** Every role can execute both functions in both environments, through PUBLIC.
  - This is the accepted Stage C state, not a new exposure.
  - It is removed by D2, which revokes EXECUTE on both functions from PUBLIC, anon and authenticated (D2 build, line 1317 onwards).
- **`service_role`: no practical difference.** It has EXECUTE locally explicitly, and on Development through PUBLIC.
- **No grant option** is held by any API role (B4).
- **No broader privilege** was found: B2, B5 and B6 pass.

## 6. Wider implications of the default-privilege difference

**Observed:** Development has no default-privilege entry for functions created by `postgres` (P-3). The local reference has one in `public`, granting EXECUTE to `postgres` and `service_role`.

**Interpretation: future functions created by `postgres`**

| Period | Local rehearsal environment | Development | Difference |
|---|---|---|---|
| **Before D2** (now) | A new function in `public` gets a stored list: PUBLIC, owner, `service_role` | A new function gets a NULL list (built-in default): PUBLIC and owner | None in effect: PUBLIC (so anon and authenticated) can execute in both. Only `service_role`'s entry is explicit in one and inherited through PUBLIC in the other |
| **D2's own functions** | D2 explicitly revokes EXECUTE from PUBLIC, anon and authenticated on all 22 functions, then grants exactly what the app needs | Same statements | **PUBLIC, anon and authenticated: same**, and enforced by D2's exact check Q5 (it uses the same `acldefault` expansion, so a function left with a NULL list would show PUBLIC and fail Q5) |
| | `service_role` keeps its explicit EXECUTE on the Phase 2 functions (from the local default), except `bootstrap_admin` and `revoke_admin`, which D2 revokes | `service_role` has **no** EXECUTE on the Phase 2 functions once PUBLIC is revoked, because it never had an entry of its own | **Yes:** `service_role` would hold fewer function privileges on Development than in the local rehearsal. D2 checks `service_role` only on the admin objects (Q11; `STAGE_D_ACL_COVERAGE.md`), so this difference is untested |
| **After D2: new functions** | D-OPT-1 (role-wide, part 21) removes PUBLIC EXECUTE from future `postgres` functions in both. Part 20 removes schema-level entries for anon and authenticated. The local `service_role` schema entry remains | Same D-OPT-1 and part 20 effects. There is no `service_role` entry | PUBLIC, anon and authenticated: same (nothing unless granted). `service_role`: gets EXECUTE on new functions locally, but not on Development |

**Security implication**
- The difference is in the **restrictive** direction for `service_role` on Development: fewer privileges, not more.
- It creates no exposure for the browser roles.
- **Possible functional consequence, after D2 only:** anything that calls a Phase 2 function as `service_role` (for example with the server key, over `/rest/v1/rpc/…`) would get "permission denied" on Development, where the local rehearsal would allow it.
  - **Trigger firing is not affected:** PostgreSQL checks EXECUTE on a trigger function when the trigger is created, not when it fires.
  - **Known server-key test:** PHASE2_REVIEW V10 expects `service_role` to be denied on `bootstrap_admin`, which holds in both environments.
  - **Not identified:** any other planned `service_role` RPC call (V16 uses the Auth Admin API, not an RPC). This has not been tested on Development.

**Recommendation for this section**
- Record it as an **A4 review point**, not an A3 defect.
- Before A4 is approved, confirm that no planned Stage E step needs `service_role` to execute a Phase 2 function. If one does, the grant must be explicit and separately approved.
- No change is proposed now.

## 7. Recommendation

1. **Keep** the checker v2 result exactly as produced: B3 **FAIL**. Do not alter the checker, the reference or the SQL to obtain a pass.
2. **Record** the A3 outcome as **PASS WITH DOCUMENTED OBSERVATION: SUBJECT TO USER ACCEPTANCE**, on these grounds:
   - B1, B2, B4, B5 and B6 pass;
   - B3's only differences are the `implicit` annotation on two PUBLIC EXECUTE rows, whose effective privilege is equivalent (sections 4 and 5);
   - D2's own Stage C state check treats them as equal.
3. **Complete the evidence** (section 2: CSV and hash, verbatim checker output, D1a evidence, hash outputs, row-count reconciliation). Then the outcome can stop being provisional.
4. **Carry forward to the A4 review:**
   - the `service_role` function-privilege difference after D2 (section 6);
   - the isolation items still open (N-4a, N-4b, N-4d, N-5 computer scope, N-6).
5. **A4 (D2)** requires the owner's acceptance of this report and then a separate explicit approval.

## 8. Change control statement

- **No SQL was re-run** by the reviewer or as part of this analysis.
- **No permission was changed. No hosted database setting or Supabase configuration was modified.**
- **Unchanged:** checker v2, the reference TSV, the D1a and D1b SQL, the migration SQL and every Stage D build file.
- **No Production, Netlify or GitHub setting was touched.**
- The analysis used only:
  - the committed repository files;
  - the owner's report of the checker output and the four predictions.
