# Stage D: proposal for hosted Development execution (v4.4)

> **Version 1, 2026-12-12. Proposal for offline review only. Nothing here has been executed.**
> - **Approving this document authorises nothing.** Each step in section 8 needs its own explicit approval.
> - **Production (`mxnwudtbfzytphxkcsvv`) is never in scope.**
> - **Also out of scope:** Netlify, administrator bootstrap (Stage E), merge and deployment.
> - **Who runs what:** every hosted step is run by **you**, in the Supabase SQL Editor of the Development project. This assistant never connects to Supabase. It builds files locally, checks hashes and reviews the results you return.
> - **Package:** Stage D v4.4, which passed local rehearsal run 4 on both images (326/326, `STAGE_D_REHEARSAL_RUN4_REPORT.md`) and is accepted subject to final evidence reconciliation.
> - **Decisions:** D-OPT-1 = YES, D-OPT-2 = YES.

## 0. Formal disclosure: Stage C evidence limitation (G1–G3)

| Item | Status |
|---|---|
| G1: C3 snapshot export | **Not available.** Not archived; not recreated |
| G2: C3 checker full output | **Not available.** Only the reported summary `C3 OK (permissions: variant dxtm-defaults)` exists (`BACKUP_RESTORE_EVIDENCE.md` 9.11) |
| G3: C1 → C3 schema comparison | **Not available.** Only the reported summary "matched" exists |
| G4: C3 approval record | **Recorded**: the owner's verbatim confirmation, 9.11a |

**Decision (owner, 2026-12-12):** G1–G3 are an **accepted evidence limitation**. They are not recreated, and no C3 query is run again.

**What this means:**
- The Stage C end state (C3) is supported by the owner's report, the independent reviewer's review at the time, and G4. It is **not** supported by archived C3 files.
- Stage C is recorded as **PASS WITH OBSERVATIONS, closed with a disclosed evidence limitation** (`BACKUP_RESTORE_EVIDENCE.md` 9.11b).

**Compensating control.** The first thing the Stage D file does after the guard is part 10, an exact check of the C3 state **inside the D2 transaction**. It checks:
- the 8 tables and 3 functions, with owners and the 3 definition fingerprints;
- the exact privileges of PUBLIC, anon and authenticated, including no grant options;
- the 19 policies and RLS;
- the auth and `updated_at` triggers;
- no data;
- the future-object defaults (`dxtm-defaults`).

If the hosted database is not exactly in that state, D2 stops and commits nothing. This verifies the current state at the moment of change. It does not replace the missing historical files.

**This disclosure must be repeated in the Stage D closure report (step D5) and in any later stage that relies on Stage C.**

## 1. Development project identity verification

Identity is verified **four times, independently**. Any failure stops the process.

| # | Check | How | Pass condition |
|---|---|---|---|
| I-1 | Browser | Open the project from the Supabase dashboard. Read the URL | It contains `/project/efvgqmkjscwwmosathan`. The project name is `Claude-learning-hub-dev`. The label "PRODUCTION" there is Supabase's name for the default branch (9.10), but the reference must **not** be `mxnwudtbfzytphxkcsvv` |
| I-2 | File | Line 1 of each file to be pasted, and the guard's `v_expected_ref` | Line 1 names `DEVELOPMENT project efvgqmkjscwwmosathan` and `(sources: commit 8c68b86f8cf2)`. The guard line reads `v_expected_ref   constant text := 'efvgqmkjscwwmosathan';`. The builder refuses the Production reference (exit code 3) |
| I-3 | Database, before any change | Run the **check file** (guard only, ends with `rollback;`): step D1a | `Success. No rows returned`. A guard failure shows an error starting `GUARD STOP:` |
| I-4 | Database, inside the change | The same guard is the first statement inside the D2 transaction | It verifies all of these: the marker row says `development` / `efvgqmkjscwwmosathan`; the live cluster identifier equals the one recorded at Stage B; the reference is not Production. Otherwise nothing is committed |

**Why I-3/I-4 cannot pass on Production:**
- Production has no marker.
- A copied marker fails the cluster-identifier check.
- The builder refuses to build for the Production reference.

## 2. Pre-execution checks and expected database state

### 2a. Local checks (D0 / D0r): no database

1. Use a clean checkout of **`8c68b86f8cf2`** (the v4.4 sources commit), for example `git worktree add ../clh-stage-d-hosted 8c68b86f8cf2`. Run `git status --porcelain`: it must print nothing.
2. Build the files, with `dev-run/` empty first:
   ```bash
   scripts/build-dev-sql.sh check efvgqmkjscwwmosathan
   ```
   ```bash
   scripts/build-dev-sql.sh stage-d efvgqmkjscwwmosathan --opt1=yes --opt2=yes
   ```
   ```bash
   scripts/build-dev-sql.sh stage-d-rollback efvgqmkjscwwmosathan --opt1=yes --opt2=yes
   ```
   ```bash
   scripts/build-dev-sql.sh tests efvgqmkjscwwmosathan
   ```
3. Check every SHA-256 against section 3. **Any mismatch stops the process.**
4. Check line 1 and the guard line of each file (I-2). Then check:
   - each file has exactly one `begin;`;
   - the Stage D apply and rollback files end with `commit;`;
   - the check and tests files end with `rollback;`.

### 2b. Process preconditions

- Only one person works on the Development project during D1a–D4.
- No sign-ups or app use against it until D4 is reviewed. A single account or row blocks the rollback, by design.
- No other SQL, migration or dashboard change on the Development project between D1a and D4.
- G1–G3 disclosure accepted (section 0).

### 2c. Expected database state before D2

Part 10 asserts this inside D2, and nothing changes unless all of it holds:

| Area | Expected (exact) |
|---|---|
| Server | PostgreSQL 17.x (reported 17.12 at Stage B; identical to image 17.12.0.002) |
| Marker | `clh_env.environment_marker`: one row, `development`, `efvgqmkjscwwmosathan`, cluster identifier as recorded at Stage B |
| Relations in `public` | The 8 Stage C tables only, all owned by `postgres` |
| Functions | `set_updated_at()`, `handle_new_user()`, `current_user_is_admin()`, with md5 `4d6804d5…a714`, `cec40ff5…75a7`, `21c04920…d6fe` |
| Privileges | PUBLIC, anon and authenticated: exactly the 15 table grants; no column grants; the C3 function EXECUTE; no grant options; no CREATE on `public` |
| RLS | On for all 8 tables; exactly 19 policies |
| Triggers | `on_auth_user_created` on `auth.users`; 3 `updated_at` triggers |
| Data | No row in `auth.users` or any `public` table |
| Future-object defaults | `dxtm-defaults` (observed at C1) |

### 2d. Optional read-only look (D1b) before D2: decision DEC-3

`supabase/reports/acl_inventory_all_grantees.sql` (read-only) lists every role's privileges, the API roles' memberships and role attributes.

**Purpose:** show **before** D2 whether `service_role` is a member of any role. The new check Q11e fails closed if it is, so this would explain a D2 stop in advance. It is **not** a C3 query, and it is labelled D1b.

**Not proposed:** the C3 report queries (`environment_snapshot.sql`, `schema_comparison.sql`) are **not** run before D2, in line with your instruction not to rerun C3 queries.

## 3. Exact SQL files and SHA-256 hashes

All files are built at sources commit `8c68b86f8cf2`. The Stage D pair equals `STAGE_D_HASH_REGISTER_V4_4.md`. The check and tests files were built for this proposal in a clean checkout of `8c68b86f8cf2`.

| Step | File (`dev-run/`) | Lines | SHA-256 | Ends with |
|---|---|---|---|---|
| D1a | `check-efvgqmkjscwwmosathan.sql` | 68 | `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852` | `rollback;` |
| **D2** | **`stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`** | 1706 | **`369e3e2c375cbdc9674336a220e023aa3e942a41162b274309b5ad79140baac5`** | `commit;` |
| D3a | `tests-efvgqmkjscwwmosathan.sql` (Phase 2 security suite, 97 checks) | 709 | `2b5bb438953493b179da801604baf908f6105a5f2452108dfa120e37a43867cb` | `rollback;` |
| Rollback (only if needed) | `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | 1002 | `ca4f5cfd8cbeae78503f94ccca574361adc5a33305a9a328c4a13235702af430` | `commit;` |

**Read-only report files** (SQL Editor, exported as CSV; each is a single SELECT):

| Step | File | SHA-256 |
|---|---|---|
| D1b (optional), D4 | `supabase/reports/acl_inventory_all_grantees.sql` | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` |
| D4 | `supabase/reports/schema_comparison.sql` | `f5ecd5c3869816bab370fedc98b7faf21aadfaf6c74bafdf345439d3da382ad6` |

**Unchanged and included inside D2 (not run separately):**
- Phase 2 migration `c23133c0…8dbb`;
- guard `88885ab0…e36b`;
- parts 10 `02c14fc9…04bd`, 30 `aa4fb2c4…9747`, 20, 21 (yes), 22, 41 and 42 (applied).

### Tooling gap (decisions DEC-1 and DEC-2)

The builder has **no guarded action** for two things:
- the Stage D role tests (`supabase/tests/stage_d_role_tests.sql`);
- a re-run of the exact Stage D check (part 30) in a rolled-back transaction.

Running either file unguarded on hosted would break the rule that every hosted file starts with the development guard.

**Proposal T-1** (tooling only, no SQL change). Add two builder actions:
- `stage-d-tests`: `begin;` guard; the role tests; `rollback;`. This is the same pattern as `tests`.
- `stage-d-verify`: `begin;` guard; parts 30, 41 and 42-applied; `rollback;`. It changes nothing.

T-1 also includes builder tests, and proof that the existing outputs, including the 8 Stage D files, are byte-identical apart from line 1.

**Alternative:** skip both on hosted. D3 is then only the Phase 2 suite, and D4 relies on the reports alone.

**Recommendation: T-1, implemented and reviewed before D3.** It would get its own hashes in a register update.

## 4. Expected outcomes and validation checks

The SQL Editor does **not** show NOTICE lines (H7). On hosted, a pass is **"Success. No rows returned" with no error**. Every check raises an exception on failure, and every file is a single transaction, so success means every check in it passed.

| Step | Expected | What success establishes |
|---|---|---|
| D1a check | `Success. No rows returned` | Guard passed: marker, reference and cluster identifier. Nothing changed (ends with `rollback;`) |
| D1b (optional) | Rows. Export as CSV | Read-only. Reviewed offline: `service_role` memberships (expected: none, as on both local images); no unexpected `grantable` entries |
| **D2** | `Success. No rows returned` | All of the following held, in one transaction, so all of it is committed: guard; exact Stage C state (part 10); Phase 2 migration; future-object defaults; D-OPT-1 and D-OPT-2 applied; **exact Stage D state** (part 30, Q0–Q11e); option checks 41 and 42 |
| D3a Phase 2 suite | `Success. No rows returned` | All 97 checks passed. Everything was rolled back (test accounts included) |
| D3b role tests (if T-1) | `Success. No rows returned` | D-T4–D-T7a, D-T12a–d and D-T13 passed. Rolled back |
| D4a verify (if T-1) | `Success. No rows returned` | The exact Stage D state still holds after the tests. Rolled back |
| D4b reports | Rows. Export as CSV: schema report and ACL inventory | Reviewed offline (section 7) |

**A destructive-operation warning is expected at D2.** The SQL Editor may ask for confirmation, because the file contains `drop policy` (17) and `drop trigger` (11). These are Phase 2 replacing Stage C's policies and triggers, plus one `drop constraint`. The 2 `delete from` lines are inside function bodies and delete nothing at D2. Confirming is expected **only** for the D2 file whose hash you checked.

## 5. Transaction and rollback strategy

**D2 is one transaction.** The file has exactly one `begin;` and one `commit;`, which the builder enforces; it contains no `CASCADE`.
- Any failure anywhere rolls back **everything**: guard, pre-flight, migration, defaults, options and post-check.
- Local test D-T1e (a failure injected after Phase 2) and the D-T2/D-T3 refusals showed "nothing committed" on both images.

**After a successful D2, the rollback file is used only if all of these hold:**
1. a defect is found in D3 or D4, or you decide to undo;
2. the database is still **empty**: the rollback refuses if any account or row exists, as tested by D-T16 on 15 tables;
3. **separate explicit approval** is given, after review of the failure;
4. the file is exactly `stage-d-rollback-opt1yes-opt2yes`, hash `ca4f5cfd…f430`. Never the old `rollback` action, and never a file built with other options. Those refuse (D-T15a1/a2).

**What the rollback does (one transaction):**
1. guard;
2. exact Stage D check;
3. data check;
4. option checks;
5. Phase 2 rollback body;
6. Stage C restriction;
7. C3 function grants;
8. D-OPT-2 reset;
9. exact Stage C check;
10. defaults still restricted.

It **keeps** the D-OPT-1 default; removing it needs its own approval. Locally it restored the exact Stage C state (D-T15b), and Stage D re-applied identically afterwards (D-T17c/d).

**If the database is not empty when an undo is wanted,** the rollback refuses. A different, separately reviewed plan would then be needed. There is no data on Development, so a backup is not required for D2. Taking one is your option, using your own tools; this assistant does not handle database passwords.

## 6. Failure scenarios and mandatory stop conditions

**General rule: stop at the first unexpected result.** Do not retry, edit a file, or run another step. Send the exact error text (or a screenshot) for review.

| Scenario | What you see | Meaning | Action |
|---|---|---|---|
| Wrong project in the browser | URL reference not `efvgqmkjscwwmosathan` | Wrong project | **Stop.** Run nothing |
| Hash or line-1 mismatch | `sha256sum` differs | Wrong or edited file | **Stop.** Rebuild from `8c68b86f8cf2`; report |
| `GUARD STOP: …` (D1a or D2) | Error | Not the marked Development database, or its cluster changed (restore or upgrade) | **Stop.** Nothing changed. Report |
| `STOP (Stage C state check): …` (D2) | Error naming P-checks | The database is not exactly at C3: drift since Stage C, or a hosted difference | **Stop.** Nothing committed. Report the full message. Do not "fix" the database by hand |
| `STOP (Stage D state check): … Q11e …` (D2) | Error | `service_role` is a member of a role with privileges on admin objects (hosted platform difference) | **Stop.** Nothing committed. Review D1b; decide separately |
| Any other `STOP (…)` or error in D2 (for example a permission error from the platform) | Error | A hosted difference the local images did not show | **Stop.** Nothing committed. Report |
| Timeout or connection loss during D2 | No clear result | Unknown whether the commit happened. Because the file is one transaction, either everything was committed or nothing | **Stop.** Do not re-run D2. Run D1a (guard only), then report. Re-running D2 on a committed database would be refused anyway by part 10 (D-T2j) |
| D3 or D4 fails | Error, or an unexpected report difference | A defect after D2 | **Stop.** No app use. Review; rollback only with separate approval (section 5) |
| Unexpected destructive-operation warning on a non-D2 file | Warning on D1a, D3 or D4 | Unexpected | **Stop.** Cancel; report |

## 7. Post-execution verification and evidence requirements

**Evidence you return after each step.** No passwords, keys or tokens; the files contain none.

| Step | Evidence |
|---|---|
| D0/D0r | The four `sha256sum` lines and line 1 of each file (copy and paste) |
| D1a, D2, D3a, D3b, D4a | A screenshot or copied text of the SQL Editor result (`Success. No rows returned` or the full error), with the project URL or reference visible, and the UTC time |
| D1b, D4b | The CSV exports, unedited |

**Offline review (assistant, no database):**
1. **Schema.** Compare the D4b schema report with the local Stage D reference from run 4 (`S1-d.rep.tsv`, image 17.12.0.002, opt1=yes opt2=yes, inside `run4-17.12.0.002.tar.gz`) using `scripts/compare-schema-reports.sh`.
   - **Expected:** no `DIFF` line in the `public` schema objects, policies, functions and privileges.
   - `INFO` lines (Supabase-managed categories) are listed and explained.
   - Any `DIFF` is reported to you before anything else happens.
2. **ACL inventory.** Compare the D4b ACL inventory with the local `S1-d.acl.tsv`.
   - **Required:** for PUBLIC, anon, authenticated and `service_role` on the admin objects, identical.
   - Platform roles that exist only on hosted are listed for review, not treated as a failure.
   - `service_role` memberships: none expected.
3. **Report.** A Stage D hosted execution report (step D5) with the results, hashes, every difference and its explanation, and the **G1–G3 disclosure**. The CSV exports are archived unedited under `supabase/evidence/stage-d/`.

**Stage D completion criteria:**
- D2, D3a (and D3b if T-1) and D4a succeeded;
- the D4b comparisons show no unexplained difference;
- the evidence is archived;
- the report is reviewed by you.

Nothing in Stage D creates an administrator (Stage E), changes Netlify, merges or deploys.

## 8. Approval gates (each a separate explicit approval, in order)

| Gate | Step | Kind | Changes the hosted database? |
|---|---|---|---|
| A0 | Review of this proposal, and decisions DEC-1/2 (T-1) and DEC-3 (D1b) | Review | No |
| A1 | (If T-1) implement T-1 offline; review its change log, tests and hashes | Local tooling | No |
| A2 | D0/D0r: you build the files at `8c68b86f8cf2` and check hashes and line 1 | Local | No |
| A3 | D1a: guard-only check file. D1b (optional): ACL inventory export | Hosted, read-only or rolled back | No |
| **A4** | **D2: run `stage-d-opt1yes-opt2yes` once** | **Hosted write** | **Yes** |
| A5 | D3a (and D3b): test files, each ends with `rollback;` | Hosted, rolled back | No |
| A6 | D4a (if T-1) and D4b: verify file and read-only exports | Hosted, read-only or rolled back | No |
| A7 | D5: offline review, evidence archive, Stage D hosted report | Evidence | No |
| — | Rollback: only under section 5's conditions | Hosted write | Yes. Its own approval |

**Out of scope throughout:** Production, Netlify, administrator bootstrap, merge, deployment.

## 9. Limits

- Local results (runs 3–4) are not hosted proof. The hosted platform may differ in:
  - roles and memberships;
  - grants managed by Supabase;
  - extension ownership (supautils);
  - how the SQL Editor handles a 1706-line transaction (H7: settled for the Stage C files, not yet for this one).

  Each of these either stops D2 with nothing committed, or shows up in D4.
- The SQL Editor does not show NOTICE lines. Success is inferred from the absence of an error. This is the same basis as Stage C (9.10).
- G1–G3 remain unavailable (section 0).
