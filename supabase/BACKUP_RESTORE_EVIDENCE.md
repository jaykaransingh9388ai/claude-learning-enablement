# Test evidence: backup, restore, guard and schema-comparison tools

> **Scope.** These are local tests in a throwaway sandbox.
> - They ran against containers of the official images `supabase/postgres:17.12.0.006` and
>   `supabase/gotrue:v2.199.0`, bound to 127.0.0.1, with seeded test users and data.
> - **No Supabase project, development or production, was contacted.**
> - These results are **not** Supabase validation. The hosted platform is validated only by
>   `DEV_ENVIRONMENT_PLAN.md`, stages B–H.
>
> **What the stacks didn't include:** PostgREST, Storage API, Realtime and the gateway. Their images
> couldn't be downloaded in this sandbox. Storage tables were emulated with the minimal
> `storage.buckets` and `storage.objects` tables.

## 1. Backup and local restore (`supabase-backup.sh`, `supabase-restore-verify.sh`)

The source database had the initial schema plus Phase 2, 3 users with identities, profiles, progress,
1 Storage object row, and the triggers on `auth.users`. The target was a fresh empty stack.

| # | Test | CLI method (CLI 3.6.0) | pg_dump method (pg_dump 17) |
|---|---|---|---|
| 1.1 | Reference read from the URL, shown, compared with `--ref` | Pass | Pass |
| 1.2 | File integrity: SHA-256 of every file plus completeness markers | 10 files OK; 3 data files complete | Archive lists; every non-empty table has data |
| 1.3 | Restore in one transaction into an empty local database | Pass | Pass, after a fix (see note below) |
| 1.4 | Rows: count and checksum per table, compared with the source manifest | 42 tables identical | 42 tables identical |
| 1.5 | `auth.users` / `auth.identities` checksums; account rules A1–A7 (section 2a) | 3/3 and 3/3 identical; rules all pass | Same |
| 1.6 | Sign-in with the original password through the Auth server after restore | learner account PASS | admin account PASS |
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

| Case | What was broken | Expected | Actual RESULT | Exit | Section 3 | Reason reported |
|---|---|---|---|---|---|---|
| P0 | Nothing | DATABASE VERIFIED | DATABASE VERIFIED - STORAGE FILES NOT VERIFIED | 0 | PASS | All rules 0; 1 admin |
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

## 6. Not tested (needs the hosted project or your machine)

- **Any hosted Supabase project.** This includes whether `pg_control_system()` can be read there:
  stage B proves or disproves it.
- **REST API, Storage API and Realtime:** stage E on dev; `supabase start` on your machine.
- **Storage file backup and restore** (`supabase storage cp`).
- **The SQL Editor itself:** it was emulated with a single-query psql run (G11).
- **The website against a restored stack** (plan §4.6, manual).
- **Supabase CLI 2.x:** the script requires CLI 3 or later.
- **Restore into a new hosted project (recovery R-C).**
