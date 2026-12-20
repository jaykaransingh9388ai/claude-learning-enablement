# Test evidence: backup, restore, guard and schema-comparison tools

> **Revision 6**, matching `DEV_ENVIRONMENT_PLAN.md` revision 5 (Stage C snapshot: sections 9.7 and 9.8;
> default privileges observed at C1 and the C2 restriction step: section 9.9). The latest Stage B results are in
> section 3a, "Revision 3". The approved Stage B build commit is
> `a975ddfdf5317cfab3f7e55170a9a647bee97280`. The reviewed generated files have SHA-256
> `ec1dcec7fd04c5cb61ecb9e79a7158aa95a8828ece3e0810cb7ca45451c24ae9` (mark) and
> `2f629429a41a6650c4bc0c0e999235a73679d3b07b22ec3d8e3b2e3728a968ba` (check).

> **Scope.** These are local tests in a throwaway sandbox.
> - They ran against containers of the official images `supabase/postgres:17.12.0.006` and
>   `supabase/gotrue:v2.199.0`, bound to 127.0.0.1, with seeded test users and data.
> - **No Supabase project, development or production, was contacted.**
> - These results are **not** Supabase validation. The hosted platform is validated only by
>   `DEV_ENVIRONMENT_PLAN.md`, stages B–H. **Section 6 lists what is still pending on hosted Supabase**
>   (including `pg_control_system()` availability and actual Storage behaviour). Section 7 lists the
>   known limitations of these local tests (including: no valid-administrator restore test).
>
> **What the stacks didn't include:** PostgREST, Storage API, Realtime and the gateway. Their images
> couldn't be downloaded in this sandbox. Storage tables were emulated with the minimal
> `storage.buckets` and `storage.objects` tables.

## 1. Backup and local restore (`supabase-backup.sh`, `supabase-restore-verify.sh`)

> **HISTORICAL RESULTS: earlier test data, which included an administrator.**
> - The results in this section (and in section 2a) were produced with the **earlier** test data,
>   which used the real designated administrator address and included one valid administrator.
> - That data was replaced in commit `101cf46` (section 2e). The current test data uses only
>   `@clh-restore.test` learner accounts and has **no administrator**.
> - The "admin account PASS" sign-in (row 1.6) and the "1 admin" result (section 2a, P0) are
>   therefore **historical**. They have **not** been reproduced with the current test data.
> - **Restoring a valid administrator is not covered by the latest test runs** (sections 2e and 2f).
>   See section 7.

The source database had the initial schema plus Phase 2, 3 users with identities, profiles, progress,
1 Storage object row, and the triggers on `auth.users`. The target was a fresh empty stack.

| # | Test | CLI method (CLI 3.6.0) | pg_dump method (pg_dump 17) |
|---|---|---|---|
| 1.1 | Reference read from the URL, shown, compared with `--ref` | Pass | Pass |
| 1.2 | File integrity: SHA-256 of every file plus completeness markers | 10 files OK; 3 data files complete | Archive lists; every non-empty table has data |
| 1.3 | Restore in one transaction into an empty local database | Pass | Pass, after a fix (see note below) |
| 1.4 | Rows: count and checksum per table, compared with the source manifest | 42 tables identical | 42 tables identical |
| 1.5 | `auth.users` / `auth.identities` checksums; account rules A1–A7 (section 2a) | 3/3 and 3/3 identical; rules all pass | Same |
| 1.6 | Sign-in with the original password through the Auth server after restore | learner account PASS | admin account PASS (**historical**: earlier test data only; no admin in the current test data) |
| 1.7 | New sign-up after restore creates a profile and learner role (trigger restored) | PASS | PASS |
| 1.8 | Schema report: restored vs source | 0 DIFF | 0 DIFF |
| 1.9 | Phase 2 verification query after restore | OVERALL PASS | OVERALL PASS |
| 1.10 | Storage | 1 object row restored; **files NOT VERIFIED** | Same |
| | **Result** | `DATABASE VERIFIED - STORAGE FILES NOT VERIFIED` (exit 0) | Same |

Note on the first pg_dump attempt (row 1.3):
- It failed: `permission denied to change default privileges` for `supabase_admin`.
- The transaction rolled back and the target stayed empty.
- Fixed by commenting out those lines, as the CLI does.

pg_dump 16 against a Postgres 17 server was refused before any folder was created.

## 2. Negative tests (each must FAIL)

| # | Case | Outcome |
|---|---|---|
| N1 | Non-local restore target | Refused, exit 3 |
| N2 | Target not empty | Refused |
| N3 | `auth_data.sql` truncated | Checksum MISMATCH + INCOMPLETE → FAIL |
| N4 | Truncated **and** SHA256SUMS regenerated to match | INCOMPLETE detected → FAIL |
| N5 | CLI files only, without the customizations and privilege replay | All 42 tables' data identical, **but** 8 Phase 2 checks failed (1, 2, 3, 5, 6, 8, 9, 14) and a new sign-up got no profile → FAIL. This shows data-only checks would mislead |
| N6 | A lesson inserted during the backup | `STATUS: UNSTABLE` (public.lessons), exit 6 |
| N7 | A sign-in during the backup | `STATUS: UNSTABLE` (auth.users `last_sign_in_at`), exit 6 |

## 2a. Restore-verifier corrections (section 3 status; account rules)

**Final run.** Both verifiers ran against the same 9 cases, using `scripts/tests/test-restore-verify.sh`
at commit `e575cf9`:
- local containers only, CLI method;
- each case had its own real backup and its own fresh local target.

The two verifiers were:
- **Corrected:** the current `scripts/supabase-restore-verify.sh`, which includes `e28397c` and
  `6c668e6`.
- **Previous:** `6fe3040`, run from a separate git worktree.

**What was fixed:**
- Section 3 used to set `R[3]=PASS` unconditionally after reading the restored tables, which erased an
  earlier read failure. Now it is set to PASS once and only ever lowered to FAIL. It also fails when
  only part of the tables could be read, or when no table could be compared at all.
- When the restored tables couldn't be read, the previous verifier's summary lines stopped it
  (`set -u`, line 140) before it printed a RESULT. The corrected verifier keeps reporting.
- The account rules below are now enforced. They fail even when the source database already broke them.

**Account rules:**
- **A1:** every identity belongs to a user.
- **A2:** every user has a profile.
- **A3:** every user has a role row.
- **A4:** every profile belongs to a user.
- **A5:** every role row belongs to a user.
- **A6:** at most one admin role.
- **A7 (with Phase 2 only):**
  - every admin role row has an `admin_allowlist` entry;
  - every allowlist entry has the admin role;
  - every allowlisted user exists.

### Corrected verifier: 9 / 9 as expected

> **HISTORICAL RESULTS: earlier test data, which included an administrator.**
> - This table comes from the earlier test data, which had one valid administrator (the real
>   designated address).
> - The "1 admin" result in P0 and the A7 / A7b setups described here (built around that allowlisted
>   admin) are **historical**.
> - In the current test data (section 2e) there is no administrator:
>   - P0 reports 0 admin roles;
>   - A7 allowlists a `.test` learner;
>   - A7b gives a `.test` learner the admin role with no allowlist entry;
>   - both A7 and A7b report "A7: 1".
> - Valid-administrator restore is **not** covered by the latest runs (section 7).

| Case | What was broken | Expected | Actual RESULT | Exit | Section 3 | Reason reported |
|---|---|---|---|---|---|---|
| P0 | Nothing | DATABASE VERIFIED | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS | All rules 0; 1 admin (**historical**: earlier test data) |
| R1 | Restored tables can't be read **and** every table marked as changed during the backup | FAIL | FAIL | 1 | FAIL | Read error; no table asserted |
| R2 | Restored tables can't be read | FAIL | FAIL | 1 | FAIL | Read error; 42 tables missing |
| R3 | Every table marked as changed (nothing comparable) | FAIL | FAIL | 1 | FAIL | No table asserted |
| A2 | One user without a profile | FAIL | FAIL | 1 | FAIL | A2: 1 |
| A3 | One user without a role row | FAIL | FAIL | 1 | FAIL | A3: 1 |
| A4 | Profile and role row of a non-existent user | FAIL | FAIL | 1 | FAIL | A4: 1, A5: 1 |
| A7 | Allowlisted admin whose role row is `learner` | FAIL | FAIL | 1 | FAIL | A7: 1 |
| A7b | A learner holds the admin role; the allowlisted admin doesn't | FAIL | FAIL | 1 | FAIL | A7: 2 |

### Previous verifier (`6fe3040`): the original defects

| Case | Expected | Actual RESULT | Exit | Section 3 | What it shows |
|---|---|---|---|---|---|
| P0 | DATABASE VERIFIED | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS | Same result as the corrected verifier. The harness marks it "test failed" only because the old output has no account-rules line |
| R1 | FAIL | none (crashed) | 1 | none | Stopped at `TGT[$t]: unbound variable`. Once that crash is removed (commit `6c668e6` alone), the unconditional `R[3]=PASS` would have let this case pass |
| R2 | FAIL | none (crashed) | 1 | none | Same crash; no report |
| R3 | FAIL | **DATABASE VERIFIED** | 0 | PASS | Wrongly verified: nothing was compared |
| A2 | FAIL | **DATABASE VERIFIED** | 0 | PASS | Wrongly verified; printed "users without a profile: 1" without failing |
| A3 | FAIL | **DATABASE VERIFIED** | 0 | PASS | Wrongly verified; the role rule wasn't checked |
| A4 | FAIL | **DATABASE VERIFIED** | 0 | PASS | Wrongly verified; orphans weren't checked |
| A7 | FAIL | FAIL | 1 | **PASS** | Caught only by the Phase 2 query in section 5 (check 16); section 3 missed it |
| A7b | FAIL | FAIL | 1 | **PASS** | As A7 |

**Test isolation and cleanup, checked in this run:**
- Every backup and edited copy was written inside one `mktemp -d` folder created by the run, using
  the backup script's new `--out-dir`. Only that folder was deleted.
- Before the run, two sentinel folders were created, `backups/t-sentinel` and
  `backups/production-sentinel` (`t-sentinel` deliberately matches the old `t-*` pattern). Both were
  still present and unchanged afterwards. They were removed by hand after the check.
- No `clh-restore-test.*` run folder and no containers were left. Containers are named
  `clh-rvtest-src-*` and `clh-rvtest-tgt-*`.
- An earlier attempt stopped at setup because the local Docker daemon wasn't running. Its run folder
  was still removed.
- Every change to the source database and every backup is checked, and the test stops if one fails.
  A first A7b attempt, before this check existed, had silently tested an unchanged backup.
- R1–R3 edit the manifests and then regenerate `SHA256SUMS`. Checksums detect accidental damage, not
  deliberate edits, so section 3 has to catch these itself.

### Simultaneous runs (commit `ce6b42e`: per-run container names and ports)

Each run now names its containers `clh-rvtest-src-<run id>-*` and `clh-rvtest-tgt-<run id>-*`, where
the run id is the process id plus 8 random characters, and picks its own free ports on 127.0.0.1.

**Setup:**
- Two full runs (all 9 cases) were started at the same moment, using the corrected verifier and the
  CLI method.
- A **decoy** container was created first, named with the old fixed name, `clh-rvtest-src-db`.
- Running container names were sampled every 3 seconds throughout.

| | Run A | Run B |
|---|---|---|
| Run id | `31439-ouw6eai3` | `31441-4uwxuj7f` |
| Ports (source db/auth, target db/auth) | 45893/40713, 46795/52599 | 46315/49209, 38075/59051 |
| P0 (clean backup) | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED, exit 0, section 3 PASS | Same |
| R1, R2, R3, A2, A3, A4, A7, A7b | Each FAIL, exit 1, section 3 FAIL, as expected | Same |
| Total | 9 passed, 0 failed (exit 0) | 9 passed, 0 failed (exit 0) |

**What was checked:**
- **Names:** the only names seen during the runs were each run's own four containers and the decoy.
- **Decoy:** still running afterwards (started 17:59:33Z, 0 restarts). It was then removed by hand.
- **Cleanup:** no test containers and no `clh-restore-test.*` run folders were left. `backups/` was
  empty before and after.
- **Unexpected output:** neither output contains any warning or error apart from the deliberate FAIL
  lines of the negative cases.

## 2b. Restore-target freshness check (commits `075a92a`, `0e5593e`)

**The gap.**
- **What it checked:** before restoring, the verifier looked only at relations in `public` and rows in
  `auth.users`.
- **What it missed:** a local target holding rows in other Auth or Storage tables, functions or types
  in `public`, extra schemas, extra triggers or policies on Auth or Storage tables, or custom roles was
  treated as empty. The backup was then restored on top of those leftovers.
- **Effect:** later checks sometimes failed, but after the restore had already run. Four kinds of
  leftover were **reported as verified** (table below).

**The fix.** `scripts/sql/restore_target_preflight.sql` is a read-only SELECT run before anything is
restored. Every line it outputs is a leftover. If there are any, the verifier lists them, restores
nothing and exits with code 4.

| # | Leftover in the target | How the preflight detects it |
|---|---|---|
| F1 | A row in `auth.audit_log_entries` | `rows`: counts every table in auth, storage, public and any other non-platform schema, except `auth.schema_migrations` and `storage.migrations` |
| F2 | A row in `auth.identities` with no user | `rows` (as F1) |
| F3 | A row in `storage.buckets` | `rows` (as F1) |
| F4 | A function in `public`, no tables | `public`: any relation, function or type in public that no extension owns |
| F5 | An enum type in `public`, no tables | `public` (as F4) |
| F6 | An empty extra schema (`clh_env`) | `schema`: any schema not in the platform list and not public, auth or storage |
| F7 | An extra trigger on `auth.users` (function in `auth`) | `trigger`: any non-internal trigger on an auth table |
| F8 | A policy on `storage.objects` | `policy`: any policy on an auth or storage table |
| F9 | A custom role | `role`: any role that isn't one of Supabase's own (same list as the backup script) |
| F10 | A trigger on `storage.objects` whose function isn't owned by `supabase_storage_admin` | `trigger`: on storage tables, only the Storage service's own are exempt |

**The exemption, and F0.**
- The Storage service creates triggers on its own tables. Their functions are in schema `storage`,
  owned by `supabase_storage_admin`, on tables it owns, and the preflight exempts exactly that shape.
- **F0** puts such a trigger into a fresh target. The restore is accepted and verified.
- **Not tested here:** the real Storage service image couldn't be downloaded in this sandbox. If a
  real `supabase start` stack holds anything else, the check refuses it and lists it, so it fails
  closed and we'd review it.

**A genuinely fresh local stack is still accepted.**
- On a newly started stack the preflight prints nothing.
- P0 and F0 restore into fresh targets and both report `DATABASE VERIFIED - STORAGE FILES NOT VERIFIED`.

### Final run: corrected verifier, all 20 cases (commit `0e5593e`), 20 / 20 as expected

| Case | Expected | Actual | Exit | Section 3 |
|---|---|---|---|---|
| P0 | DATABASE VERIFIED | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS |
| R1, R2, R3, A2, A3, A4, A7, A7b | FAIL | FAIL (each) | 1 | FAIL |
| F0 | DATABASE VERIFIED | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS |
| F1 … F10 | REFUSED, exit 4 | Refused, nothing restored (`public.profiles` absent afterwards), each listing exactly its leftover | 4 | not reached |

### Previous verifier (commit `29ce07e`) on P0, F0–F10

| Case | Actual | Exit | Section 3 | Note |
|---|---|---|---|---|
| P0 | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS | Same as corrected |
| F0 | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS | Same result. The harness marks it "test failed" only because the old output has no "target is fresh" line |
| F1, F2, F3 | FAIL, after restoring into the non-fresh target | 1 | FAIL | Caught late, by checksum mismatches |
| F4, F5, F8 | FAIL, after restoring | 1 | PASS | Caught late, by the schema comparison in section 5 |
| F6 (extra schema) | **DATABASE VERIFIED** | 0 | PASS | Not caught |
| F7 (extra trigger on `auth.users`) | **DATABASE VERIFIED** | 0 | PASS | Not caught: the schema comparison lists only auth triggers whose function is outside auth and storage |
| F9 (custom role) | **DATABASE VERIFIED** | 0 | PASS | Not caught |
| F10 (non-service trigger on `storage.objects`) | **DATABASE VERIFIED** | 0 | PASS | Not caught (same reason as F7) |

**Cleanup after both runs:**
- no test containers left;
- no `clh-restore-test.*` run folder;
- `backups/` empty before and after;
- no warnings or errors in the corrected run apart from the deliberate FAIL and refusal lines.

**Open point (not changed, for your decision).** F7 and F10 show a limitation of
`supabase/reports/schema_comparison.sql`: it lists triggers on auth and storage tables only when
their function lives outside those schemas.
- **For restores:** the preflight now closes this.
- **For comparing two live databases** (stage P2, production against dev): such a trigger would
  still not be listed.
- **Recommended fix:** list every non-internal trigger on auth tables, and every trigger on storage
  tables other than the Storage service's own.

## 2c. Schema comparison: trigger coverage (commit `b7d6f14`)

**Change.** The trigger section of `supabase/reports/schema_comparison.sql` now lists:

| Table schema | Listed |
|---|---|
| `public` | Every non-internal trigger (unchanged) |
| `auth` | Every non-internal trigger, **whatever schema its function is in**. The Auth service creates no triggers on its tables. |
| `storage` | Every non-internal trigger **except** the Storage service's own (definition below) |

- **The Storage service's own trigger** must meet all three conditions:
  - the table is owned by `supabase_storage_admin`;
  - the trigger function is in schema `storage`;
  - that function is owned by `supabase_storage_admin`.
- **Never excluded merely because of the schema.** Being in `auth` or `storage` is never, on its own,
  a reason to leave a trigger out.
- **Internal triggers** (`tgisinternal`, created by PostgreSQL for foreign keys) are never listed.
  Their constraints are listed under "constraint".
- **Same rule in the preflight.** `scripts/sql/restore_target_preflight.sql` uses the identical
  exemption.

**Before**, auth and storage triggers were listed only if their function lived outside `auth` and
`storage`.

**Test script.** `scripts/tests/test-schema-comparison.sh` works on one local container with the
initial schema and Phase 2. Each case:
1. makes one change inside a transaction;
2. reports inside that same transaction;
3. rolls back;
4. compares with the baseline, checking the exact DIFF count and that the expected object is named.

### Results: current SQL (23 / 23) and the previous SQL (commit `0e5593e`, 19 / 23)

| Case | What was changed | Expected | Current | Previous SQL |
|---|---|---|---|---|
| RB | Phase 2 applied, then rolled back, vs before Phase 2 | 0 DIFF | 0 (161 / 161 objects) | 0 |
| S0 | Same database, two reports (as supabase_admin and as postgres) | 0 DIFF | 0 (309 / 309) | 0 |
| T1 | Custom trigger on `auth.users`, function in `auth` | 1 | 1 | **0 (missed)** |
| T2 | Custom trigger on `auth.identities`, function in `auth` | 1 | 1 | **0 (missed)** |
| T3 | Custom trigger on `storage.objects`, function in `public` | 3 (trigger, function, function privileges) | 3 | 3 |
| T4 | Storage-service-shaped trigger on `storage.objects` | 0 (exempt) | 0 | 0 |
| T5 | Trigger on `storage.objects`, function in `storage` owned by supabase_admin | 1 | 1 | **0 (missed)** |
| T6 | Service-owned storage function, on a storage table not owned by supabase_storage_admin | 1 | 1 | **0 (missed)** |
| T7 | Foreign key added to `public.lessons` (PostgreSQL adds internal triggers) | 1 (constraint only) | 1 | 1 |
| T7b | Internal triggers in the database / listed in the report | >0 / 0 | 168 / 0 | 168 / 0 |
| T8 | `on_auth_user_created` disabled | 1 (changed) | 1 | 1 |
| T9 | `on_auth_user_created` dropped | 1 (only in A) | 1 | 1 |
| T10 | `courses_set_updated_at` redefined | 1 (changed) | 1 | 1 |
| G1 | Index | 1 | 1 | 1 |
| G2 | Column default | 1 | 1 | 1 |
| G3 | Check constraint | 1 | 1 | 1 |
| G4 | View | 4 (view, relation, column, privileges) | 4 | 4 |
| G5 | Sequence | 3 (sequence, relation, privileges) | 3 | 3 |
| G6 | Sequence increment | 1 | 1 | 1 |
| G7 | Table grant | 1 | 1 | 1 |
| G8 | Public trigger | 1 | 1 | 1 |
| G9 | RLS disabled | 1 | 1 | 1 |
| G10 | CREATE on schema `public` | 1 | 1 | 1 |

**Six expectations corrected during development.** A first run showed six cases failing. In each,
**the report was correct and the test's expectation was wrong.**

| Case | Original expectation | What was wrong | Corrected |
|---|---|---|---|
| T3 | 2 DIFF | A new `public` function also gets its own `function_privilege` line | 3 DIFF; the function's name is matched without the schema, as the report writes it |
| T7 | 1 DIFF, by adding a new column plus a foreign key | The new column was itself a second (correct) difference | Foreign key on an existing column (`lessons.module_id` → `modules.id`): the only difference is the new FK constraint |
| G2 | Name `column public.courses.description` | The report names columns `courses.description`, without the schema | Name corrected; the count (1) was already right |
| G3 | Name `constraint public.courses.g3_chk` | Same naming issue for constraints | Name corrected; count (1) unchanged |
| G4 | 1 DIFF | A new view also gets relation, column and privilege lines | 4 DIFF, each one named |
| G5 | 1 DIFF | A new sequence also gets relation and privilege lines | 3 DIFF |

- **Nothing was weakened.** No check was removed or loosened. Every case still requires the **exact**
  DIFF count, and names the specific object that must appear.
- **Counts that went up describe more detection:** each extra line is a real, additional difference
  the report finds.
- **T7 is still a genuine foreign-key test.** It adds a real FK constraint (shown as
  `FOREIGN KEY (module_id) REFERENCES public.modules(id)`), and that constraint must be the only
  difference.
  - It shows that the internal triggers PostgreSQL creates for a foreign key are not reported.
  - T7b checks the same on the baseline: 168 internal triggers in the database, 0 listed.
  - The test doesn't separately count the internal triggers created inside T7's own transaction. By
    PostgreSQL's design, every foreign key creates them.

**Regression:** `scripts/tests/test-restore-verify.sh` (which uses this report) was run in parallel.
All 20 cases passed:
- P0 and F0 verified;
- R1–R3, A2–A4, A7 and A7b failed, as required;
- F1–F10 were refused with exit 4, and nothing was restored.

**Cleanup:**
- no containers left;
- no `clh-schema-test.*` or `clh-restore-test.*` folders;
- `backups/` empty before and after.

**Limitations:**
- **Real Storage service not tested.** Its image couldn't be downloaded here, so whether its real
  triggers match the exemption is unconfirmed. If they don't, they're listed on **both** sides of a
  development-vs-production comparison, so they cancel out. In a local restore check they would show
  as a difference, and the verifier would fail closed.
- **Auth service triggers.** "The Auth service creates no triggers" is checked against Auth v2.199.0
  locally. If a hosted Auth version adds one, it appears in both hosted projects' reports alike.
- **Backups don't carry auth-schema trigger functions.** A source trigger on an auth table whose
  function is in `auth` is now reported. The CLI backup doesn't contain functions in the `auth`
  schema, so a restore check of such a backup fails, by design: the backup can't recreate that
  trigger.

## 2d. Schema comparison: functions called by auth/storage triggers (commit `208f5b2`)

**The gap.**
- A `trigger` line only names the function it calls.
- Functions in `public` already had full lines (`function`, `function_privilege`).
- A custom trigger on an auth or storage table whose function lives **outside** `public` (e.g. in
  `auth` or `storage`) could have that function's body, security or owner changed with **no
  difference reported**.

**The change.** A new category, `trigger_function`, gives one line per function that a **listed**
trigger calls and that lives outside `public`. Each line holds:
- the MD5 of the full definition (`pg_get_functiondef`), so body, language, arguments and return type
  are covered;
- `security_definer`, volatility and `config` (e.g. `search_path`);
- the owner;
- the EXECUTE privileges (sorted).

**Scope:**
- Functions are taken only from the triggers the report already lists, through a shared `listed_trg`
  CTE, so the rules can't drift apart.
- Not listed:
  - functions in `public` (covered already);
  - Supabase's own Auth functions such as `auth.uid()` (no listed trigger calls them);
  - the Storage service's own trigger functions (their triggers are exempt).

### Results

**Two-step method.** Cases U1–U3 and U5–U8 run in **one transaction**:
1. set up the custom triggers and functions;
2. take report A;
3. apply the change;
4. take report B;
5. roll back.

Every other case makes one change inside its own transaction and rolls back.

| Case | What was changed | Expected | Current SQL | Previous SQL (`2ef9dab`) |
|---|---|---|---|---|
| U1 | Body of `auth.u_fn()` (called by a custom trigger on `auth.users`); trigger unchanged | 1 | 1 | **0, missed** |
| U2 | Body of `storage.u_fn()` (custom trigger on `storage.objects`); trigger unchanged | 1 | 1 | **0, missed** |
| U3 | Same triggers and functions, nothing changed | 0 | 0 | 0 |
| U4 | Setup vs baseline: both triggers **and** both functions listed | 4 | 4 | **2** (triggers only) |
| U5 | `auth.u_fn()` made SECURITY DEFINER | 1 | 1 | **0, missed** |
| U6 | `auth.u_fn()` owner changed | 1 | 1 | **0, missed** |
| U7 | EXECUTE on `auth.u_fn()` revoked from PUBLIC | 1 | 1 | **0, missed** |
| U8 | `auth.u_fn()` gets `SET search_path = ''` | 1 | 1 | **0, missed** |
| U9 | `public.handle_new_user()` (called by the `auth.users` trigger) changed | 1 (`function`) | 1 | 1 |
| P1 | Storage service's own trigger function body changed | 0 (excluded) | 0 | 0 |
| P2 | `auth.uid()` (Supabase's, not called by a listed trigger) changed | 0 (excluded) | 0 | 0 |
| P3 | Baseline rows for `trigger_function` or any auth./storage. function | 0 | 0 | 0 |
| T1, T2, T5, T6 | New custom trigger with its function in auth or storage | 2 (trigger and its function) | 2 | 1 |
| All other cases (RB, S0, T3, T4, T7, T7b, T8–T10, G1–G10) | As in section 2c | Unchanged | All pass | All pass |

**Totals:**
- **Current SQL:** 35 / 35 as expected.
- **Previous SQL:** 24 / 35. The 11 misses are U1, U2, U4–U8 and T1, T2, T5, T6. Each misses
  exactly the new `trigger_function` lines.

**T1, T2, T5 and T6 now expect 2 differences instead of 1.** The extra line is the new function's
own `trigger_function` record, which those cases now also require by name. The checks are stricter,
not looser.

**Rollback:**
- Every case's statements run between `begin;` and `rollback;` in a single psql session with
  `ON_ERROR_STOP`.
- Later cases confirm it: the regression cases G1–G10 run after the trigger cases, and each still
  shows exactly its own expected count. Any change left behind by an earlier case would have shown up
  as an extra difference.
- P3 shows the baseline has no custom trigger functions.

**Restore-verifier regression** (run at the same time): 20 / 20 as expected.

**Cleanup:**
- no containers left (each run used its own uniquely named containers);
- no `clh-schema-test.*` or `clh-restore-test.*` run folders;
- `backups/` empty before and after.

**Limitations:**
- **Supabase's own functions** (e.g. `auth.uid()`) are deliberately not compared. They're managed
  and versioned by Supabase, and two projects on different platform versions could legitimately
  differ. A change to them in a project is therefore not reported.
- **The Storage service exemption** has not been checked against the real Storage service image;
  see section 2c.
- **Functions that triggers call indirectly** (one function calling another) are covered only when
  that other function is in `public`.

## 2e. Test fixtures, credentials and retention (commit `101cf46`)

**Changes:**
- **Test users** in the restore test are `learner.one/two/three@clh-restore.test`, on the reserved
  `.test` domain (RFC 2606).
  - Each password is random (Python `secrets`), generated at sign-up and never printed or stored.
  - The verifier's optional sign-up check also uses a `.test` address.
- **No real address in the test code.** The fixture no longer uses the administrator's real address,
  so it has no administrator.
  - Phase 2 accepts only the one designated address as admin: `bootstrap_admin()` refuses any other
    account, and check 16 of the verification query compares against that literal address. A valid
    admin can't be created under a `.test` address without changing reviewed migration code, which
    wasn't done.
  - A7 creates its broken admin state directly: a `.test` user allowlisted while its role stays
    `learner`.
  - A7b also creates it directly: a `.test` user holding the `admin` role with no allowlist entry.
- **Local stack credentials.** `local-supabase-stack.sh` generates a random database password (all
  roles) and JWT secret for every stack, unless the caller passes its own. Both test scripts generate
  them per run. The previous fixed values are gone.
- **Retention.** `CLH_TEST_RETAIN` controls what a run keeps:

| Value | Run folder (test backups) | Logs |
|---|---|---|
| `failures` (default) | Deleted | Kept only if a case failed (path printed) |
| `none` | Deleted | Deleted |
| `logs` (restore test only) | Deleted | Kept (path printed) |
| `all` | Kept (path printed) | Kept |

Any other value is refused with exit 2. Only the exact folders the run created (their `mktemp` paths)
are ever deleted.

**Results (local containers only, all three runs at the same time):**
- **Restore-verifier test, default retention:** 20 / 20 as expected (P0 and F0 verified; R1–R3, A2–A4,
  A7 and A7b fail; F1–F10 refused). No temporary folder was left.
- **Schema-comparison test, default retention:** 35 / 35 as expected. No temporary folder was left.
- **Restore test P0 with `CLH_TEST_RETAIN=logs`:** passed. The log folder was kept and its path
  printed; it was then deleted by hand.
- **`CLH_TEST_RETAIN=bogus`:** refused before anything started (exit 2).
- **Cleanup:**
  - no `/tmp/clh-*` folders before or after, apart from the one deliberately kept above;
  - no containers left;
  - `backups/` empty before and after.
- **Address scan:** the kept logs contained no real or `example.com` address.
- **Scope of the scan:** apart from deliberately malformed connection strings in the parser unit
  tests, no test script contains a fixed password or personal address.

## 2f. Run IDs generated with Python `secrets` (review follow-up)

**Change:**
- Both test scripts now build `RUN_ID` as `<shell PID>-<8 characters>`.
- The 8 characters (a–z, 0–9) come from Python's `secrets` module (`python3 -I`).
- The previous `tr -dc … </dev/urandom | head -c 8` pipeline is gone. Under `set -o pipefail`,
  `tr` can exit non-zero when `head` closes the pipe early. This made the old line depend on timing.
- The ID is still checked against `^[0-9]+-[a-z0-9]{8}$` before any container name or folder is built
  from it.
- No `tr -dc` or `/dev/urandom` remains anywhere under `scripts/`. All random values (run IDs, the
  database password, the JWT secret, user passwords) now come from `secrets`.

**Results (local containers only, three runs at the same time):** 
- **Restore-verifier test, default retention:** 20 / 20 as expected.
  - P0 and F0 verified.
  - R1–R3, A2–A4, A7 and A7b fail.
  - F1–F10 refused with exit 4.
- **Schema-comparison test, default retention:** 35 / 35 as expected.
- **Restore test P0 with `CLH_TEST_RETAIN=logs`:** passed. The log folder was kept and its path
  printed. A scan of it found no e-mail address at all. It was then deleted by hand.
- **`CLH_TEST_RETAIN=bogus`:** refused before anything started (exit 2).
- **Cleanup:**
  - no `/tmp/clh-*` folders before the runs;
  - after the runs, only the deliberately kept log folder;
  - no containers left;
  - `backups/` empty before and after.

## 3. Development guard and marker (`00_…`, `01_…`, `build-dev-sql.sh`)

| # | Case | Outcome |
|---|---|---|
| G1 | Mark an empty cluster | Marker created with the reference and system identifier |
| G2 | Mark again | Refused |
| G3 | Mark a database that has users | Refused |
| G4 | Placeholder not replaced | Refused |
| G5 | Guard with the correct reference | `GUARD PASSED` |
| G6 | Wrong reference | `GUARD STOP` |
| G7 | No marker (unmarked project, like production) | `GUARD STOP` |
| G8 | Marker copied into another cluster | `GUARD STOP` (system identifier mismatch) |
| G9 | `pg_control_system()` not executable | `GUARD STOP` (fails closed) |
| G10 | Generated file run with ON_ERROR_STOP **off** after a guard failure | 58 later statements rejected ("transaction aborted"); 0 tables created |
| G11 | Whole file sent as one query (SQL Editor style) after a guard failure | Error; 0 tables created |
| G12 | API roles' access to `clh_env` | None (all false) |
| G13 | Builder with the production reference / a malformed reference | Refused, exit 3 / exit 2 |
| G14 | Reference parser unit tests (`scripts/tests/test-supabase-target.sh`) | 30 / 30 PASS |

## 3a. Stage B preparation: marker, guard and builder (`scripts/tests/test-dev-guard.sh`)

> Local containers only. The dev project reference (`efvgqmkjscwwmosathan`) was used only as text
> inside the generated files. Nothing connected to any Supabase project.

### Revision 3 (after the independent review of `2cc37d1`): the builder never overwrites

**Change to `build-dev-sql.sh`:**
- **Refuses an existing file.** If `dev-run/<action>-<ref>.sql` already exists (or is a link), the
  builder stops with **exit 5** and leaves the file untouched. To rebuild, you delete the old file
  yourself first.
- **Unknown actions are rejected first**, before any path is used.
- **Atomic write.**
  - The file is written to a temporary name in `dev-run/` and checked for a leftover placeholder.
  - It is then hard-linked into place with `ln` (no `-f`). `ln` fails if the name appeared in the
    meantime, so an existing file is never replaced or truncated, even in a race.
  - The temporary name is always removed.
- **Exit codes:** 0 written; 2 usage / reference / unknown action; 3 production reference;
  4 source problem; 5 output exists.
- Unchanged: the SQL files, the generated content and the header.

**Direct check against real files.** The revision 2 review files were still in `dev-run/`. I ran the
new builder for both actions:
- both runs refused with exit 5;
- both files kept their SHA-256 (`5191b6c0…`, `9d62e5c7…`);
- the files were then moved out of `dev-run/` so the final files could be built.

**New test cases:**

| Case | Test | Outcome (both images) |
|---|---|---|
| B4 | Builder run again while `dev-run/mark-<ref>.sql` exists with identical content | Exit 5; SHA-256, inode, size and modification time (ns) unchanged; no temporary file left |
| B5 | Builder run again while that file exists with **different** content (an older reviewed file) | Exit 5; SHA-256, inode, size and modification time unchanged; no temporary file left |

**Results: 26 / 26 on both `supabase/postgres:17.12.0.002` and `17.12.0.006`, two runs at the
same time:**
- the 24 revision 2 cases (the 18 original ones plus M8, N1, N1b, N2, N3 and N4);
- B4 and B5.

No containers, `/tmp/clh-*` folders or generated files were left.

**Not tested:** the race path, where the file appears between the existence check and `ln`. It is
covered by `ln`'s documented refusal to replace an existing name, not by a test.

### Revision 2 (after the independent review of `0de7487`)

**Changes to `00_mark_development_project.sql`:**
- **The executing role must be `postgres`.**
  - New check before anything is created: `current_user = 'postgres'`, otherwise STOP with nothing
    changed.
  - It runs after the reference and database checks, and before the cluster-identifier, marker,
    user and `public` checks.
- **API-role permission check inside the marker transaction.** After the schema, table and row are
  created and the revokes are done, a second `DO` block checks the effective privileges of `anon`,
  `authenticated` and `service_role`, still before `COMMIT`:
  - **Schema `clh_env`:** `USAGE`, `CREATE`.
  - **Marker table:** any table privilege (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `TRUNCATE`,
    `REFERENCES`, `TRIGGER`, `MAINTAIN`).
  - **Columns:** any column privilege (`has_any_column_privilege`).
  - "Effective" includes privileges inherited through role membership (for example
    `pg_read_all_data`) and through `PUBLIC`.
  - Any privilege raises an exception that names each role and privilege. The whole transaction is
    rolled back, so no schema, table or row remains.
  - On success it prints `NOTICE: API-role permission check passed …`.
- **Post-commit report kept** as a second confirmation (changes nothing). Its `table_api_access`
  column now uses the same privilege list, including `MAINTAIN` and column privileges.
- The file's header comment now separates what happens **before COMMIT** (all checks, creation,
  revokes, the permission check) from what happens **after COMMIT** (report only).

**Changes to `build-dev-sql.sh`:**
- The `mark` file's generated header now describes the same split:
  - **BEFORE COMMIT, in one transaction:** each check, the creation, the revokes and the
    effective-permission check. Any failure rolls everything back.
  - **AFTER COMMIT:** a read-only report that changes nothing.
- The `check` file's header now says the file ends in ROLLBACK and changes nothing either way.

**Unchanged:** `01_assert_development_project.sql`.

**New test cases:**

| Case | Test | Outcome (both images) |
|---|---|---|
| M8 | Generated marker file run as `supabase_admin` instead of `postgres` | Refused (wrong role); no marker |
| N1 | `anon` is a member of `pg_read_all_data`, which the marker's REVOKE can't remove | Refused **at the permission check**, i.e. after creation and revokes. Error names `anon: USAGE on schema clh_env`. Rolled back: no `clh_env` schema, table or row |
| N1b | Same run | The error also names `anon: privilege on table clh_env.environment_marker` |
| N2 | `authenticated` is a member of `pg_write_all_data` | Refused at the permission check (`authenticated: USAGE on schema clh_env`). Rolled back: no schema, table or row |
| N3 | Control: an event trigger grants a column privilege to `authenticated` at CREATE TABLE | The marker's REVOKE ALL removes it. Check passes; marker created |
| N4 | Column-only privilege that survives the revokes (one extra `grant select (project_ref) … to authenticated` in a test copy of the file, after the revokes) | Refused at the column check. Rolled back: no schema, table or row |

- **M5 now also requires** the in-transaction `API-role permission check passed` notice.
- A first attempt at N2 used "`service_role` member of `postgres`". That setup is impossible on these
  images, because `postgres` is already a member of `service_role` and Postgres rejects circular
  membership. N2 was changed to `pg_write_all_data`. No check was weakened.
- On the first full run, M8 reported a failure: the test was checking "no marker" while database B
  still held the copy from G4. M8 was moved to after that copy is removed. The marker file itself
  had refused correctly (wrong role).

**Results: 24 / 24 on both images, two runs at the same time:**
- the 18 original cases;
- M8, N1, N1b, N2, N3 and N4.

| Case | Test | Outcome (both images) |
|---|---|---|
| M1 | Raw marker file, placeholder not replaced | Refused; no marker |
| M2 | Marker file with the production reference written in by hand | Refused; no marker |
| M3 | Database with a user in `auth.users` | Refused; no marker |
| M4 | Database with a table in `public` | Refused; no marker |
| M5 | Mark an empty database | Created. The in-transaction API-role check passed. Report: reference correct; cluster identifier equals `pg_control_system()`; `marked_by` postgres; `server_version` 17.12; `schema_api_access` false; `table_api_access` false |
| M6 | Mark again | Refused; still 1 row |
| M7 | `pg_control_system()` not executable by `postgres` | Refused; no marker |
| M8 | Run as `supabase_admin` | Refused; no marker |
| N1, N1b, N2, N3, N4 | As above | As above |
| G1 | Check file on the marked database | `GUARD PASSED`; marker unchanged; 0 public tables |
| G2 | Check file built for another reference | `GUARD STOP` (wrong reference) |
| G3 | Check file on an unmarked database | `GUARD STOP` (no marker) |
| G4 | Marker copied (pg_dump) into another database | `GUARD STOP` (cluster identifier mismatch) |
| G5 | Initial-schema file after G4, `ON_ERROR_STOP` off | Guard failed; 58 later statements rejected; 0 public tables |
| G6 | Initial-schema file after G4, sent as one query (SQL Editor style) | Error; 0 public tables |
| G7 | Check with `pg_control_system()` not executable | `GUARD STOP` (fails closed) |
| G8 | `anon`, `authenticated`, `service_role` read the marker directly | Permission denied for all 3 |
| B1 | Builder: production ref / uppercase / short / unknown action | Exit 3 / 2 / 2 / 2; no file written |
| B2 | Builder run twice | Byte-identical |
| B3 | Where the reference appears in the mark file | 2 header comment lines, 1 code line (`v_expected_ref`); no placeholder |

**Images:**
- `supabase/postgres:17.12.0.002` matches the version the dev project reports.
- `supabase/postgres:17.12.0.006` is the image used for the other tests.
- Both report `server_version` 17.12.

**Cleanup:** no containers, no `/tmp/clh-*` folders and no generated files left in `dev-run/`. The
test refuses to overwrite or delete a file already in `dev-run/`: on one attempt it found the
previous review files and stopped. They were removed by hand and rebuilt from the new commit.

### Revision 1 (`0de7487`), for reference

- Added the post-commit report row.
- Made the builder deterministic (commit in the header, SHA-256 printed).
- Added the test script with the original 18 cases, which passed 18 / 18 on both images.

### Still pending on the hosted project (section 6: H1, H2, H7)

Stage B itself answers each of these. If any check fails, the marker transaction rolls back and
nothing is changed.
- Whether the SQL Editor's role is `postgres` and can read `pg_control_system()`.
- Whether the hosted `public` schema is empty.
- Whether any API role on hosted Supabase has inherited privileges, which the new check would refuse.
- How the SQL Editor runs an explicit `begin; … commit;`.

## 4. Full development rehearsal on a local stack (generated files only)

| Step | Outcome |
|---|---|
| mark → check | `GUARD PASSED` |
| initial-schema | Guard passed; 8 public tables |
| Verification before Phase 2 | FAIL on 13 checks (expected: Supabase default grants) |
| phase2 | Verification OVERALL PASS |
| tests | 97 passed, 0 skipped, 0 errors; 0 users left |
| rollback | Self-check passed |
| Schema after rollback vs a never-migrated database | 161 vs 161 objects, **0 DIFF** |
| Re-apply Phase 2 | Verification PASS |

## 5. Schema comparison detects changes

Inside a transaction that was rolled back afterwards, we changed:
- an index, a column default, a constraint, a view and a sequence (including its increment);
- a table grant, a trigger, RLS (disabled) and a schema CREATE grant.

**Result:** all reported, with 15 DIFF lines, and the database was unchanged afterwards. Two other
comparisons gave the expected results: the same database against itself gave 0 DIFF, and two separate
databases gave 1 expected DIFF (a Storage policy).

## 6. Hosted Supabase validation: status

Apart from section 8 (Stage B on the development project), every result in this report comes from
local containers. Each item below can only be settled on the real hosted projects, in the stages
named, and each stage needs its own approval.
- **Settled by Stage B:** H1 and, for the marker and check files only, H7.
- **Still pending:** everything else.

| # | Pending item | Why it matters | Where it gets settled |
|---|---|---|---|
| H1 | **SETTLED (Stage B, section 8):** `pg_control_system()` is readable by `postgres` in the dev project's SQL Editor. Originally: whether `pg_control_system()` can be read on hosted Supabase, by the `postgres` role in the SQL Editor | The development marker and guard depend on it. If it can't be read, the marker isn't created (fail closed) and the guard design must be revisited | Stage B (marker), on the dev project only |
| H2 | **Actual Storage service behaviour:** its own triggers, functions, ownership, any default policies, and the real `storage.*` table set | The preflight and schema-comparison exemption assumes the Storage service's triggers have their function in schema `storage`, owned by `supabase_storage_admin`, on tables it owns. This hasn't been checked against the real service (image unavailable here) | Stage C/D schema report on dev; Stage H (`supabase start` on your machine) |
| H3 | **Storage file backup and restore** (`supabase storage cp`, bucket settings) | Database backups contain only object metadata. A verified database restore says nothing about files | Stage P1 only if production has Storage objects (snapshot `counts_storage.objects`) |
| H4 | **Hosted Postgres and Auth versions vs the tested images** (Postgres 17.12.0.006, Auth v2.199.0) | Schema, privileges and Auth tables may differ by platform version | Stage A (version noted), Stages C/D |
| H5 | **Whether the hosted Auth service creates triggers on auth tables** | The report lists every auth trigger. Locally the Auth service creates none | Stage C/D schema report on dev |
| H6 | **REST API (PostgREST), Realtime, gateway** | Not available locally. API-level permission behaviour is untested | Stage E (V-tests on dev) |
| H7 | **PARTLY SETTLED (Stage B, section 8):** the SQL Editor ran the generated mark file, with explicit `begin; … commit;`, and the check file, with `begin; … rollback;`. Still pending for the migration, test and rollback files (Stages C–G). Originally: SQL Editor execution of the generated files | Emulated locally with a single-query psql run (G11) | Stages B–D on dev |
| H8 | **Restore into a new hosted project** (recovery R-C) | Not tested at all; the verifier deliberately refuses non-local targets | Separate approval, if ever needed |
| H9 | **The website against a restored stack** | Manual check only (plan §4.6) | Stage H, on your machine |
| H10 | **Supabase CLI 2.x** | The backup script requires CLI 3 or later | — |

## 8. Stage B on the development project `efvgqmkjscwwmosathan` (hosted)

> **Hosted results**, the first in this report.
> - The **development** project only, run by the owner in the Supabase SQL Editor after separate
>   approvals for B0–B1, B3 and B4.
> - Production (`mxnwudtbfzytphxkcsvv`) was not touched. Claude did not connect to any Supabase
>   project. The values below were reported by the owner from the SQL Editor.

**Inputs:**
- Approved build commit: `a975ddfdf5317cfab3f7e55170a9a647bee97280`.
- Documentation at `c26c9a19c0e8e4b98c1d54dbf5853e6c2277555c`.

| Step | What happened | Result |
|---|---|---|
| B0 | Both files built from `a975ddf` in a fresh clone downloaded from GitHub, with the plan's command run as written | Built; checkout clean |
| B1 | SHA-256 compared with the reviewed values | Mark `ec1dcec7fd04c5cb61ecb9e79a7158aa95a8828ece3e0810cb7ca45451c24ae9` and check `2f629429a41a6650c4bc0c0e999235a73679d3b07b22ec3d8e3b2e3728a968ba` both **match**; byte-identical to the reviewed files |
| B2 | Owner checked line 1 (commit `a975ddfdf531`), the reference lines, and the dashboard URL `/project/efvgqmkjscwwmosathan` | Confirmed |
| B3 | Mark file run once, complete and unedited | **Passed.** Result row below; 1 row; no error |
| B4 | Check file run once, complete and unedited; ends in `ROLLBACK` | **Passed.** `Success. No rows returned`; no error |

**B3 result row (as reported by the owner):**

| Column | Value | Required |
|---|---|---|
| `result` | development marker created | same |
| `project_ref` | efvgqmkjscwwmosathan | same |
| `cluster_system_identifier` | 7709921036448056681 | non-zero |
| `marked_by` | postgres | postgres |
| `server_version` | 17.12 | 17.x |
| `schema_api_access` | false | false |
| `table_api_access` | false | false |

**How the passes are established:**
- **B3: the in-transaction checks passed.**
  - The row is produced only after `COMMIT`.
  - Any failed check before it (role, empty project, readable cluster identifier, the API-role
    permission check) raises an error and rolls everything back.
  - The SQL Editor showed no NOTICE text. None was captured, and none was required.
- **B4: the guard passed.**
  - Every guard failure raises an error (`GUARD STOP …`), and none was shown.
  - The `GUARD PASSED` notice wasn't displayed. The SQL Editor doesn't show notices, so the pass is
    established by the absence of an error, as the plan states.
  - The file ends in `ROLLBACK`, so it changed nothing.
- **Transcription.** The cluster identifier was transcribed from a screenshot. It is a record only:
  the guard compares the value stored in the database, not this copy.

**What Stage B settled on hosted Supabase:**
- The SQL Editor runs as `postgres`.
- `pg_control_system()` can be read (H1).
- The new project was empty: no users and no objects in `public`.
- After the marker's revokes, `anon`, `authenticated` and `service_role` have no access to
  `clh_env`. Before COMMIT this was enforced by the effective-permission check; after COMMIT the
  report showed both columns false.
- Explicit `begin; … commit;` and `begin; … rollback;` files run correctly in the SQL Editor (H7,
  partly).

**Next:** Stage C (initial schema), which needs its own approval.

## 9. Stage C preparation: initial schema (local rehearsal only, nothing run on hosted Supabase)

> Local containers only, as in sections 1–5. The dev reference was used only as text in the
> generated files.

**Files:**
- Build commit `5fd5322f372201c5341f8715d5a8e6b4a762ac55`.
- `initial-schema-efvgqmkjscwwmosathan.sql`, SHA-256
  `8436903372d149a6062df637553a457d68c3a1d020b6b021c00b8e62e592ee9a` (348 lines).
- `initial-schema-down-efvgqmkjscwwmosathan.sql`, SHA-256
  `e6ba6a296cec4aca8292886b63600b3ad088b0c31902b47e3fe3b252a0e3b0b8` (168 lines).
- **Same hashes from both builds:** a fresh GitHub clone at that commit and the working tree.
- **Composition checked programmatically:**
  - each file is exactly header + `begin;` + the Stage B guard (reference substituted) + the source
    file byte for byte + `commit;`;
  - the initial-schema file built at `a975ddf` (before this commit's builder change) differs only in
    line 1 (the commit), so the builder change didn't alter any existing output.

**Changes in `5fd5322`:**
- **New:** `supabase/rollback/202612100001_initial_schema_down.sql`.
- **New builder action** `initial-schema-down`. The usage text now prints in full; nothing else in
  the builder changed.
- **New:** `scripts/tests/test-stage-c.sh`.
- **Unchanged:** the migration, the guard and the marker.

### 9.1 What the initial schema creates (all in schema `public` unless stated)

| Kind | Objects |
|---|---|
| Extension | `create extension if not exists pgcrypto`: **no-op** on Supabase, where it is already installed in `extensions` (C1 requires this) |
| Types | `app_role` enum (`learner`, `admin`); `content_status` enum (`draft`, `published`, `archived`) |
| Tables (8) | `profiles` (PK and FK → `auth.users` on delete cascade); `user_roles` (PK and FK → `auth.users` cascade; role default `learner`); `courses` (unique `slug`); `modules` (FK → courses cascade; unique (course_id, slug)); `lessons` (FK → modules cascade; unique (module_id, slug); `estimated_minutes` 1–240); `lesson_progress` (PK (user_id, lesson_id); FKs → `auth.users`, lessons cascade; status check; completed requires `completed_at`); `quiz_attempts` (FK → `auth.users` cascade, lessons set null; score 0–100); `certificates` (FK → `auth.users` cascade, courses **restrict**; unique code; unique (user_id, course_id)) |
| Columns | 54 in total. Snapshot fingerprint `81ee7a17a76a7263fa911120a32ab1ae` |
| Indexes (5 + keys) | `modules_course_sort_idx`, `lessons_module_sort_idx`, `lesson_progress_user_status_idx`, `quiz_attempts_user_date_idx`, `certificates_user_idx`, plus the primary-key and unique indexes |
| Functions (3) | `set_updated_at()`: trigger, invoker, no fixed `search_path` (Supabase's linter flags it; low risk, as it isn't SECURITY DEFINER). `handle_new_user()`: trigger, **SECURITY DEFINER**, `search_path = ''`, inserts profile + `learner` role. `current_user_is_admin()`: SQL, stable, **SECURITY DEFINER**, `search_path = ''` |
| Triggers | `profiles_set_updated_at`, `courses_set_updated_at`, `lessons_set_updated_at` (BEFORE UPDATE); **`on_auth_user_created` AFTER INSERT on `auth.users`** → `handle_new_user()`, the only object outside `public` |
| RLS | Enabled on all 8 tables (not forced: the table owner `postgres` bypasses it, as usual) |
| Policies (19) | `profiles`: select self or admin; update self or admin. `user_roles`: select self or admin; admin ALL. `courses`, `modules`, `lessons`: read published (anon and authenticated; modules and lessons also need published parents) or admin; admin ALL. `lesson_progress`: select own or admin; insert own; update own; admin read. `quiz_attempts`: select own or admin; insert own; admin read. `certificates`: read own or admin; admin ALL |
| Not executed | The trailing "first admin" `update` is a **comment** only. Phase 2 replaces it with `bootstrap_admin()` |

**Policy notes:**
- `progress_admin_read` and `quiz_admin_read` duplicate part of the "own or admin" select policies.
  This is harmless (policies are OR-ed) and not changed here.
- `profiles` has no INSERT policy. Profiles are created only by the SECURITY DEFINER sign-up trigger.

### 9.2 Permissions after Stage C

**Explicit grants in the migration:**

| Table | `anon` | `authenticated` |
|---|---|---|
| `courses`, `modules`, `lessons` | SELECT | SELECT |
| `profiles` | – | SELECT, UPDATE |
| `user_roles` | – | SELECT |
| `lesson_progress` | – | SELECT, INSERT, UPDATE |
| `quiz_attempts` | – | SELECT, INSERT |
| `certificates` | – | SELECT |

**Function EXECUTE:**
- `current_user_is_admin()`: revoked from PUBLIC, granted to `anon` and `authenticated`.
- The two trigger functions keep PostgreSQL's default PUBLIC EXECUTE. They can't be called except
  as triggers.

**Effective grants on Supabase (observed locally, both images, identical):**
- Supabase's default privileges for `postgres` in `public` add **all table privileges** for `anon`,
  `authenticated` and `service_role` on every new table: `DELETE, INSERT, MAINTAIN, REFERENCES,
  SELECT, TRIGGER, TRUNCATE, UPDATE`. They also add EXECUTE on new functions to the same roles.
- So after Stage C, `browser_role_table_grants` shows the full set for `anon` and `authenticated`
  on all 8 tables. The migration's narrower grants are additive and change nothing.
- **Row access is still controlled by RLS.** `TRUNCATE`, `REFERENCES`, `TRIGGER` and `MAINTAIN` are
  not RLS-controlled; they aren't reachable through the REST API, but they are real privileges.
- **Phase 2 section 7** (Stage D) revokes all of these from `anon` and `authenticated` and grants
  least privilege. Hence the plan's instruction to keep the gap between C and D short and empty.
- If the hosted project was created without Supabase's automatic grants, C1's
  `default_privileges_in_public` shows it, and C3 shows only the explicit grants above.
  - This **explicit-only** variant was tested locally in revision 2 (section 9.5, B1–B2), by removing
    the default privileges for `anon` and `authenticated` before applying the schema.
  - The resulting C3 grants were exactly the explicit grants, plus `current_user_is_admin
    anon,authenticated; handle_new_user PUBLIC; set_updated_at PUBLIC`.

### 9.3 Local rehearsal (revision 1): `scripts/tests/test-stage-c.sh`, 13 / 13 on both images (now 26 / 26, see 9.5)

Images `supabase/postgres:17.12.0.002` and `17.12.0.006`, run at the same time. All SQL was run as
`postgres`, from generated files sent as **one query** (as the SQL Editor does).

| Case | Test | Outcome (both images) |
|---|---|---|
| C1 | Snapshot after the Stage B marker | Marker true; Phase 2 false; no public tables, functions, policies; no auth.users trigger; counts 0 / not present |
| C2 | Initial-schema file | GUARD PASSED; no error |
| C3 | Snapshot after | 8 tables; 3 functions; 19 policies; RLS on all; `on_auth_user_created -> handle_new_user`; counts 0; fingerprint `81ee7a17…` |
| C3s | Schema report C1 vs C3 | 146 DIFF lines, all "only in B" (new objects); nothing changed or removed |
| F1 | Sign-up through the Auth server | 1 profile and role `learner` created |
| N1 | Initial-schema file run again | Error (`type "app_role" already exists`); schema unchanged (0 DIFF) |
| N2 | Initial-schema file on an unmarked database | `GUARD STOP`; 0 public relations |
| R1 | Rollback with a user present | Refused; schema unchanged (0 DIFF) |
| R2 | Rollback with a row in `courses` | Refused; row kept |
| R3 | Rollback with an extra table (`admin_allowlist`) | Refused; initial schema kept |
| R4 | Rollback on an unmarked database | `GUARD STOP` |
| R5 | Rollback | Success. Schema report equals C1's (0 DIFF); snapshot equals C1 except the timestamp; marker intact; guard still passes |
| R6 | Initial schema re-applied after R5 | Success; schema report equals C3's (0 DIFF) |

**Cross-checks:**
- The C3 snapshots of both images are identical apart from the timestamp.
- Their schema reports compare with 0 DIFF.

**Regression:**
- `test-dev-guard.sh`: 26 / 26 on both images with the new builder.
- The Stage B files that had already been run were moved out of `dev-run/` into an archive, unchanged
  (hashes `ec1dcec7…` and `2f629429…`), because the builder correctly refused to overwrite them.

### 9.5 Revision 2: pgcrypto and permission assertions (after the independent review)

**What changed:**
- **Implementation commit `cd435d7add3db74ca1bc46e22cea165d262c23f9`. Tests only:**
  - new `scripts/check-stage-c-snapshots.py`;
  - 13 new cases in `scripts/tests/test-stage-c.sh`.
- **Unchanged since `5fd5322`:** all SQL and the builder (`git diff` over `supabase/dev`,
  `supabase/migrations`, `supabase/rollback`, `supabase/tests`, `scripts/build-dev-sql.sh` and
  `scripts/lib` is empty).
- **Unchanged since `a975ddf`:** the Stage B marker, the guard and the migrations.
- **The Stage C files are still built from `5fd5322`.** A fresh GitHub clone gave the same SHA-256
  values (`8436903…92ee9a`, `e6ba6a2…e3b0b8`), and the files are byte-identical to the ones reviewed
  in revision 1.

**The checker** (`scripts/check-stage-c-snapshots.py`) reads saved snapshot files only (SQL Editor
CSV or psql output) and never connects to a database.
- **`c1` checks:**
  - pgcrypto **must be installed in schema `extensions`**: missing fails, and any other schema fails;
  - every other "C1 expected" value in the plan;
  - that `default_privileges_in_public` is one of the two documented variants for role `postgres`.
- **`c3` checks:** the 8 tables, the column fingerprint, the 3 functions, the 19 policies exactly,
  RLS, the trigger and the counts, plus exact permission assertions.
- **Permission variants.** The variant is fixed by C1 and must be unchanged in C3:
  - **supabase-defaults:** C1 has `postgres r` and `postgres f` defaults for `anon` and
    `authenticated` (`arwdDxtm`, `X`). C3 must show all 8 table privileges for both roles on all 8
    tables, and function EXECUTE `current_user_is_admin anon,authenticated; handle_new_user
    PUBLIC,anon,authenticated; set_updated_at PUBLIC,anon,authenticated`.
  - **explicit-only:** C1 has no `r` or `f` defaults for `anon`/`authenticated`. C3 must show exactly
    the migration's grants (section 9.2) and function EXECUTE `current_user_is_admin
    anon,authenticated; handle_new_user PUBLIC; set_updated_at PUBLIC`.
  - **Everything else fails:**
    - a missing or extra grant;
    - a mixed or partial default;
    - C3 not matching C1's variant.
- **Comparison method.** Entries are compared as sets, so ordering that depends on collation or role
  OIDs can't cause a false result.
- **The hosted C1 stop condition in the plan is unchanged.** Running the checker on the exported CSV
  files is an optional extra.

**New cases:** 13, all passing on both images.

| Case | Test | Outcome (both images) |
|---|---|---|
| C1p | Checker `c1` on the real C1 snapshot | OK: pgcrypto in `extensions`; variant supabase-defaults |
| C3p | Checker `c3` on C1 + C3 | OK: variant supabase-defaults |
| G1 | C3 state with TRUNCATE on `courses` revoked from `anon` (rolled back) | **Fails**: missing `courses anon …` entry |
| G2 | C3 state with SELECT on `profiles` granted to PUBLIC (rolled back) | **Fails**: unexpected `profiles PUBLIC SELECT` |
| G3 | C3 state with EXECUTE on `handle_new_user` revoked from `anon` (rolled back) | **Fails**: function grants don't match |
| P1 | C1 state with pgcrypto moved to `public` (rolled back) | **Fails**: "pgcrypto is installed in schema public, not extensions" |
| P2 | C1 state with pgcrypto dropped (rolled back) | **Fails**: "pgcrypto is NOT installed" |
| P3 | C1 snapshot converted to SQL Editor CSV format | OK (CSV input works) |
| B1 | Default privileges for `anon`/`authenticated` removed, then C1 | OK: variant explicit-only |
| B2 | Initial schema applied in that variant, then C3 | OK: exactly the explicit grants |
| B3 | Explicit-only with INSERT on `courses` granted to `anon` (rolled back) | **Fails**: unexpected `courses anon INSERT,SELECT` |
| B4 | Mixed: table defaults present, function defaults absent (rolled back) | **Fails**: "neither the Supabase defaults nor absent" |
| B5 | C1 from the defaults run with C3 from the explicit-only run | **Fails**: variant mismatch |

**Results: 26 / 26 on `supabase/postgres:17.12.0.002` and on `17.12.0.006`, run at the same time.**
- These are the 13 revision 1 cases (unchanged) plus the 13 above.
- The explicit-only C3 snapshots of the two images are identical apart from the timestamp.
- No containers, `/tmp/clh-*` folders or generated test files were left. The reviewed Stage C files
  were archived unchanged during the run and rebuilt afterwards from `5fd5322`, byte-identical.

**Not tested:** any hosted project. Whether hosted shows the supabase-defaults or the explicit-only
variant is only known from the real C1.

### 9.6 Revision 3: every snapshot row is mandatory (after the independent review)

**Finding.** A C1 snapshot with these rows deleted was accepted by the revision 2 checker:
- `public_tables`, `public_columns`, `public_columns_fingerprint`;
- all `counts_auth.*` rows;
- all `counts_public.*` rows.

Revision 2 checked only the values of rows that were present.

**Fix:**
- **Implementation commit `4ec20d7e22fd6de42560bd32a8e55ef71ae19541`**, changing the checker and the
  test only.
- **Unchanged:** the SQL and the builder (unchanged since `5fd5322`); the Stage B marker, guard and
  migrations (unchanged since `a975ddf`).
- **Hashes:** the Stage C files rebuilt from `5fd5322` in a fresh GitHub clone are byte-identical,
  SHA-256 `8436903…92ee9a` and `e6ba6a2…e3b0b8`.

**What the checker now does:**
- **Mandatory rows.** `MANDATORY_ROWS` lists every row `environment_snapshot.sql` produces:
  - 19 items (20 since revision 4, section 9.7: `development_marker`);
  - 20 counts: 4 `auth`, 14 `public`, 2 `storage`.

  All are mandatory in both C1 and C3.
- **Failures:**
  - a missing row fails with `missing row: <name>`;
  - a duplicated row fails;
  - a row the query doesn't produce fails (`unexpected row`).
- **Missing vs empty.** A row that is present but empty is a different case. It is judged on its
  value and is never reported as missing.
  - In C1, `public_tables`, `public_columns` and `public_columns_fingerprint` must be present and
    empty. In C3, an empty `public_tables` fails on its value.
  - SQL NULL counts as empty whether written as an empty field (psql) or as `NULL`/`null` (possible
    in a CSV export).
- **C3 counts.** C3 now also requires the 6 Phase 2 count rows to read `table not present`.
- **Exit codes:**
  - 1 for any failed check;
  - 2 only for a file that isn't a snapshot at all (no known row), or isn't readable.
- **Input formats.** CSV and pipe-delimited input are both still supported. Both CSV line endings
  are covered by tests: `\r\n` (P3) and `\n` (M5, E2).

**New cases** (files derived from the real snapshots; each failing case asserted to exit with code
1):

| Case | Test | Outcome (both images) |
|---|---|---|
| M1 | C1 without `public_tables` | Exit 1: `missing row: public_tables` |
| M2 | C1 without `counts_auth.users` | Exit 1: `missing row: counts_auth.users` |
| M3 | C1 without any `counts_public.*` row | Exit 1: all 14 named as missing |
| M4 | C1 without the reviewer's rows (3 + 4 auth counts + 14 public counts) | Exit 1: exactly 21 missing rows, "21 check(s) failed" |
| M5 | M4 as SQL Editor CSV | Exit 1: the same 21 missing rows |
| M6 | C3 without `public_tables` | Exit 1: `missing row: public_tables` |
| M7 | C3 without `counts_auth.users` | Exit 1: `missing row: counts_auth.users` |
| M8 | C3 without `counts_public.courses` and `counts_public.quizzes` | Exit 1: both named |
| E1 | C3 with `public_tables` present but empty | Exit 1 on the value (`public_tables is ''`), and **not** reported as missing |
| E2 | C1 as CSV with the empty rows written as `NULL` | OK |
| D1 | C1 with a duplicated row | Exit 1: `duplicated row: phase2_applied` |
| U1 | C1 with an extra row | Exit 1: `unexpected row …` |

**Results: 38 / 38 on `supabase/postgres:17.12.0.002` and on `17.12.0.006`, run at the same time.**
- These are the 26 revision 2 cases, unchanged, plus the 12 above.
- All revision 2 positive and negative cases still pass with the stricter checker.
- No containers, `/tmp/clh-*` folders or generated test files were left.

**Mistakes in the test, not the checker, found while writing these cases:**
- **Row count.** I first expected 16 `counts_public` rows. The snapshot has 14, so the reviewer's case
  removes 21 rows, not 23. The expectations were corrected to match the snapshot query.
- **Line ending.** The E2 setup check first failed because Python's CSV writer ends lines with `\r\n`.
  The new converter now writes `\n`; P3's converter still writes `\r\n`.

### 9.7 Revision 4: the snapshot verifies the Development marker's identity (after the independent review)

**Finding (reviewer, before approving C1).** The reviewer reported that `environment_snapshot.sql` tested
`to_regnamespace('clh_env_development')`, a schema that Stage B never creates.
- **Checked:** that text is in the first version of the file (commit `42ce00f`). It was corrected to
  `clh_env` in `6fe3040`, before the Stage B marker existed. The file on this branch at `80f3730`
  tested `to_regnamespace('clh_env') is not null`. So C1 would not have reported `false` because of
  the schema name.
- **Valid part, now fixed:** the old row only said that a schema named `clh_env` exists. It did not
  check the marker table, its row, the project it names, or that it belongs to this database.

**Fix (implementation commit `2a633dd75056af28c7e9330551a3154060733938`).** Snapshot, checker and
test only.
- **Unchanged:** the Stage C SQL and builder (unchanged since `5fd5322`); the Stage B marker, guard
  and migrations (unchanged since `a975ddf`). The C0 files and their SHA-256 values
  (`8436903…92ee9a`, `e6ba6a2…e3b0b8`) are unchanged: the snapshot is not part of any generated file.
- **`environment_snapshot.sql`:** SHA-256 `b791d51b04b32e68367060efe81fc9c1d33d250cabf499ad4fa5ac6a0be00a3d`.
  It is still a single read-only SELECT.
  - **New row 20, `development_marker`**, says what the marker holds (revision 5 adds the schema USAGE check, section 9.8). Each condition is checked in
    order, so no step can fail:
    1. `no clh_env schema`;
    2. `clh_env schema without marker table`;
    3. `marker table not readable by <role>` (checked with `has_table_privilege`);
    4. `cluster identifier not readable by <role>` (checked with `has_function_privilege`);
    5. `marker rows: N (expected exactly 1)`;
    6. otherwise `environment=<e>; project_ref=<r>; cluster_system_identifier matches this database`
       (or `DOES NOT MATCH this database`). The recorded value is compared with the live
       `pg_control_system().system_identifier`, as the guard does.
  - **Row 4, `is_development_marker_present`,** is now `true` only when row 20 is exactly
    `environment=development; project_ref=efvgqmkjscwwmosathan; cluster_system_identifier matches this database`.
    Otherwise it is `false`.
  - **What it can't do:** SQL can't read the project reference of the database it runs in. The
    cluster identifier recorded at Stage B is what ties the marker to this database. The guard is
    still what protects every write.
- **Checker:** `development_marker` is a mandatory row (20 items + 20 counts). In C1 and C3 it must
  be exactly the text above, **and** row 4 must be `true`. Both are checked, so an edited file where
  they disagree fails.
- **Test:** the default reference is now `efvgqmkjscwwmosathan`, because the snapshot recognises only
  that project. The reference is used only as text in local files; nothing connects to that project.

**New cases.** Snapshots are taken by the real query; every change is made in a transaction that
is rolled back. In K1–K8 and K12 the checker must exit 1 with **exactly 2** failures, the two marker
rows. This shows the marker is the only cause.

| Case | Change | `development_marker` / row 4 (both images) |
|---|---|---|
| K1 | Unmarked database (no `clh_env`) | `no clh_env schema` / `false`; checker exit 1 |
| K2 | Marker table dropped, schema kept | `clh_env schema without marker table` / `false`; exit 1 |
| K3 | `project_ref` set to another reference | `…project_ref=abcdefghijklmnopqrst…` / `false`; exit 1 |
| K4 | Recorded cluster identifier changed (as if copied from another database) | `…DOES NOT MATCH this database` / `false`; exit 1 |
| K5 | Marker row deleted | `marker rows: 0 (expected exactly 1)` / `false`; exit 1 |
| K6 | Second row (singleton key dropped) | `marker rows: 2 (expected exactly 1)` / `false`; exit 1 |
| K7 | `environment` set to `production` (check dropped) | `environment=production; …` / `false`; exit 1 |
| K8 | SELECT revoked from `postgres` and `postgres` removed from `pg_read_all_data` | `marker table not readable by postgres` / `false`; the query does not fail; exit 1 |
| K9 | C1 file edited: row 4 `false`, row 20 correct | exit 1 on row 4 |
| K10 | C1 file edited: row 4 `true`, row 20 names another project | exit 1 on row 20 |
| K11 | C1 without `development_marker` | exit 1: `missing row: development_marker` (exactly 1 missing) |
| K12 | C3 state, marker table dropped, checked with `c3` | exit 1, exactly the 2 marker failures |

**Results: 50 / 50 on `supabase/postgres:17.12.0.002` and 50 / 50 on `17.12.0.006`.** These are the
38 revision 3 cases, unchanged and all passing, plus the 12 above. C1 now reads row 4 `true` and row
20 `environment=development; project_ref=efvgqmkjscwwmosathan; cluster_system_identifier matches this database`.
`scripts/tests/test-dev-guard.sh` (Stage B): 26 / 26 on both images.

**Mistake in the first K8, found by the run.** Revoking SELECT from `postgres` alone changed
nothing: on the Supabase image `postgres` is a member of `pg_read_all_data`, so it can still read
the marker. The snapshot correctly reported `true`, and the test was wrong. K8 now also removes
that membership, inside the rolled-back transaction.

**Still local only.** None of this is hosted validation. The hosted C1 run is the first time the
new rows run on `efvgqmkjscwwmosathan`. Stage B's B3 already showed that the SQL Editor's
`postgres` can read `pg_control_system()` and the marker table.

### 9.8 Revision 5: USAGE on schema `clh_env` is checked before any lookup inside it (after the independent review)

**Finding (reviewer).** The `mk` step checked `has_table_privilege(…, 'SELECT')` but not USAGE on
schema `clh_env`.
- **Checked locally, worse than expected:** without USAGE, even resolving the name
  `clh_env.environment_marker` (in `to_regclass` and `has_table_privilege`) raises
  `permission denied for schema clh_env`. With the revision 4 SQL (`2a633dd`), the whole snapshot
  stopped with that error instead of reporting `false`. This was reproduced on
  `supabase/postgres:17.12.0.002` in a rolled-back transaction.
- **Hosted relevance:** none expected for C1. On hosted Supabase, `postgres` owns `clh_env` (B3,
  `marked_by postgres`) and is a member of `pg_read_all_data`. The fix makes the snapshot robust
  anyway.

**Fix (implementation commit `b7b3d75d8ac69009bb843d50d5747a07d42526dc`).** Snapshot and test only.
- **Unchanged:** the checker (since `2a633dd`); the Stage C SQL and builder (since `5fd5322`); the
  Stage B marker and guard (since `a975ddf`). The C0 hashes are unchanged.
- **`environment_snapshot.sql`:** SHA-256 `e19aa1043cf4ba65879530c4ac75745958c6b7e3b87fdd6b22967383f8d7dbe7`.
- **Order of checks:**
  1. schema exists (`to_regnamespace`, needs no privilege);
  2. **new:** `has_schema_privilege('clh_env', 'USAGE')`; if it is false, the row reads
     `marker schema clh_env not usable by <role>` and nothing inside the schema is looked up;
  3. table exists;
  4. table SELECT;
  5. `pg_control_system()` EXECUTE;
  6. only then the `query_to_xml` read.

**New cases.** Each is a change in a rolled-back transaction on stack D, in the C1 state.

| Case | Test | Result (both images) |
|---|---|---|
| K13p | Precondition: USAGE on `clh_env` revoked from `postgres` and `pg_read_all_data` membership removed. Checked as `supabase_admin` | `postgres` still has SELECT on the marker table (`true`) and no USAGE on `clh_env` (`false`) |
| K13s | Snapshot as `postgres` in that state | Completes, exit 0, all 40 rows |
| K13 | Its row 4 / row 20; checker `c1` | `false` / `marker schema clh_env not usable by postgres`; checker exit 1 with exactly the 2 marker failures |

K8 (SELECT revoked, USAGE kept) still reports `marker table not readable by postgres`. So both
messages are reached separately.

**Results: 53 / 53 on `supabase/postgres:17.12.0.002` and 53 / 53 on `17.12.0.006`.** These are the
50 revision 4 cases, unchanged and passing, plus K13p, K13s and K13. Local only, not hosted
validation.

### 9.9 Revision 6: default privileges observed at C1 (`dxtm-defaults`), and the C2 restriction step

**Hosted C1 (read-only, run by the user on `efvgqmkjscwwmosathan`).**
- Export `Supabase Snippet Untitled query.csv`, SHA-256
  `c767c4f94b1788b34541c517f7d33c0cf739714f7624fe537cf93f5502bfea74`, 40 rows. It was reviewed
  independently; the file itself was not passed to this session.
- The reviewer ran an older copy of the checker (without `development_marker`). It reported:
  - `development_marker` as an unexpected row: an old copy, fixed by using the current checker;
  - `default_privileges_in_public` as neither documented variant. This is a real finding.
- **Row 18 as reported by the reviewer** (role `postgres`, schema `public`):
  - tables: `anon=Dxtm`, `authenticated=Dxtm`;
  - functions: `postgres=X` only;
  - sequences: `postgres=rwU` only.

  Other entries in that row, for example `supabase_admin`'s or `service_role`'s table entry, were
  not passed on. The checker reads only `postgres`'s `anon`/`authenticated` entries for tables and
  functions.

**1. How PostgreSQL applies these defaults to the Stage C tables.**
- C2 runs as `postgres` in the SQL Editor, so every table the migration creates is owned by
  `postgres` in `public`.
- At `CREATE TABLE`, PostgreSQL starts from the built-in default (owner only) and **adds** the
  schema-level entries in `pg_default_acl` for (`postgres`, `public`). Schema-level defaults can
  only add privileges, never remove built-in ones.
- So each of the 8 tables starts with `anon=Dxtm` and `authenticated=Dxtm`:
  - `D` = TRUNCATE;
  - `x` = REFERENCES;
  - `t` = TRIGGER;
  - `m` = MAINTAIN (PostgreSQL 17).
- The migration's `grant` statements then add its explicit SELECT/INSERT/UPDATE grants **on top**.
  The migration contains no `revoke` on tables; its only revoke is on `current_user_is_admin()`.
- Functions: the schema-level entry `postgres=X` adds nothing. `handle_new_user()` and
  `set_updated_at()` keep the built-in default, which includes PUBLIC EXECUTE.
  `current_user_is_admin()` is set explicitly by the migration.
- Sequences: the migration creates none.

**2. Reproduced locally** (`supabase/postgres:17.12.0.002` and `.006`, identical results). The
defaults were reproduced with `alter default privileges … revoke select, insert, update, delete on
tables from anon, authenticated` (and functions and sequences revoked from the API roles), giving
`r: postgres=arwdDxtm/postgres,anon=Dxtm/postgres,authenticated=Dxtm/postgres,service_role=arwdDxtm/postgres`
and `f: postgres=X/postgres`. Then the migration ran **without** the new step:

| Table | anon | authenticated |
|---|---|---|
| certificates | MAINTAIN,REFERENCES,TRIGGER,TRUNCATE | MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE |
| courses, lessons, modules | MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE | MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE |
| lesson_progress | MAINTAIN,REFERENCES,TRIGGER,TRUNCATE | INSERT,MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE |
| profiles | MAINTAIN,REFERENCES,TRIGGER,TRUNCATE | MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE |
| quiz_attempts | MAINTAIN,REFERENCES,TRIGGER,TRUNCATE | INSERT,MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE |
| user_roles | MAINTAIN,REFERENCES,TRIGGER,TRUNCATE | MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE |

**Yes: both roles hold TRUNCATE, TRIGGER, REFERENCES and MAINTAIN on all 8 tables** (64 of 64
`has_table_privilege` checks true). Nothing in Stage C removes them. Phase 2 section 7
(`revoke all … from anon, authenticated`) would, but only at Stage D.

**3. Security implications** (each demonstrated as `anon` in a transaction that was rolled back):
- **TRUNCATE bypasses RLS.**
  - `anon` sees 1 of 2 `courses` rows (RLS) and is refused DELETE (no grant).
  - Yet `TRUNCATE public.courses CASCADE` succeeded. It emptied `courses` and the 5 tables that
    reference it (`modules`, `lessons`, `lesson_progress`, `quiz_attempts`, `certificates`): 0 rows
    left.
  - RLS and row policies are never consulted for TRUNCATE, and TRUNCATE fires no DELETE triggers.
- **TRIGGER lets the role attach code to the table.**
  - `anon` created `AFTER INSERT ON public.courses … EXECUTE FUNCTION public.handle_new_user()`. That
    is a SECURITY DEFINER function, usable because PUBLIC has EXECUTE.
  - From then on, every insert into `courses` by anyone would run it with its owner's rights.
- **MAINTAIN allows LOCK TABLE, VACUUM, ANALYZE, REINDEX and CLUSTER.**
  - `anon` held `LOCK TABLE public.profiles IN ACCESS EXCLUSIVE MODE`, which blocks every reader and
    writer until the transaction ends. That is a denial of service.
- **REFERENCES** was not usable: neither role can create tables (no CREATE on `public`). It stays a
  latent privilege.
- **Reachability.** The REST API (PostgREST) only issues SELECT/INSERT/UPDATE/DELETE and function
  calls, and GraphQL issues no DDL or TRUNCATE. So with only the anon key these are not reachable
  directly. They become reachable through any path that runs SQL as `anon`/`authenticated`, such as
  a SECURITY INVOKER function with dynamic SQL, or a future bug. That is defence in depth, but the
  privileges exist only because of the defaults, the app does not need them, and RLS cannot limit
  them.

**4. Remediation: restrict in the same transaction.**
- **New file:** `supabase/dev/02_restrict_initial_schema_privileges.sql`, SHA-256
  `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea`.
- **Builder:** `build-dev-sql.sh initial-schema` now emits `begin; guard; migration; restriction;
  commit;`. The other actions' output is unchanged.
- **What the step does, on the 8 tables only:**
  1. `revoke all … from anon, authenticated`;
  2. re-grant exactly the migration's own explicit grants, copied verbatim from its last section;
  3. a fail-closed check. If `anon`, `authenticated` or PUBLIC then hold anything other than exactly
     those 15 privileges, at table or column level, it raises
     `STOP: initial-schema table privileges are not exactly the explicit grants …` and the whole
     Stage C transaction rolls back.
- **What it doesn't touch:**
  - default privileges, project-wide (alternative B, rejected below);
  - RLS policies, functions, `service_role`, `clh_env`;
  - the migration file itself, which is still byte-identical to the one applied in production.
- **Why this option:**
  - It closes the gap atomically: the privileges never exist after COMMIT.
  - It produces the same end state in all three variants.
  - It is the same end state Phase 2 section 7 already intends for these tables.
- **Alternatives rejected:**
  - (A) Accept the gap until Stage D: the privileges would exist on the development project.
  - (B) Change the project's default privileges before C2: changes Development permissions beyond
    Stage C's objects, and makes development differ from production's defaults.
  - (C) Edit the reviewed migration: it is the production history file.
- **Residual, by PostgreSQL design:** `authenticated` keeps the migration's explicit **table-level**
  UPDATE on `profiles` and `lesson_progress`. Table-level UPDATE also permits `LOCK TABLE`
  (observed for `profiles`, H5r). This is not caused by the default privileges; Phase 2 section 7
  replaces those grants.
- **Not covered:** the project's default privileges remain `Dxtm`. Any other table later created by
  `postgres` in `public` would receive them. Phase 2's own tables are covered by its section 7.

**5. Generated files (build commit `d6fc38525112fdbedcdc6b7f0199494c54c8eb2c`).**
- `initial-schema-efvgqmkjscwwmosathan.sql`: SHA-256
  `5b9e0b40fff8082db5017c81900581835db996e16a9d5a5584ae63f1548f07f8`. It was verified to equal the
  reviewed `5fd5322` file with only two differences: line 1 (commit) and the restriction file
  inserted before the final `commit;`.
- `initial-schema-down-efvgqmkjscwwmosathan.sql`: SHA-256
  `0df4ddbec751a2195b08628ad54d2267fe7eb8413b3f054effc6982664575b47`. Its body is identical; only
  line 1 changed.
- The `5fd5322` files are superseded, so C0/C0r must be repeated.

**6. Checker** (`scripts/check-stage-c-snapshots.py`, SHA-256
`6a2f69d40914f52c45a62cc06646afbfaf778b16f5ee0930748022dc77279a26`).
- **Third variant `dxtm-defaults`,** recognised only when both roles have exactly `Dxtm` on tables
  and no function entry. Mixed (H8) and partial (H8b) entries still fail. `c1` prints a `NOTE:` that
  this variant is safe only with the restriction step.
- **C3 table grants** must now be **exactly the 11 explicit entries in every variant.** The
  `supabase-defaults` expectation of "all 8 privileges on every table" is removed, because the
  restriction step makes it wrong.
- **Function grants** remain variant-specific: `EXPLICIT_FUNCS` for `dxtm-defaults` and
  `explicit-only`.

**7. Tests:** `scripts/tests/test-stage-c.sh`, **63 / 63 on `17.12.0.002` and on `17.12.0.006`.**
The guard suite is 26 / 26 on both images. Changes:
- **Updated:** C2 (also requires `TABLE PRIVILEGES RESTRICTED`); G1 (now TRUNCATE *granted* → fails
  as unexpected); B4 and B5 (new messages).
- **New:**

| Case | Test | Result (both images) |
|---|---|---|
| H1 | Observed defaults reproduced; C1 | `C1 OK … dxtm-defaults` + NOTE; row 18 holds `anon=Dxtm/postgres,authenticated=Dxtm/postgres` and `postgres f: postgres=X/postgres` |
| H2 | Migration **without** the step | 64/64 privileges; anon TRUNCATE CASCADE leaves 0 rows; anon attaches `handle_new_user()`; checker `c3` FAILS naming every extra grant |
| H3 | Real Stage C file | GUARD PASSED, TABLE PRIVILEGES RESTRICTED; `C3 OK (permissions: variant dxtm-defaults)` |
| H4 | After H3 | 0/64; exactly 15 table privileges for anon/authenticated |
| H5 | After H3, as anon and authenticated on `courses` | TRUNCATE, CREATE TRIGGER, LOCK TABLE, ANALYZE: 8/8 refused |
| H5r | Residual | authenticated can LOCK `profiles` via its explicit table UPDATE (recorded, by design) |
| H6 | After H3 | Sign-up creates profile + learner; authenticated updates own profile; `set_updated_at` fires |
| H7 | An event trigger re-grants TRUNCATE during the file | `STOP … Unexpected: {"courses anon TRUNCATE"}`; whole file rolled back; 0 public relations |
| H8 / H8b | Mixed (tables Dxtm + functions X) / partial (tables Dx) | `c1` FAILS: not a documented variant |

**8. Rerun against the exact hosted CSV: not done here.** The file never reached this session. The
command is in the plan (C1, optional check). With row 18 as reported, the current checker should
print `C1 OK (pgcrypto in extensions; default privileges: dxtm-defaults)` and the NOTE. That
expectation is shown only on the locally reproduced equivalent (H1), not on the hosted file.

### 9.10 Stage C on the development project `efvgqmkjscwwmosathan` (hosted)

All steps below were run by the user, who reported the results. This session never connected to
Supabase.

| Step | Result (as reported by the user) |
|---|---|
| C0 (repeat) | Built from `d6fc38525112fdbedcdc6b7f0199494c54c8eb2c` in `../clh-stage-c2`. Both hashes matched: `initial-schema` `5b9e0b40fff8082db5017c81900581835db996e16a9d5a5584ae63f1548f07f8`, `initial-schema-down` `0df4ddbec751a2195b08628ad54d2267fe7eb8413b3f054effc6982664575b47` |
| C0r (repeat) | Line 1 `(sources: commit d6fc38525112).`, `v_expected_ref` `'efvgqmkjscwwmosathan'`, restriction step present before `commit;` |
| C1 | Read-only snapshot export `c767c4f9…bfea74` (40 rows, reviewed independently). Current checker (`6a2f69d4…79a26`): `C1 OK (pgcrypto in extensions; default privileges: dxtm-defaults)`, exit code 0 |
| C2 | Approved by the user for `efvgqmkjscwwmosathan` after verifying the project URL and the file hash. The whole file was run once in the SQL Editor. Result: **`Success. No rows returned`**, no error, no destructive-operation warning reported |

**What `Success` establishes.** The file is one transaction, and any exception rolls all of it
back. So success means all of the following held:
- the guard passed: one marker row for `efvgqmkjscwwmosathan`, with the cluster identifier matching
  the one recorded at Stage B;
- the migration completed;
- the restriction step's fail-closed check found exactly the 15 explicit table privileges for
  `anon` and `authenticated`.

The NOTICE lines (`GUARD PASSED`, `TABLE PRIVILEGES RESTRICTED`) are not shown by the SQL Editor
(H7 in section 6). They are established by the absence of an error, not observed.

**Screenshot note.** The dashboard header showed the project `Claude-learning-hub-dev`, branch
`main`, with the label `PRODUCTION`. That label is Supabase's name for a project's default branch,
not the production project. The production project is `mxnwudtbfzytphxkcsvv`, which has no marker:
the guard would have stopped there before creating anything.

**Not yet verified:** the resulting schema and grants. Those are C3, which needs its own approval.

### 9.11 Stage C3 on the development project: reported result and archival status (G1–G4)

**Prepared 2026-12-12 from evidence already available. No C3 query and no hosted query was run to
prepare it. This entry does not change or replace 9.10.**

| Item | Available evidence | Where | Status |
|---|---|---|---|
| C3 read-only snapshot (G1) | Reported by the owner in the Stage C closure brief: the snapshot was taken after C2 and reviewed independently (ChatGPT) | Owner's files; slot `supabase/evidence/stage-c/c3_snapshot.csv` | Reported and reviewed independently; **not archived**; SHA-256: *to be filled from the owner's file* |
| C3 checker (G2) | Reported: `C3 OK (permissions: variant dxtm-defaults)` | Slot `c3_checker_output.txt` | Reported (summary only); full output **not archived** |
| C1 → C3 schema comparison and function definitions (G3) | Reported: the structure comparison matched, and the three function definitions matched the reference | Slot `c1_c3_schema_comparison.txt` | Reported (summary only); **not archived** |
| C3 approval (G4) | No explicit "C3 approved" message is in the conversation record kept by the assistant. C3 was run by the owner, read-only, after C2 | This entry | **Draft, needs owner confirmation** (text below) |

**Draft G4 record, for the owner to confirm or correct:**
> "C3 (read-only snapshot, checker and schema comparison) was run by the owner on the development
> project `efvgqmkjscwwmosathan` after C2. No data or permissions were changed. The approval was
> given by the owner at the time of running and is recorded here retrospectively on
> `<date of confirmation>`."

**Independent safety net:** the Stage D pre-flight (`supabase/stage-d/10_preflight_stage_c_state.sql`)
re-checks the C3 state inside the Stage D transaction. Its privilege checks cover `PUBLIC`, `anon`
and `authenticated` only (`supabase/review/STAGE_D_ACL_COVERAGE.md`). This complements the archival;
it does not replace it.

#### 9.11a G4 recorded: owner's confirmation (added 2026-12-12)

Added after the entry above, which is left unchanged. The owner's confirmation is recorded **verbatim**, as given in the conversation on 2026-12-12:

> "I confirm that I ran the C3 read-only snapshot, checker and schema comparison on the Development
> project `efvgqmkjscwwmosathan` after C2 on 12 December 2026. To the best of my knowledge, no data
> or permissions were changed during these checks. This confirmation is being recorded retrospectively
> on 12 December 2026."

**Wording compared with the draft above** (recorded so that the record is exact; nothing is inferred):
- **Confirmed:**
  - C3 (snapshot, checker and comparison) was run by the owner, on `efvgqmkjscwwmosathan`, after C2, on 12 December 2026;
  - the record is retrospective, made on 12 December 2026.
- **Qualified:** "no data or permissions were changed" is given "to the best of my knowledge".
- **Not stated in these words:** "the approval was given by the owner at the time of running". The owner is the person who approves each step, and ran C3 personally. This record therefore serves as the C3 approval record, unless the owner says otherwise.

**Status after this entry:**

| Slot | Status |
|---|---|
| G4 | **Recorded** (this entry) |
| G1, G2, G3 | **Still not archived.** The files have not been provided yet. No query was run, and none will be run, to recreate them |

Stage C stays **PASS WITH OBSERVATIONS, not formally closed**, until G1–G3 are archived and reconciled, or until the owner decides how to proceed without them.

#### 9.11b G1–G3: accepted evidence limitation (owner decision, added 2026-12-12)

Added after 9.11a, which is left unchanged.

**The owner's decision, 2026-12-12:**
- G1 (C3 snapshot export), G2 (C3 checker full output) and G3 (C1 → C3 schema comparison) are retained as **outstanding evidence gaps**;
- they are **not** recreated, and no C3 query is run again;
- unavailable historical files must not block the project indefinitely, so the gap is accepted as an **evidence limitation that requires formal disclosure**.

**Recorded status:** Stage C is **PASS WITH OBSERVATIONS, closed with a disclosed evidence limitation**:

| Slot | Status |
|---|---|
| G1–G3 | Not archived. Only the owner-reported summaries in 9.11 exist |
| G4 | Recorded (9.11a) |

**Compensating control** (it verifies the current state; it does not replace the files): the Stage D file's part 10 checks the exact C3 state inside the D2 transaction, before any change.

**Disclosure obligation:** this limitation is stated in `supabase/review/STAGE_D_HOSTED_DEV_PROPOSAL.md` §0. It must be repeated in the Stage D closure report and in any later stage that relies on Stage C.

If any of the files is found later, it can still be archived and reconciled as described in `supabase/evidence/stage-c/README.md`.

### 9.4 Assumptions and risks specific to hosted Supabase (Stage C)

| # | Assumption or risk | If it doesn't hold |
|---|---|---|
| C-H1 | `postgres` may create a trigger on `auth.users` and foreign keys to `auth.users` (Supabase documents this pattern; not yet run on this project) | Error; the transaction rolls back; nothing is created. Stop and redesign |
| C-H2 | `pgcrypto` is already installed in schema `extensions` | C1 shows it. If not, stop before C2 (otherwise it would be installed into `public`) |
| C-H3 | Supabase's default privileges in `public` decide the effective grants (section 9.2) | C3's grant row differs. Both variants are acceptable and both were tested locally (section 9.5); anything else is a stop, enforced by `scripts/check-stage-c-snapshots.py` |
| C-H4 | No users or data are added between C and D | Otherwise the C-rollback refuses (by design), and Phase 2 meets real data in development |
| C-H5 | Hosted has more extensions than the local image (e.g. `pg_graphql`). GraphQL exposes the same tables under the same grants and RLS | Covered by D (grants) and E (API tests) |
| C-H6 | The hosted Auth version uses `raw_user_meta_data` (C1 row) | C1 stops if it's missing |
| C-H7 | The SQL Editor runs a 348-line file as one transaction, as with Stage B's files | An error rolls everything back |
| C-H8 | The SQL Editor's "destructive operation" warning appears only for the rollback file (it drops objects) | Confirm only when deliberately running C-rollback |
| C-H9 | Hosted event triggers (e.g. PostgREST schema reload, optional automatic RLS) don't interfere | An error rolls back. Automatic RLS would be harmless (RLS is enabled anyway) |

## 7. Known limitations of the local tests (kept deliberately)

- **No valid administrator in the restore fixture.**
  - The restore test fixture has no administrator, so **restoring a valid administrator (allowlist
    entry + mirrored admin role + the designated address) is NOT tested**.
  - Phase 2 accepts only the one designated real address as administrator: `bootstrap_admin()`
    refuses any other account, and verification check 16 compares against that literal address.
  - The fixture uses reserved `.test` addresses instead of a real one, so a valid admin can't be
    created. The reviewed Phase 2 admin policy was deliberately **not** changed to accommodate the
    test.
  - What is tested: inconsistent admin states fail the restore (A7, A7b). The admin rules themselves
    are covered by the Phase 2 security suite (97 tests).
  - Valid-admin restore is first exercised for real in Stage H (dev backup rehearsal), after the dev
    admin exists (Stage E).
- **Storage is emulated.** Only minimal `storage.buckets` / `storage.objects` / `storage.migrations`
  tables, created by the test helper, not by the Storage service.
- **Platform-managed functions aren't compared.** Supabase's own functions (e.g. `auth.uid()`) are
  excluded from the schema comparison by design.
- **Indirectly called functions.** A function called by a trigger function is covered only if it's in
  `public`.
