# Stage D A3: results report (hosted Development, read-only D1a and D1b)

> **Revision 2.6, 2026-12-12: A3 FORMALLY ACCEPTED. Current status:**
> - **A3: CLOSED.** Formally accepted by the owner as **PASS WITH DOCUMENTED OBSERVATION**, on Revision 2.5; the acceptance is recorded in §9. O-2 is closed.
> - **Retained:**
>   - the checker v2 result (B1, B2, B4, B5, B6 PASS; **B3 FAIL**, with the documented `implicit` observation);
>   - O-1's resolution;
>   - the disclosed limitation that the original D1a execution screenshot is unavailable, so D1a's execution location and result rely on the owner's confirmation.
> - **A4/D2: NOT AUTHORISED.** The acceptance covers A3 only.
> - Revision 2.6 adds only the owner's acceptance record. No finding, result or evidence changed.
>
> **Revision 2.5, 2026-12-12 (accepted text).**
> - **A3 executed** by the owner on 12 December 2026 (D1a, then D1b, on Development).
> - **Result: PASS WITH DOCUMENTED OBSERVATION, PENDING the owner's explicit acceptance.**
> - **A4/D2: NOT AUTHORISED.**
>
> Revision 2.5 records the owner's O-1 clarification (§2a):
> - the excluded screenshot showed the Development project `Claude-learning-hub-dev` (reference `efvgqmkjscwwmosathan`), with the orange "PRODUCTION" badge beside the branch `main`;
> - it is the Development project, not the Production project `mxnwudtbfzytphxkcsvv`;
> - **O-1 is RESOLVED** on the owner's clarification.
>
> **The screenshot does not prove D1a's execution.** The original D1a execution screenshot remains **unavailable**. The B3 FAIL and its documented observation are unchanged. Findings and evidence are otherwise unchanged.
>
> **Revision 2.4, 2026-12-12.** §2a: the offline `clh_env` check of the existing D1b CSV is **completed**. The CSV contains `schema,clh_env,postgres,CREATE` and `schema,clh_env,postgres,USAGE`.
> - This supports D1b having run against the marked Development project.
> - It does **not** independently establish where D1a was executed.
> - The original D1a screenshot remains **unavailable**.
> - No SQL was re-run and no replacement evidence was generated. The B3 FAIL and its observation are unchanged.
>
> **Revision 2.3, 2026-12-12.** Evidence update (§2, §2a):
> - the owner's local SHA-256 outputs for D1a and D1b are **verified**: they match the approved hashes;
> - the original D1a Development execution screenshot is **unavailable**;
> - a screenshot that shows a Production environment is **excluded** and is not treated as Development evidence;
> - **no SQL was re-run, and no replacement evidence was generated.**
>
> The B3 FAIL, the documented observation, checker v2, the reference TSV and the SQL are unchanged.
>
> **Revision 2.2, 2026-12-12.** It corrects the evidence attribution in §2, §3 and §4:
> - the owner supplied the D1b CSV and verified it;
> - the independent reviewer also inspected the CSV directly and ran checker v2 offline against the reference TSV;
> - the report author did not handle the CSV.
>
> The results are unchanged: B1, B2, B4, B5 and B6 PASS; B3 FAIL.
>
> **Revision 2.1, 2026-12-12.** It corrects revision 2 (commit `e835d25`) in two places:
> - §5: `service_role` access is equivalent before D2 only;
> - §6a: the trigger count is reconciled.
>
> **Revision 2, 2026-12-12.** Revision 1 is commit `64ce348`. Revision 2 adds, at the owner's request:
> - the independently verified CSV evidence;
> - the `service_role` gap, stated explicitly;
> - the trigger and RPC invocation paths, with their definitions;
> - the difference between A3 acceptance and A4 readiness.
>
> The B3 FAIL, checker v2 and the reference TSV are unchanged.
>
> **Outcome: PASS WITH DOCUMENTED OBSERVATION. SUBJECT TO USER ACCEPTANCE.** This is not a plain PASS.
> - **Checker v2 result as produced:** B1, B2, B4, B5 and B6 PASS; **B3 FAIL**. The FAIL is preserved, not overridden.
> - **Observation:** B3 fails only because the `note` field of two PUBLIC EXECUTE rows carries the D1b label `implicit`. The effective PUBLIC EXECUTE privilege on both functions is equivalent (sections 3 to 5).
> - **Separate finding, for A4 design:** after D2, `service_role` would hold no EXECUTE on any of the 22 Phase 2 functions on Development, unlike in the local rehearsal (section 6). This is **not** resolved by A3. No grant or D2 change is proposed here.
> - **A3 acceptance is not A4 readiness** (section 7a). A4 also requires N-4, N-5 and N-6 to be closed, and a separate explicit approval.
> - **No SQL was re-run.** No permission was changed and no hosted setting was modified. Checker v2, the reference TSV, the D1a and D1b SQL and the migration SQL are all unchanged.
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

**Roles used in this section**
- **Owner:** ran D1a and D1b, and exported and supplied the CSV.
- **Independent reviewer:** the owner's independent reviewer.
- **Report author:** Claude, which prepared this report. Rows marked "Reviewer" in the first four lines of the table refer to the report author.

| Item | Value or SHA-256 | Status | Verified by |
|---|---|---|---|
| D1a `check-efvgqmkjscwwmosathan.sql` (commit `3a6802b`) | `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852` | Verified | Reviewer: the commit-pinned download, before execution |
| D1b `acl_inventory_all_grantees.sql` (commit `8c68b86`) | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` | Verified | Reviewer: the commit-pinned download, before execution |
| Reference TSV `supabase/stage-d/a3-package/D1b-local-reference-stage-c.acl.tsv` (commit `0afc848`; 520 rows, 32,795 bytes) | `ccca34b0655e8f0f10e021818176f251643e7d8a9cc270bbbd9834db4f9628f3` | Verified, unchanged | Reviewer: working copy, the committed blob and a fresh raw download all match |
| Checker v2 `scripts/tests/check-d1b-acl-export.py` (commit `36f8139`; 88 lines, 6,802 bytes) | `9a65a60f983d97511ead1849c3d574e3931310e1d695f5093a43e3dfda2ae544` | Verified, unchanged | Reviewer |
| **D1b CSV export** (exported directly from Supabase; header `category,object,grantee,privilege,note`; 31,797 bytes) | **`cd4634df57716eb88d1f8fce869b61cf6465fc77f6e1380cf317120ea6dfea14`** | **Verified** | Supplied by the owner, who verified it; **the independent reviewer inspected the actual CSV directly** |
| D1b data rows | **486** | **Independently verified.** This matches the 486 rows shown in Supabase. The earlier figure of "486 physical lines including the header" was a line count, now superseded by this verification | Owner's verification; independent reviewer's direct inspection of the CSV |
| Checker v2 output on this CSV | B1, B2, B4, B5, B6 PASS; B3 FAIL (section 3) | **Independently produced** | **The independent reviewer ran checker v2 offline** against this CSV and the reference TSV. The owner also verified the result. The verbatim output is held by the owner and the independent reviewer; it is not reproduced in this repository |
| Predictions P-1 to P-4 | All confirmed (section 4) | **Independently confirmed** | Checked by the independent reviewer against the CSV and the reference TSV; also checked by the owner |
| Owner's local hash outputs for D1a and D1b (package §4.3) | Match `c5094d72…4852` (D1a) and `943d36cb…f800` (D1b) | **Verified** | Owner's verification (revision 2.3). The output text is held by the owner |
| D1a original Development execution screenshot (`Success. No rows returned`, the `/project/efvgqmkjscwwmosathan` address, the time) | — | **Unavailable / pending** | The original is not available. No replacement has been generated, and D1a has not been re-run |
| A screenshot first described as showing a Production environment | — | **Excluded as D1a execution evidence.** O-1 resolved (revision 2.5): the owner clarifies that it shows the Development project `Claude-learning-hub-dev` (`efvgqmkjscwwmosathan`) with the default-branch "PRODUCTION" badge, not the Production project | Owner (see §2a) |

**Evidence status (revision 2.3).**
- **D1b:** the evidence is complete and verified (CSV, data-row count, checker v2 result, P-1 to P-4).
- **Local file hashes:** verified. The files used were the approved D1a and D1b.
- **D1a execution:** **no original screenshot is available.** D1a's "Success. No rows returned" result, and the project it ran in, rest on the **owner's statement only**. This is recorded as an **evidence limitation** (§2a), not as a pass by evidence.
- **Who handled the CSV:**
  - the owner supplied it and verified it;
  - the independent reviewer inspected it directly, ran checker v2 offline against the reference TSV, and checked P-1 to P-4.
- **The report author did not handle the CSV.** The author's contribution is the analysis in sections 5, 6 and 6a, which rests on the repository files and on the independent reviewer's and owner's results.
- The CSV, checker v2, the reference TSV and the SQL are unchanged.

## 2a. D1a evidence limitation and project identity (revision 2.3)

**Observed**
- The original D1a Development execution screenshot is unavailable.
- The only screenshot available to the owner shows a Production environment. **It is excluded and is not treated as Development evidence.**
- No SQL was re-run, and no replacement screenshot or other evidence was generated.

**Why this matters (package §2, §8)**
- D1a is the step that proves the session was the marked Development database.
- D1b has **no guard of its own**. Its Development identity rests on two things:
  - the browser check (package §5 step 1);
  - running it in the same session immediately after D1a passed.

  Without D1a evidence, both rest on the owner's statement.

**Point O-1: what does the excluded screenshot show?** (Raised in revision 2.3; **resolved in revision 2.5**, see below.) The two possibilities considered were:

| What the excluded screenshot shows | Meaning | Consequence |
|---|---|---|
| Project `Claude-learning-hub-dev`, the address containing `/project/efvgqmkjscwwmosathan`, and the orange **"PRODUCTION"** badge next to the branch `main` | That badge is Supabase's label for a project's default branch. The project is still Development (record 9.10; isolation record, N-4d) | Not a Production session. It still cannot replace the missing D1a evidence unless it is the original D1a screenshot |
| The address `/project/mxnwudtbfzytphxkcsvv` or the Production project name | A SQL Editor session on the **Production** project | **To be reported and reviewed separately as a possible deviation, before A3 acceptance.** Production access was not authorised. If D1a was run there, its guard would refuse (no marker; Production reference); D1b has no guard. No conclusion is drawn here |

**O-1 resolution (revision 2.5): owner's clarification, recorded as given.**
- The excluded screenshot showed the **Development** project `Claude-learning-hub-dev`, project reference `efvgqmkjscwwmosathan`, with the orange **PRODUCTION** badge displayed beside the branch `main`.
- It was the Development project, not the separate Production project (`mxnwudtbfzytphxkcsvv`).
- **Interpretation:** this is the first row of the table above. The badge is Supabase's default-branch label. **No Production session is indicated**, so the possible-deviation path does not apply.
- **O-1: RESOLVED**, on the owner's clarification.
- **Limitation retained:** this screenshot is **not** evidence that D1a was executed, or of its result. The **original D1a execution screenshot remains unavailable**, and D1a's location and result still rest on the owner's statement.

**Offline `clh_env` check (revision 2.4): completed.**
- **Observed:** the existing D1b CSV (SHA-256 `cd4634df57716eb88d1f8fce869b61cf6465fc77f6e1380cf317120ea6dfea14`) was checked independently. It contains exactly these two `clh_env` rows, as reported:
  - `schema,clh_env,postgres,CREATE`
  - `schema,clh_env,postgres,USAGE`

  They match the two `clh_env` rows of the local reference TSV.
- **No SQL was run** for this check; it searched only the existing CSV.
- **Interpretation:**
  - `clh_env` is the Development marker schema. It is created only by `supabase/dev/00_mark_development_project.sql` (Stage B, Development only), and Production has no marker.
  - Its presence **supports D1b having run against the marked Development project**.
  - It is corroborating evidence from the export's content and the project records, not a guard result.
- **Limitation:** this check concerns the D1b export only. It **does not independently establish where D1a was executed**, or that D1a returned "Success. No rows returned". Those still rest on the owner's statement, because the original D1a screenshot remains **unavailable**.

**Recommendation**
- Record the D1a screenshot as **unavailable**, with the limitation above.
- O-1 (what the excluded screenshot shows): **resolved** in revision 2.5 on the owner's clarification. It was Development, not Production. It is not D1a execution evidence.
- The `clh_env` check on the existing CSV is **completed** (revision 2.4). It supports D1b's Development identity; it does not establish D1a's.
- Then decide whether to accept A3 with this limitation disclosed. **Do not re-run D1a to recreate the evidence:** that would be a new execution needing its own approval, and would not be the original evidence.

## 3. Checker v2 result

**Result** (checker v2 run offline by the independent reviewer; also verified by the owner):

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

The summary above is the result reported by the independent reviewer's offline checker v2 run. The verbatim output is held by the owner and the independent reviewer, and it is not altered here. Running the checker offline involves no SQL and no database access.

### Why B3 fails

**Observed** (checker v2, lines 69–72):
- B3 builds the set of rows whose category is a public object and whose grantee is PUBLIC, anon or authenticated.
- It requires that set to be **identical, compared on all five fields, `note` included** (`e3 == r3` over whole rows).
- The two rows match in category, object, grantee and privilege. They differ only in `note`, by the leading word `implicit`.

**Interpretation:** the FAIL is produced by the `note` annotation, not by the privilege columns. The checker is unchanged and its result stands as recorded.

## 4. The four predictions (independently confirmed)

These were stated before the CSV was examined, as conditions that must **all** hold for the explanation in section 5 to be correct. All four were confirmed by the independent reviewer, and also by the owner, against the D1b CSV (SHA-256 `cd4634df…ea14`) and the reference TSV (`ccca34b0…28f3`).

| # | Prediction | Result (independently confirmed) |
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
7. **D2 sees them as equal, for PUBLIC, anon and authenticated only.** D2's Stage C state check (part 10, P5) builds the same `coalesce(proacl, acldefault('f', proowner))` expansion. It compares only the function, the grantee (**restricted to PUBLIC, anon and authenticated**) and the grant option, with no annotation. Its expected list contains `handle_new_user() PUBLIC` and `set_updated_at() PUBLIC`.
   - **P5 and Q5 do not check `service_role`.** They therefore do **not** establish that `service_role`'s EXECUTE privileges are equivalent between the two environments. They do not.
   - **Q11** checks `service_role` only on its defined admin objects: the two admin tables, their sequence, `bootstrap_admin(uuid)` and `revoke_admin(uuid, text)` (D2 verify build `supabase/stage-d/a2-build/stage-d-verify-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`, lines 257–274; `STAGE_D_ACL_COVERAGE.md`).

### Security implications
- **PUBLIC, anon and authenticated: no difference.** Every role can execute both functions in both environments, through PUBLIC.
  - This is the accepted Stage C state, not a new exposure.
  - It is removed by D2, which revokes EXECUTE on both functions from PUBLIC, anon and authenticated (D2 build, line 1317 onwards).
- **`service_role`: equivalent before D2 only.**
  - **Now (the Stage C state, before D2):** `service_role` can execute both functions in both environments. Locally this comes from an explicit entry; on Development it comes through PUBLIC. The effect is equivalent.
  - **After D2: not equivalent.** D2 revokes EXECUTE from PUBLIC. On Development that removes `service_role`'s only route, so it would hold EXECUTE on **0 of 22** functions, against **20 of 22** locally. See section 6, whose finding stands.
  - So the equivalence established in this section is for PUBLIC, anon and authenticated, and for `service_role` before D2 only.
- **No grant option** is held by any API role (B4).
- **No broader privilege** was found: B2, B5 and B6 pass.

## 6. The `service_role` function-permission gap (separate A4 design decision)

**Observed**
- Development has no default-privilege entry for functions created by `postgres` (P-3).
- The local reference has one in `public`: EXECUTE to `postgres` and `service_role`.
- D2 revokes EXECUTE on all 22 functions from `public, anon, authenticated` only (D2 build, lines 1317–1340).
- D2 revokes `service_role` explicitly only on `bootstrap_admin(uuid)` and `revoke_admin(uuid, text)` (lines 1343–1344).
- D2 grants EXECUTE to anon or authenticated only (lines 1347–1362). It grants nothing to `service_role` on functions.
- D2's own checks cover `service_role` only through Q11 (admin objects).

**PostgreSQL interpretation**

| Environment | `service_role` EXECUTE after D2 |
|---|---|
| Local rehearsal | Every Phase 2 function created by `postgres` received an explicit `service_role` entry from the local schema default. D2 removes it only from `bootstrap_admin` and `revoke_admin`. So `service_role` keeps EXECUTE on **20 of the 22** functions |
| Development | The functions start with no stored list, and `service_role`'s access comes only through PUBLIC. D2's `revoke … from public` stores a list holding only the owner. So `service_role` would hold EXECUTE on **none of the 22**, unless a later explicit grant is made |
| Future functions after D2 | D-OPT-1 (part 21, role-wide) removes PUBLIC from new `postgres` functions in both environments. Locally the schema default still adds `service_role`; on Development nothing does |

**This gap is real and untested.**
- No D2 check (P5, Q5 or Q11) compares `service_role`'s EXECUTE on the 20 non-admin functions.
- The local rehearsal therefore ran with broader `service_role` function privileges than Development will have.

**Security implication**
- The difference is restrictive on Development: `service_role` has fewer privileges there.
- It gives the browser roles nothing.
- The functional risk is limited to **direct calls made as `service_role`**. See section 6a for which paths are affected.

**Recommendation**
- Treat this as a **separate A4 design decision**, to be decided before A4 is considered. The options:
  - (a) accept that `service_role` cannot call Phase 2 functions directly, which is consistent with "the server key cannot change the admin" and with the app not using the server key;
  - (b) a separately reviewed proposal for explicit `service_role` grants on named functions.
- **No grant is added and no D2 SQL is changed here.** Either option needs a separately reviewed proposal and explicit approval.

## 6a. Trigger functions and invocation paths

**Observed** (definitions: initial migration `supabase/migrations/202612100001_initial_schema.sql`; D2 build `supabase/stage-d/a2-build/stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`):
- All 22 functions are owned by `postgres`. D2 check Q6 requires it; for the three existing functions it is shown in the D1b export (`owner=postgres`).
- 17 are SECURITY DEFINER and 5 are invoker (Q6; D2 lines 1430–1434).

**Trigger count reconciliation** (from the `create trigger` statements: 4 in the initial migration, 10 in the D2 build)

| Count | Number | Detail |
|---|---|---|
| Unique trigger functions | **9** | Listed in the table below |
| Of which first created by the initial migration | 2 | `set_updated_at()`, `handle_new_user()` (migration lines 101 and 117). D2 also re-defines `handle_new_user()` with `create or replace` (D2 line 543); it is the same function, not a new one |
| Of which first created by D2 | **7** | `validate_admin_allowlist()`, `mirror_admin_allowlist()`, `enforce_single_admin()`, `handle_user_updated()`, `validate_quiz()`, `validate_answer_key()`, `remove_option_from_answer_key()` |
| Total trigger definitions after D2 | **14** | 4 + 10 |
| Triggers added by the initial migration | **4** | `profiles_set_updated_at`, `courses_set_updated_at`, `lessons_set_updated_at` (all `set_updated_at()`); `on_auth_user_created` (`handle_new_user()`) |
| Triggers added by D2 | **10** | `admin_allowlist_validate`, `admin_allowlist_mirror`, `user_roles_enforce_single_admin`, `on_auth_user_updated_check_admin`, `quizzes_set_updated_at`, `quiz_questions_set_updated_at`, `quiz_answer_keys_set_updated_at` (the last three on `set_updated_at()`), `quizzes_validate`, `quiz_answer_keys_validate`, `quiz_options_cleanup_answer_key` |

Notes on the D2 statements:
- D2 also contains `drop trigger if exists` statements: one for each trigger it creates, plus `on_auth_user_updated_sync_role` (line 591). That name is not created by the initial migration, so the statement removes nothing from the Stage C state.
- D2 does not drop or re-create any of the 4 initial-migration triggers.

**Trigger functions (9 unique)**

| Function | Security | Trigger(s) (definition) | Fired by (invocation path) |
|---|---|---|---|
| `set_updated_at()` | invoker | `profiles_set_updated_at`, `courses_set_updated_at`, `lessons_set_updated_at`, BEFORE UPDATE (migration lines 109–114); `quizzes_…`, `quiz_questions_…`, `quiz_answer_keys_set_updated_at` (D2 lines 742–749) | Any UPDATE on those tables: a learner or admin through PostgREST (`authenticated`), or `postgres` |
| `handle_new_user()` | definer | `on_auth_user_created`, AFTER INSERT ON `auth.users` (migration lines 134–136) | Supabase Auth creating a user (sign-up, admin invite) |
| `handle_user_updated()` | definer | `on_auth_user_updated_check_admin`, AFTER UPDATE OF email, email_confirmed_at, deleted_at ON `auth.users` (D2 lines 593–595) | Supabase Auth updating or soft-deleting a user (for example the Auth Admin API, V16) |
| `validate_admin_allowlist()` | definer | `admin_allowlist_validate`, BEFORE INSERT OR UPDATE ON `admin_allowlist` (D2 lines 399–401) | Writes to the allowlist: only `bootstrap_admin` or `revoke_admin`, run as `postgres` |
| `mirror_admin_allowlist()` | definer | `admin_allowlist_mirror`, AFTER INSERT OR DELETE ON `admin_allowlist` (D2 lines 429–431) | As above |
| `enforce_single_admin()` | definer | `user_roles_enforce_single_admin`, BEFORE INSERT OR UPDATE ON `user_roles` (D2 lines 487–489) | Writes to `user_roles` (by the mirror trigger or `postgres`) |
| `validate_quiz()` | invoker | `quizzes_validate`, BEFORE INSERT OR UPDATE ON `quizzes` (D2 lines 768–769) | Admin quiz edits through PostgREST (`authenticated`) |
| `validate_answer_key()` | invoker | `quiz_answer_keys_validate`, BEFORE INSERT OR UPDATE ON `quiz_answer_keys` (D2 lines 798–799) | Admin answer-key edits (`authenticated`) |
| `remove_option_from_answer_key()` | invoker | `quiz_options_cleanup_answer_key`, AFTER DELETE ON `quiz_options` (D2 lines 816–817) | Admin option deletes (`authenticated`) |

**Directly callable functions (13)**

| Group | Functions | Granted EXECUTE (D2 lines 1347–1362) | Invocation path |
|---|---|---|---|
| RPC and policy helpers | `current_user_is_admin()`, `lesson_is_published(uuid)`, `quiz_is_published(uuid)` | anon, authenticated | Inside RLS policies (evaluated as the querying role) and `/rest/v1/rpc/…` |
| Public RPC | `verify_certificate(text)` | anon, authenticated | `/rest/v1/rpc/verify_certificate` |
| Learner and admin RPC | `start_lesson(uuid)`, `complete_lesson(uuid)`, `issue_certificate_if_eligible(uuid)`, `submit_quiz(uuid, jsonb)`, `admin_list_learners()` | authenticated | `/rest/v1/rpc/…` from the website |
| Internal helpers | `admin_email()` (invoker), `is_designated_admin(uuid)` (definer) | none | Called only from inside SECURITY DEFINER functions, which run as the owner `postgres` |
| Owner-only | `bootstrap_admin(uuid)`, `revoke_admin(uuid, text)` | none; `service_role` explicitly revoked | The database owner in the SQL Editor only |

**PostgreSQL interpretation: three kinds of invocation**
1. **Trigger execution.**
   - PostgreSQL checks EXECUTE on a trigger function when the trigger is **created** (`CREATE TRIGGER`), not each time it **fires**.
   - So a trigger fires whoever performs the triggering write, including `service_role`, `authenticated` and the Auth service, without EXECUTE on the function.
   - **Local supporting evidence:** in the Phase 2 suite, test C7 has `authenticated` update its own profile (tests build, line 466). This fires `profiles_set_updated_at`, and `authenticated` holds no EXECUTE on `set_updated_at()` after D2 in either environment. The suite ran after Stage D as step D-T14 (`scripts/tests/test-stage-d.sh` line 305, "ALL PHASE 2 SECURITY TESTS PASSED"), within Run 4's 326 passed checks on both images (`STAGE_D_REHEARSAL_RUN4_REPORT.md`).
   - That is local evidence, not Supabase validation.
2. **Direct RPC** (`/rest/v1/rpc/<function>`, or a direct call in SQL).
   - EXECUTE **is** checked against the calling role.
   - For `anon` and `authenticated`, D2 sets the privileges exactly, and Q5 checks them. They are the same in both environments.
3. **Backend `service_role` invocation** (the server key calling `/rest/v1/rpc/…`, or SQL as `service_role`).
   - EXECUTE is checked against `service_role`.
   - **This is the only path affected by the gap.** On Development after D2, every such call to a Phase 2 function would be refused; locally, 20 of 22 would be allowed.

**Observed, about current use of `service_role`**
- The application source (`src/`) does not reference `service_role`. The website reads only `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` (`src/lib/supabase.js`).
- The only planned server-key steps are:
  - **V10:** `service_role` must be **denied** `bootstrap_admin`; the outcome is the same in both environments.
  - **V16:** the Auth Admin API, which writes `auth.users` through Supabase Auth. Its triggers fire regardless of EXECUTE.
- The Phase 2 suite's `service_role` tests are A21 to A23, all of which expect denial.

**Interpretation:** no current or planned path is known to need `service_role` to call a Phase 2 function directly. This is an inference from the repository and the plan, not a hosted test.

## 7. Recommendation

1. **Keep** the checker v2 result exactly as produced: B3 **FAIL**. Do not alter checker v2, the reference TSV or the SQL to obtain a pass.
2. **Record** the A3 outcome as **PASS WITH DOCUMENTED OBSERVATION: SUBJECT TO USER ACCEPTANCE**, on these grounds:
   - B1, B2, B4, B5 and B6 pass;
   - B3's only differences are the `implicit` annotation on two PUBLIC EXECUTE rows, whose effective privilege for PUBLIC, anon and authenticated is equivalent (sections 4 and 5);
   - the D1b evidence is independently verified.
3. **D1a evidence (current, revision 2.5):**
   - the local hash outputs are verified;
   - the original D1a execution screenshot is unavailable (a disclosed limitation);
   - the `clh_env` check is completed and supports D1b's Development identity;
   - O-1 is resolved: the excluded screenshot showed Development, not Production.

   Nothing further is open for A3 except the owner's explicit acceptance, with the D1a limitation disclosed. No re-run.
4. **Keep the `service_role` gap (section 6) as a separate A4 design decision.** No grant and no D2 change without a separately reviewed proposal and explicit approval.

## 7a. A3 acceptance is not A4 readiness

| | A3 acceptance | A4 readiness |
|---|---|---|
| **What it decides** | Whether D1a and D1b gave acceptable read-only evidence of the Development project's identity and current privilege state | Whether D2 (the Phase 2 migration, a write) may be considered for approval at all |
| **Required** | This report; the D1a evidence limitation (§2a) resolved or accepted, with the local hash outputs verified; the owner's explicit acceptance of the documented B3 observation | **All of the following:**<br>• A3 accepted;<br>• **N-4 closed:** N-4a confirmed 0 users (the conflict with "Total: 10 users (estimated)" resolved); N-4b decided; N-4d log coverage and caller limitation resolved or accepted;<br>• **N-5 closed:** the owner's own computer evidenced or accepted;<br>• **N-6 closed:** who holds the Development keys evidenced;<br>• the `service_role` design decision (section 6) made;<br>• N-1 to N-4 repeated immediately before D2 |
| **Authorises** | Nothing beyond recording A3 | Nothing by itself. A4 still needs a **separate explicit approval** |

**Current position (revision 2.6):** **A3 is CLOSED:** formally accepted by the owner as PASS WITH DOCUMENTED OBSERVATION (§9), with the D1a screenshot limitation disclosed. A4 is **not ready** and **not authorised**; see `STAGE_D_OUTSTANDING_ITEMS_REGISTER.md` O-3 to O-9.

**Position at revision 2.5 (history):** A3 has been **executed** (12 December 2026). Its result, PASS WITH DOCUMENTED OBSERVATION, is **pending the owner's explicit acceptance** (O-2). The local hashes are verified; the original D1a execution screenshot is unavailable (a disclosed limitation); O-1 is resolved. A4 is **not ready**: N-4, N-5 and N-6 are open, and the `service_role` decision is open.

## 8. Change control statement

- **No SQL was re-run** by the reviewer or as part of this analysis.
- **No permission was changed. No hosted database setting or Supabase configuration was modified.**
- **Unchanged:** checker v2, the reference TSV, the D1a and D1b SQL, the migration SQL and every Stage D build file.
- **No Production, Netlify or GitHub setting was touched.**
- The analysis used only:
  - the committed repository files;
  - the owner's verification;
  - the independent reviewer's direct inspection of the CSV, offline checker v2 run and check of P-1 to P-4.

## 9. Owner's acceptance of A3 (revision 2.6)

**Decision recorded:** A3 is **formally accepted** as **PASS WITH DOCUMENTED OBSERVATION**.

**Owner's statement (verbatim, 2026-12-12):**

> "I have reviewed the Stage D A3 Results Report, Revision 2.5, including the documented observations and evidence limitations. I accept the A3 outcome as PASS WITH DOCUMENTED OBSERVATION. I acknowledge that the original D1a execution screenshot is unavailable and that its execution location and result rely on my confirmation. This acceptance is limited strictly to A3 and does not constitute approval for A4/D2 or any further SQL execution or hosted environment changes."

**What the acceptance covers**
- The A3 results in Revision 2.5:
  - checker v2: B1, B2, B4, B5 and B6 PASS; **B3 FAIL retained**, with the documented `implicit` annotation observation (§3 to §5);
  - the D1b evidence: CSV `cd4634df…ea14`, 486 rows, independently checked, with `clh_env` rows present;
  - local SHA-256 outputs verified;
  - O-1 resolved.
- **The evidence limitation stays disclosed:** the original D1a execution screenshot is unavailable. D1a's execution location and result rely on the owner's confirmation.

**What the acceptance does not cover**
- A4/D2, which remains **NOT AUTHORISED**.
- Any further SQL execution.
- Any hosted environment change.
- The A4 prerequisites O-3 to O-9 (`STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`), including the separate `service_role` design decision (§6). These remain open.

**Effect:** O-2 is closed. No SQL was executed and no hosted setting was changed in recording this decision. Checker v2, the reference TSV and all SQL are unchanged.
