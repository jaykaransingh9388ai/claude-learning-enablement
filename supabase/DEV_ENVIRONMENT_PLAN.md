# Development environment plan: `claude-learning-hub-dev` (revision 5)

> **Revision 3**, matching `BACKUP_RESTORE_EVIDENCE.md` revision 3 (section 3a, Stage B revision 3).
> Approved Stage B build commit: `a975ddfdf5317cfab3f7e55170a9a647bee97280`. Revision 3 changes
> documentation only: the Stage B sequence (build, verify hash, review, execute) and the revision
> labels. No SQL, guard, check or builder logic changed since that commit.
>
> **Revision 4** (Stage C, before C1): the read-only snapshot now verifies the Development marker's
> identity, not only that schema `clh_env` exists (commits `2a633dd` and `b7b3d75`; evidence sections 9.7 and 9.8). The
> Stage C build files and their hashes are unchanged.
>
> **Revision 5** (Stage C, after C1): C1 showed default privileges that give `anon` and
> `authenticated` TRUNCATE, REFERENCES, TRIGGER and MAINTAIN on every new table (variant
> `dxtm-defaults`, evidence section 9.9). The Stage C file now also restricts the 8 tables to the
> migration's explicit grants, in the same transaction, failing closed. **New build commit
> `d6fc385`, new hashes; the earlier C0 files (`5fd5322`) must not be used.**

**Status:**
- **Stage A done**: the dev project `efvgqmkjscwwmosathan` was created.
- **Stage B done in development only**:
  - B0–B2 confirmed;
  - B3 marker created (cluster identifier `7709921036448056681`);
  - B4 guard passed;
  - results are in `BACKUP_RESTORE_EVIDENCE.md` section 8.
- **Stage C: C0, C0r, C1 and C2 done on the development project** (evidence section 9.10):
  - C0 and C0r repeated with the revision 5 files (build commit `d6fc385`, `5b9e0b40…f07f8`);
  - C1 checker passed on the hosted export (`dxtm-defaults`, exit 0);
  - C2 executed: `Success. No rows returned`.
  **C3 (read-only reports and checker) is pending its own approval.**
- **2026-12-12 review (documents only, nothing executed):** `supabase/review/STAGE_C_FINAL_AUDIT.md`,
  `STAGE_C_RISK_REGISTER.md`, `STAGE_D_SECURITY_DESIGN.md`, `STAGE_D_TEST_PLAN.md`,
  `STAGE_D_APPROVAL_CHECKLIST.md`; drafts in `supabase/stage-d/`. Stage C: PASS WITH OBSERVATIONS,
  closure pending the C3 evidence (audit §8).
  **Warning (risk F5): do not run `supabase/rollback/202612110001_phase2_security_hardening_down.sql`
  on development as it is.** Its step 4 re-grants ALL on the 8 tables to `anon` and `authenticated`.
  Use the corrected Stage D rollback once it has been approved. Stages D onward have not started. Production and the Netlify site haven't been touched.
- **2026-12-12 Stage D v2 package (repository only, nothing executed against any database):**
  - parts in `supabase/stage-d/` (see its `README.md`);
  - builder actions `stage-d` / `stage-d-rollback` with `--opt1=yes|no --opt2=yes|no`;
  - generated review copies in `supabase/stage-d/generated/`;
  - `STAGE_D_HASH_REGISTER.md` and `STAGE_D_V2_CHANGELOG.md`.

  The Stage D table below (steps D1–D5) is **superseded** by `supabase/review/STAGE_D_APPROVAL_CHECKLIST.md`
  v2: Stage D runs the `stage-d` file, never the plain `phase2` action.
- Every step is done by you. Each stage has its **own approval**, and no stage starts until its
  approval has been given.

> **Fixed facts.**
> - **Production is `mxnwudtbfzytphxkcsvv`.** It serves the live site
>   `claude-learning-enablement-2wnf.netlify.app`, on the Free plan, with no scheduled backups.
> - **Development is the new project `claude-learning-hub-dev`.** Its reference is only known once
>   it has been created.
> - **Production stays untouched during all development stages (A–H).** Development testing doesn't
>   depend on a production backup, and production stages (P1–P3) aren't needed for development testing.

Test evidence for every tool in this plan is in `supabase/BACKUP_RESTORE_EVIDENCE.md`. It comes from
local tests on the official Supabase Postgres 17 and Auth images. **It isn't proof about hosted
Supabase.** Section 7 lists what can only be confirmed there.

## 0. Files

| File | Purpose | Writes to a database? |
|---|---|---|
| `scripts/build-dev-sql.sh` | Builds the ready-to-paste file for one development action: guard + script in one transaction, with the dev reference filled in and checked | No (writes `dev-run/*.sql`, which is git-ignored) |
| `supabase/dev/00_mark_development_project.sql` | Creates the development marker (Stage B) | Dev only, once |
| `supabase/dev/01_assert_development_project.sql` | Guard; fails closed (§2) | No |
| `scripts/supabase-backup.sh` | Read-only logical backup (CLI or pg_dump method) | No |
| `scripts/supabase-restore-verify.sh` | Restores a backup into a **local, empty** database and verifies it | Local target only; refuses anything else |
| `scripts/compare-schema-reports.sh` | Compares two schema reports | No |
| `scripts/sql/backup_manifest.sql`, `auth_storage_customizations.sql`, `public_privileges.sql` | Read-only queries used by the backup | No |
| `supabase/reports/schema_comparison.sql` | Full schema report: columns and defaults, constraints, indexes, triggers, views, sequences, functions, policies, all privileges | No |
| `supabase/reports/environment_snapshot.sql` | Quick fingerprint and row counts (limitations in its header) | No |
| `scripts/lib/supabase-target.sh` | Reads the project reference from a connection string | No |
| `scripts/tests/test-supabase-target.sh`, `scripts/tests/local-supabase-stack.sh` | Parser unit tests; throwaway local stack for tests | Local only |
| `supabase/rollback/202612100001_initial_schema_down.sql` | Undo of the initial schema on an **empty development** database (Stage C rollback); built with `build-dev-sql.sh initial-schema-down` | Dev only, with its own approval |
| `scripts/tests/test-stage-c.sh` | Local rehearsal of Stage C and its rollback, plus snapshot-checker and marker-identity cases (53 cases) | Local only |
| `scripts/check-stage-c-snapshots.py` | Checks C1 and C3 snapshot exports: every row present, Development marker identity, pgcrypto schema, exact permissions for both documented variants | Reads files only; connects to nothing |
| `scripts/tests/test-dev-guard.sh` | Marker, guard and builder tests (M1–M8, N1–N4, G1–G8, B1–B5) on two throwaway local stacks | Local only |
| `scripts/tests/test-restore-verify.sh` | Restore-verifier tests: one good backup and 8 that must FAIL | Local only |

---

## 1. Review of commit `8e11f17` (unchanged since revision 1)

`8e11f17` changed 4 files compared with `e69e8d7`:
- **The migration (+5 lines):** `revoke all on sequence public.admin_role_events_id_seq from anon, authenticated, service_role;`
- **`PHASE2_REVIEW.md`:** the privilege notes, step 4a and checklist row 16a.
- **New, read-only:** `phase2_backfill_preview.sql` and `phase2_postmigration_verification.sql`.

This revision doesn't change the migration, the tests or the rollback. Full diff:

```bash
git diff e69e8d7 8e11f17
```

---

## 2. How the development guard establishes project identity

SQL inside a database can't see the project reference in the dashboard URL. So identity is
established in two steps, and every check fails closed.

**At marking (Stage B, once).** You open the SQL Editor from the dashboard of the project whose URL
shows the dev reference, and paste the file that `build-dev-sql.sh mark <ref>` generated for that
reference.

The marker script refuses, changing nothing, if any of these is true:
- the reference is malformed or is production's;
- the database isn't `postgres`, or the executing role (`current_user`) isn't `postgres`;
- `pg_control_system()` can't be read;
- the project already has users, or any object in `public` (production has both);
- a marker already exists.

Otherwise it stores, in a private schema `clh_env` that the API doesn't expose:
- the reference you verified;
- the database cluster's **system identifier**, a 64-bit value PostgreSQL generates when the cluster
  is created. SQL can't set it, and a dump or restore doesn't carry it.

It then revokes all access from `PUBLIC`, `anon`, `authenticated` and `service_role`.
- **Still before COMMIT**, it checks the *effective* privileges of those three roles on the schema,
  the table and its columns, including privileges inherited through role membership.
- If any remain, it raises an error and the whole transaction rolls back, so no marker exists.
- Only after COMMIT does it print a read-only report repeating those results.

**At every run (every later stage).** The generated file is `begin;` → guard → script → `commit;`.
The guard raises an error, and so nothing commits, unless **all** of these hold:

| # | Check | Defends against |
|---|---|---|
| 1 | The reference typed for this run is 20 lowercase letters and isn't `mxnwudtbfzytphxkcsvv` | Running a production-targeted file |
| 2 | `clh_env.environment_marker` exists with exactly one row | Production, or any unmarked project |
| 3 | The row says `development`, and its `project_ref` equals the reference typed for this run | Pasting a file built for one project into another marked one |
| 4 | The live system identifier equals the recorded one | A marker copied or restored into another database |
| 5 | The system identifier can be read at all | Permission or platform changes, which fail closed |

**Remaining limits, stated plainly:**
- The guard trusts that the marker was created in the right project. That's why marking has its own
  approval and refuses any project that has users or tables.
- A database owner could deliberately forge a marker. The guard prevents accidents, not deliberate
  sabotage.
- If Supabase rebuilds the cluster (for example a restore or a major upgrade), the identifier
  changes and the guard stops everything until a separately reviewed re-marking.
- Whether `pg_control_system()` can be read on hosted Supabase is proven only in the local image;
  Stage B proves it on the dev project. If it can't be read, the marker isn't created and we stop.

---

## 3. Development stages (each needs its own approval)

**Before every SQL Editor run:**
- Check that the dashboard URL shows the dev reference.
- Generate the file with `scripts/build-dev-sql.sh`.
- Paste the **whole** file and run it **once**.

**Stop at the first unexpected error, FAIL or difference**, and report it.

### Stage A: create the development project [APPROVAL A]

| # | Step |
|---|---|
| A1 | Supabase dashboard → New project. Name `claude-learning-hub-dev`, the same region as production, Free plan. |
| A2 | Generate a **new** database password and store it in your password manager as "claude-learning-hub-dev DB". Never reuse production's, and never paste it into chat. |
| A3 | Record any security options offered at creation (for example the Data API or automatic exposure of new tables). Keep the Data API on. |
| A4 | Note the reference from the URL (`/project/<ref>`). It must be 20 lowercase letters and **not** `mxnwudtbfzytphxkcsvv`. Record it in your password manager as "DEV". |
| A5 | Settings → Infrastructure: note the Postgres major version. |
| A6 | **Don't** sign anyone up, create tables or change anything else yet. Stage B requires an empty project. |

**Report to me:** the dev reference and the Postgres version. That's all; no keys.

### Stage B: development marker [APPROVAL B, given after reviewing the generated file]

**Reviewed inputs (fixed for Stage B):**

| Item | Value |
|---|---|
| Development project reference | `efvgqmkjscwwmosathan` |
| Approved build commit (implementation) | `a975ddfdf5317cfab3f7e55170a9a647bee97280` |
| `mark-efvgqmkjscwwmosathan.sql` SHA-256 | `ec1dcec7fd04c5cb61ecb9e79a7158aa95a8828ece3e0810cb7ca45451c24ae9` |
| `check-efvgqmkjscwwmosathan.sql` SHA-256 | `2f629429a41a6650c4bc0c0e999235a73679d3b07b22ec3d8e3b2e3728a968ba` |

**Build from the approved commit, not from a later one.**
- The first line of each generated file names the commit it was built from.
- Building at a later commit, even a documentation-only one, changes that line and therefore the
  SHA-256, and the file will no longer match the reviewed hash.
- Building with uncommitted changes under `supabase/` or in the builder adds `+uncommitted` to that
  line. That file won't match either.

**Sequence: do every step in order; stop at the first mismatch.**

| # | Step | Expected |
|---|---|---|
| B0 | **Build** both files from the approved commit, in a clean, detached checkout (commands below). The builder never overwrites an existing file (exit 5); if `dev-run/` already holds one, use a fresh checkout instead of deleting a reviewed file | `Wrote …/mark-efvgqmkjscwwmosathan.sql` and `Wrote …/check-efvgqmkjscwwmosathan.sql` |
| B1 | **Verify the SHA-256** of both files against the reviewed values in the table above | Both match exactly. **Any difference: stop**, don't run anything, and report it |
| B2 | **Review the generated SQL and confirm the reference.** Line 1 of each file must read `… for DEVELOPMENT project efvgqmkjscwwmosathan (sources: commit a975ddfdf531).` In the mark file, `efvgqmkjscwwmosathan` appears on exactly 2 header comment lines and on 1 code line (`v_expected_ref   constant text := 'efvgqmkjscwwmosathan';`). Open the dev project in the dashboard: its URL must show `/project/efvgqmkjscwwmosathan`, and it must **not** be `mxnwudtbfzytphxkcsvv` | All match. **Any difference: stop** |
| B3 | **Execute only the hash-matched mark file.** Open the SQL Editor from that dev dashboard. Copy the **entire** content of the file verified in B1 (no edits, no partial selection) and run it once | **Before COMMIT** the file refuses (nothing created) unless the role is `postgres` and the project is empty. It then creates the marker, revokes API access and checks effective permissions; if `anon`, `authenticated` or `service_role` can still reach the schema, table or a column, it raises an error and the **whole transaction rolls back** (no marker). On success: `NOTICE: API-role permission check passed`, then **after COMMIT** one read-only row: `development marker created`, your reference, a cluster identifier, `marked_by` = `postgres`, `server_version`, `schema_api_access` = **false**, `table_api_access` = **false** |
| B4 | **Execute only the hash-matched check file**, the same way. It changes nothing (it ends in ROLLBACK) | `GUARD PASSED: development project efvgqmkjscwwmosathan, database cluster …` |

Commands for B0 and B1: **one** command, run from the top folder of your clone of the repository.
It only reads the repository and writes local files; it contacts no database. Each step runs only if
the previous one succeeded, and the working folder is kept from `cd` to `sha256sum`:

```bash
git fetch origin claude/beautiful-hypatia-d5zt76 \
  && git worktree add --detach ../clh-stage-b a975ddfdf5317cfab3f7e55170a9a647bee97280 \
  && cd ../clh-stage-b \
  && scripts/build-dev-sql.sh mark efvgqmkjscwwmosathan \
  && scripts/build-dev-sql.sh check efvgqmkjscwwmosathan \
  && sha256sum dev-run/mark-efvgqmkjscwwmosathan.sql dev-run/check-efvgqmkjscwwmosathan.sql
```

- **If `git worktree add` fails** because `../clh-stage-b` already exists, the command stops there.
  Use a new folder name instead of deleting the old one.
- **To re-check the hashes later**, for example just before pasting in B3/B4, run from the same top
  folder:

```bash
cd ../clh-stage-b && sha256sum dev-run/mark-efvgqmkjscwwmosathan.sql dev-run/check-efvgqmkjscwwmosathan.sql
```

If you use the files shared in the review instead of building them, B1 and B2 still apply to them
unchanged: verify their SHA-256 before running anything.

Report back the B3 row, with the cluster identifier, and the B4 notice. Neither contains a secret.
**Stop** if B3 raises any error (for example the role check or the API-role permission check), if it
shows `true` in either access column, or if it returns anything other than one row. An error means
nothing was committed; report the message as shown. Don't run B4 if B3 didn't succeed.

If B3 says it can't read the cluster identifier, **stop**: the guard can't work on hosted Supabase,
and we'll redesign.

### Stage C: initial schema [APPROVAL C, given after reviewing the package]

**Reviewed inputs (fixed for Stage C):**

| Item | Value |
|---|---|
| Development project reference | `efvgqmkjscwwmosathan` |
| Build commit (revision 5, pending review) | `d6fc38525112fdbedcdc6b7f0199494c54c8eb2c` |
| `initial-schema-efvgqmkjscwwmosathan.sql` SHA-256 | `5b9e0b40fff8082db5017c81900581835db996e16a9d5a5584ae63f1548f07f8` |
| `initial-schema-down-efvgqmkjscwwmosathan.sql` SHA-256 (rollback; built now, run only if needed) | `0df4ddbec751a2195b08628ad54d2267fe7eb8413b3f054effc6982664575b47` (body identical to the `5fd5322` file; only line 1 names the new commit) |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` SHA-256 (included in the file above) | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` |
| `scripts/check-stage-c-snapshots.py` SHA-256 (commit `d6fc385`) | `6a2f69d40914f52c45a62cc06646afbfaf778b16f5ee0930748022dc77279a26` |
| Superseded (do not run) | commit `5fd5322`: `8436903…92ee9a` (no restriction step) and `e6ba6a2…e3b0b8` |
| `supabase/reports/environment_snapshot.sql` for C1 and C3 (read-only; **use the file at commit `b7b3d75` or later**, not the C0 worktree's older copy) SHA-256 | `e19aa1043cf4ba65879530c4ac75745958c6b7e3b87fdd6b22967383f8d7dbe7` |

**What the file contains.** It is exactly:
- `begin;`;
- the Stage B guard (unchanged; reference `efvgqmkjscwwmosathan`);
- `supabase/migrations/202612100001_initial_schema.sql`, byte for byte;
- `supabase/dev/02_restrict_initial_schema_privileges.sql`, byte for byte: revoke everything from
  `anon` and `authenticated` on the 8 tables, re-grant exactly the migration's explicit grants, and
  raise an exception (rolling back the whole file) if anything else remains. Expected notice:
  `TABLE PRIVILEGES RESTRICTED: …` (the SQL Editor may not show it);
- `commit;`.

The migration has no `if not exists` on its tables or types, so a second run fails and changes
nothing.

**Sequence: do every step in order; stop at the first mismatch.**

| # | Step | Expected |
|---|---|---|
| C0 | **Build and verify** both files from the approved commit: one command, below | Both SHA-256 values match the table above. **Any difference: stop** |
| C0r | **Review** the generated file. Line 1 must end `(sources: commit d6fc38525112).`; `v_expected_ref` must be `'efvgqmkjscwwmosathan'`. The dashboard URL must show `/project/efvgqmkjscwwmosathan` | All match |
| C1 | **Before:** run `supabase/reports/environment_snapshot.sql` (read-only) and export CSV as "dev before initial schema". Then run `set search_path = '';` followed by `supabase/reports/schema_comparison.sql` in one query, and export CSV as "dev schema before initial schema" | See "C1 expected" below. **Stop** if a required value differs |
| C2 | **Apply:** paste the whole hash-matched `initial-schema-…sql` file into the SQL Editor and run it once | `Success. No rows returned`, no error. Any error means the transaction rolled back and nothing was created: send the message |
| C3 | **After:** the same two read-only reports, exported as "dev after initial schema" and "dev schema after initial schema" | See "C3 expected" below |

Command for C0, run from the top folder of your clone. It only reads the repository and writes local
files:

```bash
git fetch origin claude/beautiful-hypatia-d5zt76 \
  && git worktree add --detach ../clh-stage-c2 d6fc38525112fdbedcdc6b7f0199494c54c8eb2c \
  && cd ../clh-stage-c2 \
  && scripts/build-dev-sql.sh initial-schema efvgqmkjscwwmosathan \
  && scripts/build-dev-sql.sh initial-schema-down efvgqmkjscwwmosathan \
  && sha256sum dev-run/initial-schema-efvgqmkjscwwmosathan.sql dev-run/initial-schema-down-efvgqmkjscwwmosathan.sql
```

To re-check the hashes later, run this from the same top folder:

```bash
cd ../clh-stage-c2 && sha256sum dev-run/initial-schema-efvgqmkjscwwmosathan.sql dev-run/initial-schema-down-efvgqmkjscwwmosathan.sql
```

**C1 expected (environment snapshot rows):**

| Row | Required value | Stop if different? |
|---|---|---|
| `current_user` | `postgres` | Yes |
| `development_marker` (row 20) | exactly `environment=development; project_ref=efvgqmkjscwwmosathan; cluster_system_identifier matches this database` | Yes. Any other text says what is wrong: `no clh_env schema`, `marker schema clh_env not usable by …`, `clh_env schema without marker table`, `marker rows: N (expected exactly 1)`, another `project_ref` or `environment`, `DOES NOT MATCH this database`, or `… not readable by …` |
| `is_development_marker_present` (row 4) | `true`. True only when row 20 is exactly the text above | Yes |
| `phase2_applied` | `false` | Yes |
| `extensions` | Must include `pgcrypto … in extensions`. The rest is informational: hosted has more extensions than the local image | **Yes, if pgcrypto is missing or not in `extensions`.** The migration's `create extension if not exists pgcrypto` would otherwise install it in `public` |
| `public_tables`, `public_columns`, `public_columns_fingerprint` | empty | Yes |
| `triggers_on_auth_users`, `public_functions`, `policies` | `none` | Yes |
| `rls_disabled_tables`, `browser_role_table_grants`, `function_execute_grants …` | `none` | Yes |
| `counts_auth.users`, `counts_auth.identities`, `counts_auth.sessions`, `counts_auth.mfa_factors` | `0` | Yes |
| `counts_public.*` | `table not present` | Yes |
| `auth_users_columns_used_by_app` | `deleted_at, email, email_confirmed_at, id, raw_user_meta_data` | Yes: `handle_new_user()` reads `raw_user_meta_data` |
| `server_version` | `17.12` | No (record it) |
| `default_privileges_in_public` | One of three documented variants for role `postgres` (anon/authenticated entries): `supabase-defaults` (tables `arwdDxtm`, functions `X`), `explicit-only` (none), `dxtm-defaults` (tables `Dxtm`, no functions; **observed on this project**). A known variant is not "safe": it only fixes which function grants C3 shows | **Yes, if it is none of the three** |
| `cli_migration_history`, `storage_buckets`, `counts_storage.*` | Record them (hosted has a Storage schema; the local stack had none) | No |

**C3 expected (environment snapshot rows):**

| Row | Required value |
|---|---|
| `development_marker` | the same text as in C1 |
| `is_development_marker_present` / `phase2_applied` | `true` / `false` |
| `public_tables` | `certificates, courses, lesson_progress, lessons, modules, profiles, quiz_attempts, user_roles` |
| `public_columns_fingerprint` | `81ee7a17a76a7263fa911120a32ab1ae`. It covers all 54 columns with their types and NOT NULL; locally identical on both images |
| `triggers_on_auth_users` | `on_auth_user_created -> handle_new_user` |
| `public_functions` | `current_user_is_admin(); handle_new_user(); set_updated_at()` |
| `policies` | 19 entries, exactly as listed in `BACKUP_RESTORE_EVIDENCE.md` section 9 |
| `rls_disabled_tables` | `none` |
| `counts_auth.*`, `counts_public.*` (the 8 tables) | `0`. The other `counts_public.*` stay `table not present` |
| `browser_role_table_grants` | **In every variant, exactly the migration's 11 explicit entries** (15 privileges): `certificates authenticated SELECT; courses anon SELECT; courses authenticated SELECT; lesson_progress authenticated INSERT,SELECT,UPDATE; lessons anon SELECT; lessons authenticated SELECT; modules anon SELECT; modules authenticated SELECT; profiles authenticated SELECT,UPDATE; quiz_attempts authenticated INSERT,SELECT; user_roles authenticated SELECT`. **Stop** on any `TRUNCATE`, `REFERENCES`, `TRIGGER`, `MAINTAIN` or other extra entry |
| `function_execute_grants …` | `dxtm-defaults` and `explicit-only`: `current_user_is_admin anon,authenticated; handle_new_user PUBLIC; set_updated_at PUBLIC`. `supabase-defaults`: `current_user_is_admin anon,authenticated; handle_new_user PUBLIC,anon,authenticated; set_updated_at PUBLIC,anon,authenticated` |

**Optional automatic check of C1 and C3** (read-only; it reads the exported CSV files on your computer
and connects to nothing). This adds to the stop conditions above; it doesn't replace them:

```bash
python3 scripts/check-stage-c-snapshots.py c1 "dev before initial schema.csv"
```

```bash
python3 scripts/check-stage-c-snapshots.py c3 "dev before initial schema.csv" "dev after initial schema.csv"
```

- Every row of the snapshot must be in the export: the checker fails with `missing row: …` if any
  row is absent, for example if only part of the result grid was exported.
- The first command must end `C1 OK (pgcrypto in extensions; default privileges: …)`. For this
  project expect `dxtm-defaults` followed by a `NOTE:` line saying C2 is safe only with the file that
  ends with the restriction step.
- The second must end `C3 OK (permissions: variant …)` with the same variant.
- Any `FAIL:` line is a stop.

**C3 schema report.** Optionally compare it with the C1 schema report:

```bash
scripts/compare-schema-reports.sh "dev schema before initial schema.csv" "dev schema after initial schema.csv"
```

Every DIFF line must be `only in B`, i.e. an object that is new after Stage C. Locally there were
146 such lines and no changed or removed object.

**Between Stage C and Stage D:**
- With the revision 5 file, `anon` and `authenticated` hold only the migration's explicit grants on
  the 8 tables from the moment Stage C commits; default privileges add nothing (evidence 9.9).
- Remaining by design until Phase 2: `authenticated` has table-level UPDATE on `profiles` and
  `lesson_progress` (the migration's own grants, limited by RLS). In PostgreSQL table-level UPDATE
  also allows `LOCK TABLE`; that is not reachable through the REST API. Phase 2 section 7 replaces
  these grants.
- The project's default privileges are **not** changed, so any other table created by `postgres`
  in `public` would still receive `Dxtm` for `anon`/`authenticated`. Phase 2 section 7 covers its own
  tables explicitly.
- **Keep the gap short. Don't sign up users or add content between C and D.** The development
  project's API keys aren't used by the live site.

**C-rollback (only if Stage C must be undone, and only with its own approval):**
- **Use the hash-matched `initial-schema-down-…sql`** (SHA-256 above). It is `begin; guard; …;
  commit;` like every other file.
- **It refuses, changing nothing, unless all of these hold:**
  - `auth.users` is empty;
  - `public` holds exactly the 8 tables and 3 functions;
  - every table is empty.
- **It drops,** without CASCADE: the `auth.users` trigger, the 8 tables (with their policies,
  indexes and grants), the 3 functions and the 2 types. It then checks that `public` is empty.
- **The SQL Editor will warn about a destructive operation.** Confirm only when running this file.
- **Expected:** `Success. No rows returned`. Afterwards the C1 snapshot and C1 schema report must
  come out the same as before Stage C, apart from the timestamp (proved locally: 0 DIFF).
- **Limitations:**
  - It is for an empty development schema only. It is not a data recovery tool, and it isn't used in
    production.
  - After Phase 2 it refuses (extra tables). Roll back Phase 2 first (Stage F's file).
  - It doesn't remove `pgcrypto` (installed by Supabase before Stage C) or the Stage B marker.
  - If it refuses for an unexpected reason, the fallback for development is to delete and recreate
    the dev project. That means repeating Stages A and B, with a new reference and a new marker.

### Stage D: Phase 2 migration [APPROVAL D]

> **Superseded (2026-12-12):** follow `supabase/review/STAGE_D_APPROVAL_CHECKLIST.md` v2 and build with
> `build-dev-sql.sh stage-d <ref> --opt1=… --opt2=…`. The steps below are kept as the original plan.

| # | Step | Expected |
|---|---|---|
| D1 | `phase2_preflight_report.sql` (read-only) | No users or progress; excess default grants shown |
| D2 | `phase2_postmigration_verification.sql` (read-only) | `OVERALL = FAIL`, listing the excess grants. This proves the query sees the real defaults |
| D3 | `build-dev-sql.sh phase2 <dev-ref>`; run it | `GUARD PASSED`; `Phase 2:` notices with 0 changed rows |
| D4 | Verification query again | `OVERALL = PASS` (22 checks) |
| D5 | `build-dev-sql.sh tests <dev-ref>`; run it. The suite runs inside one transaction and ends in ROLLBACK | `GUARD PASSED`; 97 PASS; `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)` |
| D6 | Snapshot: `counts_auth.users` = 0 | The suite left nothing behind |

### Stage E: development admin and API validation [APPROVAL E; the only admin change, and in dev only]

| # | Step | Expected |
|---|---|---|
| E1 | Auth settings in **dev**: Site URL and Redirect URLs `http://localhost:5173` and `http://localhost:5173/**`; Email provider with Confirm email on | Saved |
| E2 | Local website against dev: `.env.development.local` holds the **dev** URL and publishable/anon key; run `npm run dev` | Requests go to `<dev-ref>.supabase.co` |
| E3 | Sign up `jaykaransingh9388@gmail.com` in dev and verify the email; then `select public.bootstrap_admin('<dev uuid>');` | Admin only after bootstrap |
| E4 | Verification query | `OVERALL = PASS`; check 16 shows the dev admin |
| E5 | `PHASE2_REVIEW.md` §10.3, V6–V20, with dev keys in your own terminal | PASS or FAIL recorded for each |

### Stage F: rollback rehearsal [APPROVAL F]

| # | Step | Expected |
|---|---|---|
| F1 | Snapshot | Saved |
| F2 | `build-dev-sql.sh rollback <dev-ref>`; run it | `GUARD PASSED`; rollback self-check passed |
| F3 | `schema_comparison.sql`, then `scripts/compare-schema-reports.sh <C3 report> <F3 report>` | `0 DIFF`. Users and profiles kept; the dev admin's allowlist entry is gone |

### Stage G: re-apply Phase 2 after the rollback [APPROVAL G]

Run D3–D6 again. Then re-allowlist the dev admin with `bootstrap_admin`, and run the verification
query: `OVERALL = PASS`.

### Stage H (optional): backup rehearsal on development [APPROVAL H]

This practises the backup on dev's test data only. It never touches production.

| # | Step | Expected |
|---|---|---|
| H1 | `scripts/supabase-backup.sh --method cli --label dev --ref <dev-ref>`, with the dev **session-pooler** string | Shows the reference it identified; you retype it; `STATUS: WRITTEN - NOT YET VERIFIED` |
| H2 | Fresh local stack: `supabase stop --no-backup && supabase start` (its `major_version` must match dev's) | Empty local database |
| H3 | `scripts/supabase-restore-verify.sh backups/dev-<time> --auth-url http://127.0.0.1:54321/auth/v1 --login-email <a dev test account> --signup-test` (set `CLH_LOCAL_ANON_KEY` to the local stack's anon key) | `RESULT: VERIFIED`, or `DATABASE VERIFIED - STORAGE FILES NOT VERIFIED` if dev has Storage objects |

**Exit criteria for development:** B3, B4, D4, D5, E4, E5, F3, G (and H if done) pass.

---

## 4. Backup and recovery

### 4.1 What the tools prove (and what they don't)

| Category | How it's established | Locally tested (evidence §1–§6) | Still unproven |
|---|---|---|---|
| **Backup file integrity** | SHA-256 of every file. CLI data files must end with pg_dump's completion marker and the CLI's `RESET ALL;`. The pg_dump archive must be readable, with a data entry for every non-empty table | Truncation is caught even when the checksums were regenerated to match | — |
| **Successful local restore** | Everything restored in **one transaction** into an empty local Supabase database | Both methods. The first pg_dump attempt failed safely and rolled back; fixed (§1.4 of the evidence) | Restoring into a **new hosted** project (recovery R-C) |
| **Auth users and identities** | Row count **and checksum** of every `auth.*` table, compared with the source manifest; account rules A1–A7 (every user has a profile and a role row, no orphans, at most one admin, admin role matches the allowlist), failing even if the source broke them; **sign-in with the original password** through the Auth server after restore | 26 Auth tables identical; restored users sign in; a wrong password is rejected | The hosted Auth version may differ from the local stack's |
| **Storage files** | Not in any database backup. Object metadata (`storage.objects`) is restored and checked | Metadata only. **Files not tested:** the Storage image couldn't be downloaded here | The whole file path. The app doesn't use Storage, which the snapshot confirms (§4.4) |
| **Application after restore** | Schema report identical to the source; Phase 2 verification `PASS`; a new sign-up gets its profile and role | Both methods | Website and REST API against a restored stack (§4.6, manual) |

A backup counts as **verified only when `supabase-restore-verify.sh` reports `RESULT: VERIFIED`**
(or `DATABASE VERIFIED - STORAGE FILES NOT VERIFIED`, plus the separate Storage step). The backup
script itself only ever reports `WRITTEN - NOT YET VERIFIED`.

### 4.2 Why the CLI dump alone isn't enough (found by testing)

1. **`supabase db dump` (schema) leaves out the `auth` and `storage` schemas entirely, including our
   triggers on `auth.users`.** `--dry-run` shows `--exclude-schema "…|auth|…|storage|…"`.
   - *Effect if restored alone:* new sign-ups get no profile or role.
   - *Fix:* `auth_storage_customizations.sql` is exported and replayed.
2. **The CLI data dump includes `auth` only implicitly** (`--schema "*"`).
   - *Fix:* three explicit dumps, `--schema public`, `--schema auth` and `--schema storage`. A manifest
     check fails the backup if any table outside these three schemas holds data.
3. **Restoring into a Supabase project re-opens privileges.**
   - *Cause:* a new project's default privileges grant everything on new objects to `anon`,
     `authenticated` and `service_role`, and `pg_dump` records only the differences from PostgreSQL's
     built-in defaults.
   - *Tested result:* a restore made only from the CLI files restored every row correctly, but
     **failed 8 Phase 2 checks** (TRUNCATE and EXECUTE for browser roles came back).
   - *Fix:* `public_privileges.sql` (the exact source privileges) is replayed last.

### 4.3 Backup procedure (Stage P1 only, never during development)

Run this on your own computer.

1. **Tools:**
   - **CLI method:** Supabase CLI ≥ 3.0 (tested with 3.6.0), Docker running, `psql`.
   - **pg_dump method:** `pg_dump`, `pg_restore` and `psql` with a major version at least production's.
   - **Both:** `sha256sum` and `python3`.
2. **Connection string:** Dashboard → Connect → **Session pooler** (port 5432).
3. **Run one of:**
   ```bash
   scripts/supabase-backup.sh --method cli --label production --ref mxnwudtbfzytphxkcsvv
   ```
   ```bash
   scripts/supabase-backup.sh --method pgdump --label production --ref mxnwudtbfzytphxkcsvv
   ```
4. **Reference check.** The script reads the reference **from the connection string itself**: the
   `postgres.<ref>` username for the session pooler, or `db.<ref>.supabase.co` for a direct connection.
   - It rejects any other form (port 6543, IP addresses, look-alike domains, query-string overrides,
     anything that isn't exactly 20 lowercase letters).
   - It **shows the reference it found**, stops unless that equals `--ref`, then asks you to type it
     again exactly.
5. **Read-only by design.** Every `psql` query runs with `default_transaction_read_only=on` and
   `row_security=off`, so rows hidden by RLS make it fail rather than miss them. `pg_dump` only reads.
6. **`STATUS: UNSTABLE`** means data changed during the backup. Even a single sign-in does this,
   because it updates `auth.users`. Run it again at a quiet time.
7. **Verify** with `scripts/supabase-restore-verify.sh` (§4.5). Then store the folder **encrypted**.

### 4.4 Storage files (only if production has Storage objects)

The snapshot rows `storage_buckets` and `counts_storage.objects` show whether there's anything to
back up. If `counts_storage.objects` is 0, mark Storage as "not applicable".

Otherwise (untested here), use one of:
- Dashboard → Storage → bucket → download;
- `supabase storage cp -r ss:///<bucket> ./storage-backup/<bucket> --remote=<ref> --experimental`.
  This needs `supabase login`, whose token reaches **all** your projects.
- an S3-compatible client with the project's Storage S3 keys.

To restore and verify: upload into the local stack (`supabase storage cp -r ./storage-backup/<bucket> ss:///<bucket> --experimental`),
then compare the file count and per-file SHA-256 against the download.

Bucket settings and Storage policies are recorded from the dashboard. Policies are also in
`auth_storage_customizations.sql`.

### 4.5 Restore procedures (tested locally for both methods)

`scripts/supabase-restore-verify.sh <backup-dir> [--target-url …] [--auth-url …] [--login-email …] [--signup-test]`
performs these steps and **refuses any target other than a fresh database on 127.0.0.1 or localhost** (`scripts/sql/restore_target_preflight.sql` lists any leftover data, objects, schemas, triggers, policies or roles, and nothing is restored).

**CLI method.** One transaction, in this order:
1. `roles.sql`
2. `schema.sql`
3. `auth_data.sql`
4. `storage_data.sql`
5. `public_data.sql`
6. `auth_storage_customizations.sql`
7. `public_privileges.sql`

Equivalent manual command:

```bash
psql "<local url>" --single-transaction -v ON_ERROR_STOP=1 -f roles.sql -f schema.sql -f auth_data.sql -f storage_data.sql -f public_data.sql -f auth_storage_customizations.sql -f public_privileges.sql
```

**pg_dump method.**
1. Convert the archive: `pg_restore --schema=public -f public.sql backup.dump`, and
   `pg_restore --data-only --schema=auth --schema=storage -f platform_data.sql backup.dump`.
2. Comment out `ALTER DEFAULT PRIVILEGES FOR ROLE supabase_*` lines and `\restrict` lines. These are
   the same two adjustments the CLI makes.
3. In one transaction: `SET session_replication_role = replica`, `platform_data.sql`, `public.sql`,
   `RESET session_replication_role`, `auth_storage_customizations.sql`, `public_privileges.sql`.

**Requirements for the local target:**
- the same Postgres major version as the source (for example, PG17 has a `MAINTAIN` privilege that
  PG15 doesn't);
- empty (`supabase stop --no-backup && supabase start`).

**Recovery into a new hosted project (R-C)** uses the same files and order, pointed at the new
project.
- That is a production-recovery action. It is **not tested**, needs its own approval, and the
  restore script deliberately refuses non-local targets. It would be run by hand with the command
  above.
- Afterwards, re-apply the Auth settings (§4.7) and Storage files, run the verification query and the
  schema comparison, then (**[APPROVAL]**) change the Netlify `VITE_` variables and redeploy.
- Users keep their passwords, but all sessions end.

### 4.6 Application check against a restored local stack (manual)

1. Point `.env.development.local` at the local stack (`http://127.0.0.1:54321` and its anon key) and
   run `npm run dev`.
2. Sign in with your own account; you should see your profile and progress.
3. An admin should see the Admin page.

### 4.7 Not covered by any database backup

Record these from the dashboard, by reading only:
- Auth settings: Site URL and Redirect URLs, providers, confirm-email and secure-email-change
  settings, email templates, SMTP (its password stays in your password manager), rate limits and
  session or JWT settings;
- API settings and exposed schemas.

API keys and JWT secrets are never copied: a restored project gets new ones.

---

## 5. Can Phase 2 be applied to a fresh development project?

**Yes, after the initial schema; it doesn't depend on any existing data.**
- **Local evidence:** on the official Supabase Postgres 17 image with the real Auth schema, running as
  the non-superuser `postgres` role, both migrations applied, the verification query passed, the
  suite passed 97/97, and rollback then re-apply passed (evidence §3).
- **Remaining assumption:** hosted Supabase behaves like the image. Stages B–D prove it.
- A fresh project proves the migration against the **repository's** schema. Production may differ;
  the live `main` frontend reads `profiles.full_name`, which the repository's schema doesn't have.
  Stage P2 compares them.

---

## 6. Production stages (separate approvals; not needed for development)

| Stage | What | Touches production? |
|---|---|---|
| **P1: production backup** [APPROVAL P1] | §4.3 (read-only); verify locally (§4.5); Storage inventory (§4.4); Auth settings record (§4.7) | Read-only connection |
| **P2: production comparison** [APPROVAL P2] | `compare-schema-reports.sh <P1 backup>/schema_report.tsv <dev C3 report>`. It uses the report already inside the P1 backup, so it needs **no** further production access. Differences get explained and decided on | No |
| **P3: production migration** [APPROVAL P3] | A separate plan, written after Stages A–H and P1–P2 succeed | Yes |

---

## 7. Manual steps, risks and assumptions

**Manual steps:** everything in Stages A–H and P1–P3. I prepare files and review results that you
paste. Paste results only, never keys, passwords or personal data.

| # | Risk or assumption | Mitigation |
|---|---|---|
| R1 | Running a script in the wrong project | The guard (§2) inside the same transaction; files generated per reference; production reference denied |
| R2 | `pg_control_system()` isn't readable on hosted Supabase | Stage B fails closed without creating anything; redesign if so |
| R3 | The hosted Postgres or Auth version differs from the tested images (Postgres 17.12.0.006, Auth v2.199.0) | A–D run on the real project; local restore stacks must match the source's major version |
| R4 | Production schema differs from the repository | P2 comparison before P3 |
| R5 | Free plan: no platform backups | P1 before any production change; consider Pro before go-live |
| R6 | The CLI's account token reaches all projects | The backup uses a connection string, not a login. `storage cp --remote` needs a login, so use it only for P1 if needed |
| R7 | `STATUS: UNSTABLE` on a busy production | Run at a quiet time; it is a safe failure |
| R8 | Storage file backup is untested | The app doesn't use Storage; the snapshot confirms this before P1 |
| R9 | REST API (PostgREST), Storage API, Realtime and gateway not tested locally (their images were blocked by this sandbox's network) | Stage E V-steps test the REST API on dev; H3 uses `supabase start` on your machine |
| R10 | The backup files contain password hashes and emails | Owner-only file permissions, encrypted storage, `backups/` git-ignored, never uploaded |
| R11 | Supabase reference format (20 lowercase letters) | An assumption; anything else is rejected (fail closed) |
| R12 | A forged marker | Out of scope: the guard prevents accidents, not deliberate tampering by a database owner |
