# Stage C final audit (initial schema on the development project)

> **Version 2, 2026-12-12 (v1: commit `76f5623`). Review document. Nothing in it was executed.**
> v2 changes: evidence is now split into four categories (section 8); no hosted step, and in
> particular no C3 query, is requested again; the Stage D pre-flight now re-asserts the exact C3 state
> inside its own transaction (section 9).
> - Development project: `efvgqmkjscwwmosathan`. Production `mxnwudtbfzytphxkcsvv` was never touched.
> - Branch `claude/beautiful-hypatia-d5zt76`; audited at commit `2eaeb9b`.
> - Every hosted step was run by the project owner, who reported the result. This review never
>   connected to Supabase.
> - "Seen" means the auditor saw the artifact itself: a file, a screenshot or full output.
>   "Reported" means only a summary was received.

## 1. Verdict

**Stage C: PASS WITH OBSERVATIONS, not yet formally closed.**
- Everything up to and including C2 is evidenced.
- The C3 results were reported as passing. The auditor has not seen the C3 checker output, the C3
  snapshot export or the C3 schema-comparison output, and none of them is archived in the
  repository.
- The C3 results **were reviewed independently** (by the owner's ChatGPT review) but are **not
  available to this auditor** and **not archived** in the repository (section 8).
- Status stays **PASS WITH OBSERVATIONS** until the C3 files the owner already has are archived and
  reconciled with section 5. **No hosted step, and no C3 query, needs to be run again.**

## 2. Artifacts audited (latest commit and SHA-256)

| Artifact | Path | Last changed in | SHA-256 |
|---|---|---|---|
| Initial schema migration | `supabase/migrations/202612100001_initial_schema.sql` | `0dd3b1e` (unchanged since Stage B approval `a975ddf`) | in the C2 file below |
| Development guard | `supabase/dev/01_assert_development_project.sql` | `6fe3040` (unchanged since `a975ddf`) | in the C2 file below |
| C2 restriction step | `supabase/dev/02_restrict_initial_schema_privileges.sql` | `d6fc385` | `e04e56ab840e3bd3f466f55b1ea2a9a340710bd9f2cffa7eb65ebce882c333ea` |
| Builder | `scripts/build-dev-sql.sh` | `d6fc385` | `2cb44344b3ce06d2d928dcf19368f61cdf3a2d349be642d3fc0812b2ada41b8a` |
| Generated C2 file (executed) | `dev-run/initial-schema-efvgqmkjscwwmosathan.sql` (git-ignored; rebuilt from `d6fc385`) | `d6fc385` | `5b9e0b40fff8082db5017c81900581835db996e16a9d5a5584ae63f1548f07f8` |
| Generated rollback (not executed) | `dev-run/initial-schema-down-efvgqmkjscwwmosathan.sql` | `d6fc385` | `0df4ddbec751a2195b08628ad54d2267fe7eb8413b3f054effc6982664575b47` |
| Rollback source | `supabase/rollback/202612100001_initial_schema_down.sql` | `5fd5322` | in the rollback file above |
| Environment snapshot (C1/C3) | `supabase/reports/environment_snapshot.sql` | `b7b3d75` | `e19aa1043cf4ba65879530c4ac75745958c6b7e3b87fdd6b22967383f8d7dbe7` |
| Schema comparison (C1/C3) | `supabase/reports/schema_comparison.sql` | unchanged in Stage C | n/a |
| Snapshot checker | `scripts/check-stage-c-snapshots.py` | `d6fc385` | `6a2f69d40914f52c45a62cc06646afbfaf778b16f5ee0930748022dc77279a26` |
| Local Stage C tests | `scripts/tests/test-stage-c.sh` | `d6fc385` | 63 cases |
| Evidence | `supabase/BACKUP_RESTORE_EVIDENCE.md` sections 9–9.10 | `2eaeb9b` | n/a |

The C2 file was rebuilt from its sources at `d6fc385` and compared byte for byte. It is exactly:
- header;
- `begin;`;
- guard, with the reference substituted;
- the migration;
- the restriction step;
- `commit;`.

## 3. Checkpoints

| # | Checkpoint | Status | Evidence |
|---|---|---|---|
| C0 (first) | Build from `5fd5322`, hashes `8436903…` / `e6ba6a2…` | PASS, **superseded** (no restriction step; must not be run) | Evidence 9, 9.6 |
| S1 | Snapshot verifies the marker's identity: row 20 `development_marker`, strict row 4 | PASS (local 50/50 both images) | `2a633dd`, evidence 9.7 |
| S2 | Snapshot checks schema USAGE before reading the marker | PASS (local 53/53) | `b7b3d75`, evidence 9.8 |
| C1 | Read-only snapshot on development | PASS WITH OBSERVATIONS: it revealed the `dxtm-defaults` privileges (finding F1) | Export `c767c4f9…bfea74`, 40 rows, reviewed independently. **Reported** |
| C1-chk | Current checker on the hosted C1 export | PASS: `C1 OK (pgcrypto in extensions; default privileges: dxtm-defaults)`, exit 0 | **Reported** (summary; the printed hashes were not echoed) |
| R1 | Remediation: restriction step inside the C2 transaction; checker variant; tests H1–H8 | PASS (local 63/63 both images; guard suite 26/26) | `d6fc385`, evidence 9.9 |
| C0 (repeat) | Build from `d6fc385`; both hashes match | PASS | **Reported**; matches the auditor's own rebuild |
| C0r (repeat) | Line 1 commit, reference, restriction before `commit;` | PASS | **Reported** |
| C2 | Initial schema file run once on development | PASS: `Success. No rows returned` | **Seen**: screenshot showing lines 419–424 of the file (`commit;` at 423) and the result. Evidence 9.10 |
| C2-sem | What success implies: guard passed (marker + cluster identifier), migration completed, restriction check passed (exactly 15 privileges) | PASS (by construction: one transaction, any exception rolls back) | File structure, sections 2 and 4 |
| C3-snap | Read-only snapshot after C2 | **NOT VERIFIED** by the auditor | Reported only |
| C3-chk | Checker `c3`: `C3 OK (permissions: variant dxtm-defaults)` | **NOT VERIFIED** (reported PASS) | Reported only |
| C3-cmp | Schema comparison C1 vs C3: columns, constraints, policies, indexes, relations, extensions, triggers, types, schema privileges | **NOT VERIFIED** (reported matching) | Reported only. Reference in section 5 |
| C3-fn | Definitions of `current_user_is_admin()`, `handle_new_user()`, `set_updated_at()` | **NOT VERIFIED** (reported matching) | Reported only. Exact reference fingerprints in section 5 |
| C3-perm | Table grants exactly the 11 explicit entries; no TRUNCATE/REFERENCES/TRIGGER/MAINTAIN | **NOT VERIFIED** directly (implied by C3-chk if confirmed); C2-sem already establishes it at commit time | Reported only |
| Proc-1 | Approval recorded before each hosted step | PASS WITH OBSERVATIONS: C0, C1 and C2 approvals were recorded. **No explicit C3 approval was recorded**; C3 is read-only, so the impact is nil | Conversation record |
| Proc-2 | Production untouched; no merge, deploy or Netlify change | PASS | No Production ref in any generated file; the guard refuses Production |

## 4. Function verification (repository and local evidence)

| Function | Security | search_path | Owner | EXECUTE after C2 (dxtm-defaults, expected) | Needed by |
|---|---|---|---|---|---|
| `current_user_is_admin()` | SECURITY DEFINER | `''` | postgres | `anon`, `authenticated`, owner (migration revokes PUBLIC, grants the API roles) | RLS policies, evaluated as the caller |
| `handle_new_user()` | SECURITY DEFINER | `''` | postgres | PUBLIC (PostgreSQL built-in default) | Trigger `on_auth_user_created` on `auth.users` |
| `set_updated_at()` | invoker | not set | postgres | PUBLIC (built-in default) | 3 `updated_at` triggers |

- **Trigger functions:** a trigger function cannot be called directly (`ERROR: trigger functions can
  only be called as triggers`), and PostgreSQL checks EXECUTE on it only at `CREATE TRIGGER`. Their
  PUBLIC EXECUTE mattered only together with the TRIGGER table privilege, which C2 removed.
- **`set_updated_at()` without `search_path`:** it only assigns `now()` to `new.updated_at`. It
  references no table or function by name except `now()` (`pg_catalog`, always searched first), so
  the missing setting is not exploitable. Phase 2 does not change it, and an optional tidy-up is in
  the Stage D design (§7).

## 5. Reference values for closing C3 (no hosted step needed)

Compare the hosted C3 exports with these. Locally they are identical on `17.12.0.002` and
`17.12.0.006`.

**Schema report rows (`function` category):**
```
function  current_user_is_admin()  md5=21c0492037f8bb0c165b6e9bcd32d6fe security_definer=true volatility=s config=search_path="" owner=postgres
function  handle_new_user()        md5=cec40ff59fbbe6ec1e2cdd09ca3575a7 security_definer=true volatility=v config=search_path="" owner=postgres
function  set_updated_at()         md5=4d6804d5850641a33867814c9e76a714 security_definer=false volatility=v config= owner=postgres
```
- **The `md5` values** fingerprint the full function definitions. Matching values prove the hosted
  functions are byte-identical to the migration.
- **Counts:** the local C3 schema report has 161 rows: 54 column, 27 constraint, 18 index, 19
  policy, 8 relation, 4 trigger, 2 type, 3 function, 3 function_privilege, 8 privilege, 4
  schema_privilege, 5 extension, 6 default_privilege.
- **Expected hosted differences:**
  - `extension` rows (hosted has more);
  - `default_privilege` rows (dxtm-defaults);
  - `privilege` and `function_privilege` rows, because the local reference used the
    supabase-defaults variant.
- **Expected `function_privilege` on hosted (dxtm-defaults):**
  - `current_user_is_admin()`: `anon`, `authenticated` and `postgres` EXECUTE, and no PUBLIC;
  - `handle_new_user()` and `set_updated_at()`: `PUBLIC` and `postgres` EXECUTE.
- **Comparison C1 → C3:** every DIFF must be "only in B", meaning created by Stage C (146 locally).
  None may be changed or removed.

## 6. Outstanding risks

See `STAGE_C_RISK_REGISTER.md`. In short:
- **F1:** default privileges still give `anon`/`authenticated` TRUNCATE, REFERENCES, TRIGGER and
  MAINTAIN on future tables created by `postgres` in `public`.
- **F2:** table-level UPDATE allows LOCK TABLE.
- **F3:** functions keep PostgreSQL's built-in PUBLIC EXECUTE.
- **F4:** the future-object model.
- **F5 (new, important):** the existing Phase 2 rollback would re-grant ALL on the 8 tables.

## 7. Residual limitations

- **Local tests are not hosted validation.** They used the official images and the reproduced
  `dxtm-defaults` configuration.
- **NOTICE output is hidden.** The SQL Editor does not show NOTICEs, so `GUARD PASSED` and
  `TABLE PRIVILEGES RESTRICTED` are inferred from the absence of an error.
- **Row 18 was summarised.** The full hosted row 18 (for example `service_role` and
  `supabase_admin` entries) was not passed to the auditor. The checker reads only `postgres`'s
  `anon`/`authenticated` entries.
- **Not tested here:** Auth emails, Storage files and the REST/GraphQL API.

## 8. Evidence, in four categories

Columns:
- **Reviewed (ChatGPT):** the owner's independent reviewer saw the item itself.
- **Available to Claude:** this auditor saw the item itself (file, screenshot or full output).
- **Archived:** the item, or its exact text, is committed in this repository.
- **Needs archival:** it exists with the owner and should be committed. Archival means adding a
  file the owner already has; it never means running anything again.

| Item | Reviewed (ChatGPT) | Available to Claude | Archived in repo | Needs archival |
|---|---|---|---|---|
| C0 / C0r repeat (hashes `5b9e0b40…`, `0df4ddbe…`; line 1, reference, restriction) | Yes | Summary only; the auditor rebuilt both files and got the same hashes | Hashes and result: evidence 9.10 | No |
| C1 snapshot export (`c767c4f9…bfea74`, 40 rows) | Yes | Yes (the CSV itself, earlier in the review) | Hash and findings: evidence 9.7–9.9; the CSV file itself is not committed | Optional: the CSV file |
| C1 checker run (`C1 OK … dxtm-defaults`, exit 0) | Yes | Summary only | Result: evidence 9.10 | Yes: full checker output (its two printed hashes) |
| C2 execution (`Success. No rows returned`) | Yes | Yes (screenshot) | Result: evidence 9.10; screenshot not committed | Optional: the screenshot |
| C3 snapshot export | Yes | **No** | **No** | **Yes** (G1): the CSV already exported |
| C3 checker output (`C3 OK (permissions: variant dxtm-defaults)`) | Yes | Summary only | **No** | **Yes** (G2): the full output already produced |
| C3 schema comparison C1 → C3 (and function definitions) | Yes | Summary only ("matched") | **No** | **Yes** (G3): the comparison output already produced |
| C3 approval record | n/a | n/a | **No** | **Yes** (G4): one retrospective line in the evidence (read-only step) |

**Archival update (2026-12-12, v2.1):**
- the slots are prepared in `supabase/evidence/stage-c/` (README with file names, hash and
  reconciliation steps);
- `BACKUP_RESTORE_EVIDENCE.md` 9.11 records the reported C3 results and holds a draft G4 record for
  your confirmation.

G1–G3 remain **not archived** until the files are added. No query was run to prepare this.

Notes:
- G1–G3 are files the owner **already has**. Committing them (or pasting them for the auditor to
  commit) is enough. **Do not run the C3 queries again.**
- Reconciliation, once archived: the three `function` rows must show the md5 values in section 5;
  the checker must print `C3 OK (permissions: variant dxtm-defaults)`; every C1 → C3 difference
  must be "only in B".

## 9. Closure recommendation

**Status: PASS WITH OBSERVATIONS (not yet formally closed).**
- Everything material up to C2 is evidenced, and the restriction's fail-closed check makes a wrong
  privilege state at C2 impossible, so C3 is confirmation, not discovery.
- Close Stage C when G1–G4 are archived and reconciled with section 5. The observations are the
  risks F1–F9 in `STAGE_C_RISK_REGISTER.md`.
- **Independent safety net (v2):** the Stage D file starts with an exact check of the C3 state
  (`supabase/stage-d/10_preflight_stage_c_state.sql`):
  - for `PUBLIC`, `anon` and `authenticated` only: the 15 table grants, no column grants and the
    C3 function grants (other roles' privileges are not checked; `STAGE_D_ACL_COVERAGE.md`);
  - the three definition fingerprints of section 5;
  - the 19 policies and RLS;
  - the auth and `updated_at` triggers;
  - the `dxtm-defaults`;
  - no data.

  If the hosted database differs in any of these, Stage D stops before changing anything. This
  check is part of the Stage D transaction. It is **not** a request to repeat C3.
- Stage D preparation proceeds in parallel. Stage D **execution** should wait for Stage C closure.
