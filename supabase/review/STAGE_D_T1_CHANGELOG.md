# Stage D T-1: guarded builder actions for the hosted role tests and the verify file

> **Status:** prepared for **A1 review**. Offline tooling only. Nothing in this document has been run against any database.
> - Approved by the owner: DEC-1 (role-test builder action), DEC-2 (verify builder action), DEC-3 (read-only ACL inventory before D2), D4 (separately identified Stage D schema report, not C3 evidence).
> - **No** hosted SQL, **no** Supabase Development or Production change, **no** administrator bootstrap, **no** Netlify change, **no** merge or deployment, **no** rollback execution. No Docker or local database was started for T-1.
> - **A4 (the D2 hosted write) still needs its own explicit approval** after A1, A2 and A3.
> - Code commit: **`a93a5403d404`** (full `a93a5403d404…`, branch `claude/beautiful-hypatia-d5zt76`). The documents and logs are in the next commit; they change no code or SQL.

## 1. What T-1 changes, and what it does not

| Item | Changed? | Evidence |
|---|---|---|
| `scripts/build-dev-sql.sh` | **Yes**: 2 new actions (§2). 40 insertions, 5 deletions | `logs/t1-source-changes.diff` |
| `scripts/tests/test-build-stage-d.sh` | **Yes**: section 6 rewritten (pinned to v4.4), sections 7–8 added. 191 → 333 lines | same diff |
| `scripts/tests/check-txn-structure.py` | **New** parser-only check (§4.3) | this commit |
| Every SQL source (Stage D parts, Phase 2 migration and rollback, guard, `dev/`, `supabase/tests/`) | **No** | `t1-byte-comparison.log` header and §E; `t1-static-checks.log` hashes |
| The 8 committed v4.4 generated files | **No** (same bytes, same hashes) | `t1-byte-comparison.log` §B |
| v4.4 change log, hash registers, test plan, proposal, Run 1–4 evidence, Stage C records | **No** | `git diff 6b270da a93a5403d404 -- supabase` is empty |
| Any existing builder output | **No**, apart from line 1, which names the source commit (§3) | `t1-byte-comparison.log` §A |

## 2. The two new actions

### 2.1 `stage-d-tests <dev-ref>` (DEC-1)

- **Output:** `dev-run/stage-d-tests-<ref>.sql`.
- **Contents:** header, then `supabase/tests/stage_d_role_tests.sql` **unchanged**, with the development guard inserted right after the file's own `begin;`.
  - This is the same `inject` function the existing `tests` action uses.
  - The file still ends with its own `rollback;`.
- **No options.** The tests read the D-OPT-1 state from the catalog. Options are refused (exit 2).
- **The builder refuses (exit 4, nothing written) unless the test file:**
  - has exactly one `begin;` line;
  - has exactly one `rollback;` line;
  - has that `rollback;` as its last non-blank line;
  - has no `commit;`, `start transaction;` or `abort;` line.
- **Header line 3:** `-- The guard runs right after the tests' own begin;. The tests end in ROLLBACK: nothing is kept.`
- **What it creates while it runs:** schemas `stage_d_tests` and `d_probe_schema`, test tables, functions, `public.d_probe` and `public.d_probe_seq`, and grants on those test objects. All of them are discarded by the final `rollback;`, exactly as in Runs 1–4. It touches no data in the application tables.

### 2.2 `stage-d-verify <dev-ref> --opt1=yes|no --opt2=yes|no` (DEC-2)

- **Output:** `dev-run/stage-d-verify-opt1<x>-opt2<y>-<ref>.sql`.
- **Contents:** `begin;`, the guard, then these parts **unchanged**:
  - part 30 (exact Stage D state, Q0–Q11e);
  - part 41 (only if `--opt1=yes`);
  - part 42, applied or declined according to `--opt2`;
  - finally `rollback;`.
- These are exactly the closing checks of the `stage-d` file built with the same options. Builder test 8 proves the bytes are the same.
- **Options:** both are required, each stated once, with no default. The rules are the same as for `stage-d` (exit 2 otherwise).
  - Use the **same** options as the D2 file: `--opt1=yes --opt2=yes`.
- **The builder refuses (exit 4, nothing written) if the assembled file:**
  - has anything other than one `begin;` and one `rollback;`;
  - has a `commit;`, `start transaction;` or `abort;` line;
  - does not end with `rollback;`;
  - has any line, outside comments, that starts with `insert`, `update`, `delete`, `drop`, `alter`, `create`, `grant`, `revoke` or `truncate`.
- A part that has its own transaction-control line is also refused, as for `stage-d`.
- **Header lines 3–4:** `-- One transaction that ends in ROLLBACK: guard; exact Stage D state check; option checks (D-OPT-1 <x>, D-OPT-2 <y>). It changes nothing; any difference raises an error.`

### 2.3 How the existing actions are protected

- The two actions were added only where the action name is tested: the whitelist, option parsing, the outcome text, the part list and the `case` branch.
- In the shared `assemble_stage_d` function, the closing line changed from a literal `commit;` to a variable. The variable is `commit;` for every action except `stage-d-verify`.
- The `stage-d` and `stage-d-rollback` branches are unchanged.
- The full diff of both changed files is `supabase/stage-d/logs/t1-source-changes.diff` (281 lines).

## 3. Byte-for-byte comparison (`supabase/stage-d/logs/t1-byte-comparison.log`)

- **Method:** two clean temporary git worktrees, built at the same reference `efvgqmkjscwwmosathan`:
  - **OLD:** v4.4 sources commit `8c68b86f8cf2`, builder `fd1fc2d3…a29a4`;
  - **NEW:** T-1 commit `a93a5403d404`, builder `54ffa999…59c2`.
- The SQL sources are identical at both commits.

| Check | Result |
|---|---|
| A. All 15 files the v4.4 builder produces (mark, check, initial-schema, initial-schema-down, phase2, tests, rollback, 4 × stage-d, 4 × stage-d-rollback): NEW vs OLD | **15/15: lines 2 onward identical; the full diff has exactly 2 changed lines** (old line 1, new line 1). Line 1 differs only in `(sources: commit 8c68b86f8cf2)` versus `(sources: commit a93a5403d404)` |
| B. The 8 committed v4.4 generated files vs the OLD build | **8/8 byte-identical**, hashes unchanged, including selected D2 `369e3e2c…0baac5` and selected rollback `ca4f5cfd…02af430` |
| B. The 8 committed v4.4 generated files vs the NEW build | **8/8: lines 2 onward identical** |
| C. Hosted-proposal files rebuilt with OLD | check `c5094d72…4852` (68 lines), tests `2b5bb438…67cb` (709), D2 `369e3e2c…0baac5` (1706), rollback `ca4f5cfd…02af430` (1002): **all equal to proposal §3** |
| E. Repository change between `6b270da` and `a93a5403d404` | Only `scripts/build-dev-sql.sh` and `scripts/tests/test-build-stage-d.sh`; `supabase/` unchanged |

## 4. Builder tests and static checks

### 4.1 `scripts/tests/test-build-stage-d.sh`: 263 passed, 0 failed (was 147)

Log: `supabase/stage-d/logs/t1-test-build-stage-d.log`, run at the clean commit `a93a5403d404`.

| Section | Cases | What it proves |
|---|---|---|
| 1–5 (unchanged) | 133 | stage-d / stage-d-rollback composition, verbatim sources, options, refusals, fail-closed sources |
| 6 (rewritten; was 14 cases comparing 7 actions with `HEAD`) | 48 | **The old builder is taken from the pinned v4.4 commit `8c68b86f8cf2`**, not `HEAD`. Its hash is checked as `fd1fc2d3…`. Compared to it, every one of the 15 existing outputs has: lines 2 onward identical; line 1 identical once the source-commit field is removed. The 8 builds are identical, from line 2 onward, to the committed generated files, whose line 1 names `8c68b86f8cf2`. The v4.4 builder knows neither new action |
| 7 (new) | 22 | `stage-d-tests`: <br>• byte-identical to an independent Python composition; <br>• header; <br>• one `begin;` / one `rollback;` / no `commit;`; <br>• ends with `rollback;`; <br>• guard first after `begin;`, with this reference and no placeholder; <br>• the test file's text before and after `begin;` included verbatim; <br>• the test file's hash unchanged (`314f333d…c3b2`); <br>• Production reference refused (3); <br>• options refused (2); <br>• no overwrite (5); <br>• 7 doctored test files refused with nothing written: extra `commit;`, final `rollback;` replaced by `commit;`, statement after `rollback;`, second `begin;`, no `begin;`, `start transaction;`, missing file |
| 8 (new) | 60 | `stage-d-verify`, for each of the four option combinations: <br>• byte-identical to an independent composition; <br>• header; <br>• one `begin;` / one `rollback;` / no `commit;`; <br>• ends with `rollback;`; <br>• guard placement; <br>• **the checks after the guard equal the closing checks of the `stage-d` file built with the same options**; <br>• contains no part 10, 20, 21, 22, Phase 2 migration or rollback; <br>• no data, schema, privilege or `set`/`reset` statement outside comments; <br>• D-OPT-1 and D-OPT-2 checks present or absent as selected. <br>Plus: <br>• Production refused; <br>• missing, single, duplicate or bad options refused; <br>• no overwrite; <br>• 6 doctored parts refused with nothing written: `commit;` in part 30, `rollback;` in part 42, an INSERT in 41, a GRANT in 30, an indented ALTER in 42, part 30 missing |

**Mutation checks**
- Before committing, I deliberately broke the builder on throwaway copies to confirm the tests catch each fault. These runs are not part of the logs.
  - Verify ending with `commit;`: 39 failures.
  - `stage-d` outcome text altered: 8 failures.
  - Part 10 added to verify: 8 failures.
  - The test file's final-`rollback;` check removed: 1 failure, the doctored case.
  - Closing blank lines altered: 28 failures.
  - Guard injected before `begin;`: 4 failures.

**One correction before commit**
- In my first draft of section 7, I typed the role-test file's expected hash wrongly. The file was unchanged: its real hash `314f333dd2dd…65b6c3b2` equals `STAGE_D_HASH_REGISTER.md` line 121.
- The test failed (262/1). I corrected the constant to the register value; no expectation was weakened.

### 4.2 Static checks: `supabase/stage-d/logs/t1-static-checks.log`

- `bash -n` OK on the builder and the builder tests.
- `shellcheck 0.11.0 -S warning`: no warnings, on the builder, builder tests, driver, driver test, harness and stack helper.
- Driver tests (stubs, unchanged): **32/32** (`t1-test-run-driver.log`).
- Hashes of the unchanged files at the T-1 commit are listed in the log.

### 4.3 Parser checks: `supabase/stage-d/logs/t1-parse-check.log`

These use pglast 8.9 (PostgreSQL 17 parser) and prove grammar and structure only, not behaviour.

- **`parse-check-sql.py`** (unchanged): all 5 new files parse, including every DO block's PL/pgSQL.
  - stage-d-tests: 44 statements, 8 DO blocks.
  - verify: 5 or 6 statements, all DO blocks apart from begin/rollback.
- **`check-txn-structure.py`** (new): at the top level, each file has exactly two transaction statements, `BEGIN` first and `ROLLBACK` last.
  - `--only-do` additionally requires that the verify files contain only DO blocks in between.
  - All 5 OK.
  - Negative self-test: 4 doctored copies (final `rollback;` → `end;`, → `commit;`, a statement after `rollback;`, a `savepoint`) are all rejected.
- **Why this extra check exists (observation O-2):** in PostgreSQL a top-level `end;` means COMMIT. The builder's line-based check cannot tell it apart from the `end;` that closes a PL/pgSQL block inside a DO body, which appears in all of these files. The parser check closes that gap for review. It is run separately because the builder itself must not depend on Python packages.

## 5. Hash register (T-1 addendum)

This adds to `STAGE_D_HASH_REGISTER_V4_4.md`; it does not replace it. **Every v4.4 hash remains valid and unchanged.**

### 5.1 Tooling

| File | SHA-256 |
|---|---|
| `scripts/build-dev-sql.sh` (T-1) | `54ffa9996158db32e47894b1596e137556b33b0940e8a0c13e026d4e1b5b59c2` (v4.4: `fd1fc2d3becd4bf7f6688c50283052bf6b21214e28ad3b184e166ec38abd29a4`) |
| `scripts/tests/test-build-stage-d.sh` (T-1, 333 lines) | `2cacd96ab01878c38e442f8d7fee21fff83d2974d63c101140d9439099fc1efd` (v4.4: `13a0a26c…d22208`) |
| `scripts/tests/check-txn-structure.py` (new) | `f2cf525e5650b6b8de547e845ab9686f48c8c0f1fbbdacbfc0ea030930ff3e8d` |
| `supabase/tests/stage_d_role_tests.sql` (unchanged since v2.1) | `314f333dd2dd27a96070c94080cf961431a7b4ed00e991fec2c7f63e65b6c3b2` |

### 5.2 New hosted files: built at **`a93a5403d404`**, reference `efvgqmkjscwwmosathan`

| Step | File | Lines | SHA-256 | Ends with |
|---|---|---|---|---|
| D3b | `stage-d-tests-efvgqmkjscwwmosathan.sql` | 335 | **`12c283c70a1e4ef7d99dc839bad7c83b498525049162a9ed312fc606c8265811`** | `rollback;` |
| D4a | **`stage-d-verify-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`** (selected options) | 389 | **`1aa08e09fcc3c3555e1937c1710c0963c975824cbd1ad6e3248dcbb0f423f961`** | `rollback;` |
| (not for use) | `stage-d-verify-opt1yes-opt2no-…` | 390 | `f1894882c1ee2f0ab83fc4d6a53272f25e6db962f065e6bce96d637ac0a82f7c` | `rollback;` |
| (not for use) | `stage-d-verify-opt1no-opt2yes-…` | 373 | `c997c12119129d9d379cc0a131ee642da06921df70d660f3dc4e8780db5be279` | `rollback;` |
| (not for use) | `stage-d-verify-opt1no-opt2no-…` | 374 | `a09cc43891decb017b80c06474584dcc91519d72d61e561932c1f7d3bf187879` | `rollback;` |

**Line 1 of each file must read:**
- `-- Generated by scripts/build-dev-sql.sh stage-d-tests for DEVELOPMENT project efvgqmkjscwwmosathan (sources: commit a93a5403d404).`
- `-- Generated by scripts/build-dev-sql.sh stage-d-verify --opt1=yes --opt2=yes for DEVELOPMENT project efvgqmkjscwwmosathan (sources: commit a93a5403d404).`

### 5.3 Evidence files (this commit)

| File | SHA-256 |
|---|---|
| `supabase/stage-d/logs/t1-byte-comparison.log` | `71ba374dd7fda7a0c1f8ec85e4724d448339f1636525e3fe0ac5dbe9e2d5dba5` |
| `supabase/stage-d/logs/t1-test-build-stage-d.log` | `0c57535e8f353a8b070f090a002d09134568b4f5e970cd20de8d64a6d0f762df` |
| `supabase/stage-d/logs/t1-parse-check.log` | `cc089b9896cf8e243c6708e0729c4b0c50dddc7faa075d5da15f00c590418792` |
| `supabase/stage-d/logs/t1-static-checks.log` | `6ff42ece33b41c5b6ad0d29f6ff3eefd34b05349a34a66ac9eab62c0674d395f` |
| `supabase/stage-d/logs/t1-test-run-driver.log` | `8feef1a752d7a64d8cc92eb079ffb0a317341988eeb958ece960f4ad51a2e6d9` |
| `supabase/stage-d/logs/t1-source-changes.diff` | `56591e77ae4c5f8e0ca307d8c8f096247ab8a641f9a7e6eb8f794639b218e871` |

## 6. Effect on the hosted proposal (addendum to `STAGE_D_HOSTED_DEV_PROPOSAL.md`; that file is unchanged)

1. **A2 builds from two commits, each in its own clean worktree:**
   - D1a check, D2, D3a tests and the rollback: at **`8c68b86f8cf2`**, exactly as in proposal §3. **Their hashes do not change.**
     - The T-1 builder would produce the same bytes apart from line 1. Building at `8c68b86f8cf2` therefore keeps the hashes you already matched against the v4.4 register.
   - D3b `stage-d-tests` and D4a `stage-d-verify --opt1=yes --opt2=yes`: at **`a93a5403d404`**. Their hashes are in §5.2.
     - A build at any other commit, or in a working tree with local changes, gives a different line 1 and a different hash. That is a stop condition, as in proposal §6.
2. **D3b and D4a are now available.** They run after D2 and D3a, in this order:
   - D3a tests;
   - D3b `stage-d-tests`;
   - D4a `stage-d-verify`;
   - D4b read-only exports.
   Each D3b/D4a file ends in ROLLBACK and needs no write approval, as in proposal §8 (A5, A6).
3. **Expected hosted result for D3b and D4a:**
   - The SQL Editor shows no error. Per H7, NOTICE lines are not shown.
   - Any FAIL or STOP is raised as an error, so the editor shows it.
   - Any error at D3b or D4a is a stop condition. Report it; do not rerun or edit.
4. **Possible SQL Editor warning (observation O-3):** the D3b and D4a files mention words such as `truncate`, `update` and `delete`, inside strings and test lists. The editor may therefore show its destructive-operation warning, as it is expected to at D2.
   - Both files end in ROLLBACK and keep nothing.
   - The correct response is to confirm the file hash and line 1, not to edit the file.
5. **D1b ACL inventory before D2 (DEC-3):** this is unchanged. Use the existing read-only `acl_inventory_all_grantees.sql` (`943d36cb…f800`).
6. **D4 schema report (approved):** label it as Stage D evidence. It is **not** C3 evidence, and G1–G3 remain an accepted, disclosed limitation. `environment_snapshot.sql` (a C3 query) is not run.
7. **Rollback:** unchanged. Use only `stage-d-rollback-opt1yes-opt2yes` (`ca4f5cfd…f430`), built at `8c68b86f8cf2`, and only with its own approval.

## 7. Observations

- **O-1:** the role-test file's own comment still reads `Status: prepared for the local rehearsal. NOT yet executed anywhere.` It is out of date: the file ran locally in Runs 1–4. I left it unchanged on purpose: the file is included verbatim, and editing it would change its registered hash. That out-of-date comment is copied into the D3b file.
- **O-2:** a top-level `end;` cannot be detected line by line. It is covered by `check-txn-structure.py` (§4.3).
- **O-3:** possible SQL Editor warning at D3b and D4a (§6.4).
- **O-4 (limits):** everything here is file-level and parser-level evidence. It does **not** show how Supabase will run these files.
  - The verify parts and role tests were executed only in the local rehearsals (Run 4: 326/326 on each image), and only as part of that harness, not as these exact assembled files.
  - These local results are not Supabase validation.

## 8. Next gates (unchanged order)

| Gate | Action | Who / where | Write? |
|---|---|---|---|
| **A1** | Independent review of T-1: this document, the diff, the 5 logs | Review | No |
| A2 | D0/D0r: build at `8c68b86f8cf2` (D1a, D2, D3a, rollback) and at `a93a5403d404` (D3b, D4a); check hashes and line 1 | Your machine | No |
| A3 | D1a guard-only check; D1b ACL inventory | Hosted, read-only or rolled back | No |
| **A4** | **D2, only with your separate explicit approval** | **Hosted write** | **Yes** |
