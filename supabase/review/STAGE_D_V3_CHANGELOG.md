# Stage D v3: change log for independent review

> 2026-12-12. Sources commit **`7b54dc0`**. It supersedes v2.1 (`8ab3524`).
> - **Nothing was executed.** No database, no Docker container, no Supabase project (Development or
>   Production), no Netlify, no administrator bootstrap, no merge, no deployment.
> - Only static checks were run: the builder file tests, the PostgreSQL 17 parser, `bash -n` and
>   shellcheck (`supabase/stage-d/logs/v3-*.log`).

## 1. SQL changes (decision ACL-1 to ACL-3: YES)

Only parts 10 and 30 changed. All other parts, the Phase 2 migration (`c23133c0…`), the Phase 2
rollback (`0ddbf2ce…`), the guard, the C2 file and the builder are byte-identical to v2. For four of
the eight files, the static check confirmed that replacing parts 10 and 30 (old and new) leaves the
v2 and v3 files identical, line 1 excepted.

| ID | Part | Change |
|---|---|---|
| ACL-2 | 10 (pre-flight), new **P1b** | Every relation in `public` must be owned by `postgres` |
| ACL-2 | 30 (post-check), new **Q1b** | The 14 tables and `admin_role_events_id_seq` must be owned by `postgres` |
| ACL-1 | 30, new **Q11a** | `service_role`'s direct ACL entries on the 5 admin objects must be exactly SELECT on `admin_allowlist` and SELECT on `admin_role_events`. The 5 objects are `admin_allowlist`, `admin_role_events`, `admin_role_events_id_seq`, `bootstrap_admin(uuid)` and `revoke_admin(uuid, text)` |
| ACL-1 | 30, new **Q11b** | `service_role`'s **effective** privileges must agree, including those it gets through role membership or PUBLIC: SELECT only on the two tables, nothing on the sequence, no EXECUTE on the two functions |
| ACL-3 | 10 and 30 notices | They now say what was checked, for example: `exact privileges for PUBLIC, anon and authenticated (other roles not checked)` and `service_role on admin objects: SELECT on the 2 admin tables only … (service_role not checked elsewhere; other roles not checked)` |

Like every other check, a failure stops the file with `STOP (… state check): …` and nothing is
committed. Part 30 also runs first in every rollback file, so the new checks guard the rollback too.

## 2. Generated files and hashes

- The 8 files in `supabase/stage-d/generated/` were rebuilt at the clean commit `7b54dc0`.
- Each file is byte-identical to a fresh build at that commit.
- The new hashes are in `STAGE_D_HASH_REGISTER.md` v3. The v2 hashes are listed there as
  superseded.

## 3. Harness corrections (`scripts/tests/test-stage-d.sh`)

| # | Your finding | Fix |
|---|---|---|
| H1 | A failed harness could be hidden by `tee` | Runbook commands are now `( set -o pipefail; … \| tee … ); echo "exit code: $?"`. The harness itself has always used `set -uo pipefail` |
| H2 | The results folder conflicted with the clean-source check | Results now go **outside** the repository: by default `<parent of the checkout>/clh-stage-d-rehearsal/<run id>`. The harness refuses a results folder inside the repository or one that is not empty. The runbook adds a `git status --porcelain` check after each run |
| H3 | Docker cleanup was too broad | Each run has a run id. Its only resources are `clh-sdtd-s<1-5>-<run id>-{db,auth,net}`. Each name is written to `<results>/STACKS` **before** the stack is created. Cleanup removes exactly those resources, then checks each one by exact name. The runbook's prefix-filter commands were removed. The manual cleanup reads `RUN_ID` and `STACKS` and accepts only names matching `^clh-sdtd-s[1-5]-<digits>-<8 chars>$`. The stack helper's `down` now also removes the anonymous volumes of those two containers (`docker rm -f -v`) |
| H4 | Not every dependency was checked at start | The harness checks these at start, before anything else: `docker`, `psql`, `curl`, `flock`, `python3`, `git`, `timeout`, `diff`, `cmp`, `sha256sum`, `awk`, `sed`, `grep` (with `-P`), `mktemp` and `tee`, and that `docker info` answers within 30 s |
| H5 | The database readiness check had no timeout | Readiness now has a 180 s deadline. Each stack start has a 300 s limit (`timeout 300`), each psql connection attempt 10 s (`PGCONNECT_TIMEOUT`), and each Auth request 30 s (`curl --max-time 30`) |
| H6 | Cleanup after setup failures and interruptions | One exit trap runs on a normal end, on every `SETUP FAILED`, and on Ctrl-C, SIGTERM and SIGHUP. Builds that could fail inside `$(…)`, where `die` would only leave a sub-shell, now run once at top level with `\|\| die`, before any container starts. Because names are recorded before creation, a stack that fails half-way through starting is still removed. The trap ends with either `cleanup: no container or network of run <id> remains` or `CLEANUP INCOMPLETE, still present: …` |

Also new:
- **L0**, before any container: the tree must be clean, and all 11 files are built once. Each of the
  8 Stage D files must equal the reviewed copy in `supabase/stage-d/generated/`, line 1 excepted.
  Line 1 must name the current commit, without `+uncommitted`. So the rehearsal can only test the
  reviewed files.
- **New rejection cases.** These prove that the new checks really refuse:

| Case | Change made | Expected refusal |
|---|---|---|
| D-T2m | The table owner is changed | P1b |
| D-T3j | INSERT is granted to `service_role` | Q11a |
| D-T3k | `service_role`'s SELECT is revoked | Q11a |
| D-T3l | EXECUTE on `revoke_admin` is granted to `service_role` | Q11b |
| D-T3m | The table owner is changed inside the transaction | Q1b |

## 4. Documents updated

| Document | Change |
|---|---|
| `STAGE_D_LOCAL_REHEARSAL.md` v3 | Sections 2–6 rewritten (prerequisites P4, results location, L0, timeouts, pipefail commands, cleanup explanation 5a, exact-name cleanup 6) |
| `STAGE_D_ACL_COVERAGE.md` v2 | Section 5 records the decision and the implementation |
| `STAGE_D_APPROVAL_CHECKLIST.md` v3 | Line 4a decided; line 1 now reviews v3 |
| `STAGE_D_TEST_PLAN.md` v3 | D-T2m, D-T3j–m; the v3 notice texts in D-T1 |
| `STAGE_D_SECURITY_DESIGN.md` §3b | P1b row; scope note for Q1b and Q11 |
| `supabase/stage-d/README.md` | Scope note updated |
| `STAGE_C_RISK_REGISTER.md` F17 | Mitigation updated |
| `STAGE_D_HASH_REGISTER.md` v3 | New hashes; v2 hashes superseded |

## 5. Stage C evidence (unchanged, as you asked)

- G1–G4 remain **pending** (`BACKUP_RESTORE_EVIDENCE.md` §9.11, `STAGE_C_FINAL_AUDIT.md` §8). They
  stay pending until you copy in and reconcile the evidence you already have.
- No hosted C3 query was re-run or requested. Stage C remains **PASS WITH OBSERVATIONS**.

## 6. Remaining known limitations

1. **Nothing in v3 has been executed.** The new SQL checks and the harness changes were verified only
   by the parser, `bash -n`, shellcheck and the builder file tests. The first approved rehearsal may
   reveal defects in the harness. These would be fixed in the harness, not by loosening the Stage D
   SQL.
2. **Cleanup after interruptions is verified by reading the code only.** If you want it proven, the
   approved rehearsal could include one deliberate Ctrl-C followed by the section 6 check.
   Cleanup cannot run after `kill -9` or a power loss; section 6 covers that case by hand.
3. `timeout 300` limits the stack helper's own internal waits from outside. A very slow first image
   pull could exceed it, which is why the runbook pulls the images first.
4. **Local results are not hosted validation.** The hosted `service_role` defaults are unknown. Q11
   is independent of them because Phase 2 sets those privileges explicitly. But whether hosted
   Supabase reaches the Q11 state is only shown at D2.
5. Roles other than PUBLIC, anon and authenticated are still not checked, except `service_role` on
   the 5 admin objects and ownership. Examples are `postgres` ACL entries, `service_role` on other
   objects, and platform roles. This is documented in `STAGE_D_ACL_COVERAGE.md`.
6. Carried over from v2.1:
   - No hosted all-grantees inventory exists.
   - D-OPT-1's effect on extensions installed later on hosted Supabase is unknown (D-T12g gives
     local evidence only).
   - An opt1=no rollback on a database where D-OPT-1 was applied checks nothing about opt1.
   - G1–G4 are pending.
