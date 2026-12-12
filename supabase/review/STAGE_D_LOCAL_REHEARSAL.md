# Stage D local rehearsal (L1–L4): exact instructions

> **Version 4.4, 2026-12-12:** the v4.4 package (grant options, Q11e, D-T3t) is rehearsed as **run 4**, in a new folder `../clh-stage-d-rehearsal/run4`.
> - Expected counts: D-T2 17, D-T3 27, D-T16 15 per stack.
> - New case IDs and the expected total are in section 4.
> - Run 3 (v4.3) passed; see `STAGE_D_REHEARSAL_RUN3_REPORT.md`.
> - **Run 4 needs its own approval.**
> **Version 4.3, 2026-12-12:** section 3 now runs both images through the run driver (R5); the D-T2h2
> restore happens inside its loop (R4). Runs 1 and 2 (v4.1, v4.2) stopped on harness defects; see their
> failure reports.
> **Version 3, 2026-12-12 (supersedes v2.1). Instructions only.**
> v3 changes: `set -o pipefail` on every run command; results outside the repository; cleanup by the
> exact names of the current run only; all tools checked at start; timeouts on every wait; section 5a
> explains cleanup after failures and interruptions.
> - **Start only after you approve the local rehearsal separately.**
> - **Local only:** throwaway Docker containers on one machine, bound to 127.0.0.1. No Supabase
>   project (Development or Production) is contacted. No Netlify, no administrator bootstrap on any
>   real project, no merge, no deployment.
> - **Local results are not hosted validation.** They show how PostgreSQL in the official Supabase
>   images behaves. They do not prove the hosted project behaves the same.
> - **The harness has never run.** `scripts/tests/test-stage-d.sh` and
>   `supabase/tests/stage_d_role_tests.sql` were checked only for syntax (`bash -n`, parser). The
>   first approved run may expose defects **in the harness itself**. Any such defect is reported
>   and fixed in the harness. The Stage D SQL is **not** changed to make a test pass. Results count
>   only from a clean run of a reviewed harness.

## 1. What runs

| Step | What | Where in the harness |
|---|---|---|
| L1 | For each stack: new database + Auth server; Stage B marker; default-privilege configuration (a) `dxtm-defaults` or (b) Supabase's own; the real Stage C file (`initial-schema`, the same file as C2) | `fresh` |
| L2 | The Stage D file for the option combination, as ONE query (like the SQL Editor) | `combo`, D-T1 |
| L3 | Every test in `STAGE_D_TEST_PLAN.md` section 2 | `combo`, `rejections`, `auth_tests`, `opt1_extension_probe` |
| L4 | Refusals, the matching rollback, the exact Stage C check, then Stage D again | `rollback_refusals`, D-T15–D-T17d |

**Stacks per image, one after another** (each is removed before the next starts):

| Stack | Configuration | Build | Extra |
|---|---|---|---|
| S1 | (a) dxtm | opt1=yes, opt2=yes | Pre-flight rejections D-T2a–m, post-check rejections D-T3a–s, D-T1e, D-T16a, D-T2j |
| S2 | (a) dxtm | opt1=yes, opt2=no | — |
| S3 | (a) dxtm | opt1=no, opt2=yes | — |
| S4 | (a) dxtm | opt1=no, opt2=no | — |
| S5 | (b) Supabase defaults | opt1=yes, opt2=yes | D-T2 (pre-flight must refuse); D-T18 (test-only build without the pre-flight reaches the same end state) |

Each of S1–S4 runs:
- the apply and its option checks (D-T1, D-T1a–d);
- whether functions outside `public` were touched (D-T12e);
- the role tests (D-T4–D-T7a, D-T12a–d, D-T13);
- the 97-check Phase 2 suite (D-T14);
- the D-OPT-1 reach probes (D-T12f, D-T12g);
- real sign-ups through the Auth server (D-T8, D-T8a, D-T9);
- 15 rollback refusals, one per table plus one account (D-T16);
- wrong-option rollbacks (D-T15a);
- an injected rollback failure (D-T17a);
- the rollback itself (D-T15, D-T15b);
- the future-object probes after the rollback (D-T17, D-T17b);
- re-application (D-T17c, D-T17d).

**Every refusal test** also proves that nothing changed. It compares the schema report **and the
all-grantees ACL inventory** before and after, then re-runs the exact state check (part 10 or 30)
in a rolled-back transaction.

## 2. Prerequisites

| # | Requirement | Check |
|---|---|---|
| P1 | Your approval of the local rehearsal | — |
| P2 | A machine with Docker running (this cloud container or your own computer). No Supabase CLI is needed | `docker info` succeeds |
| P3 | Images: `supabase/postgres:17.12.0.002`, `supabase/postgres:17.12.0.006`, `supabase/gotrue:v2.199.0` (the same images as the Stage C rehearsal). Pull them **before** the run: the harness allows a stack 300 s to start | `docker pull` each (commands below) |
| P4 | Tools (the harness checks all of them at start and stops with `missing required tools: …` if any is absent): `docker`, `psql` (17), `curl`, `flock`, `python3`, `git`, `timeout`, `diff`, `cmp`, `sha256sum`, `awk`, `sed`, GNU `grep` (with `-P`), `mktemp`, `tee` | `command -v <tool>` |
| P5 | The reviewed commit checked out, with a clean tree. The harness refuses to start otherwise | `git status --porcelain` prints nothing |
| P6 | `dev-run/` holds **no** `stage-d-*`, `mark-*`, `initial-schema-*` or `tests-*` file for `efvgqmkjscwwmosathan`. The harness builds into `dev-run/` under a lock and refuses if a file of the same name exists. Move old files aside; do not delete them. (`dev-run/` is git-ignored, so it never affects the clean-tree check) | `ls dev-run/` |
| P7 | About 4 GB free disk and 15–30 minutes per image | `df -h` |

No password, API key or Supabase credential is needed or used. The harness creates a random
throwaway database password and JWT secret for each run. They exist only in that run's environment
and in the containers, which are removed at the end.

**Where results go.** Results, logs and inventories are written **outside the repository**, in
`../clh-stage-d-rehearsal/` (next to the checkout). So a run never makes the source tree look
changed, and a second run on the same checkout still passes the clean-tree check. The harness refuses
a results folder inside the repository or one that is not empty.

**What the harness checks before any container starts (L0):**
- every tool in P4, and that `docker info` answers within 30 s;
- a clean git tree;
- it builds all 11 files once (marker, Stage C file, Phase 2 test suite, 8 Stage D files);
- each of the 8 Stage D files must equal the reviewed copy in `supabase/stage-d/generated/`, line 1
  excepted (line 1 names the source commit), and line 1 must name the current commit without
  `+uncommitted`. Otherwise it stops with `SETUP FAILED`.

**Timeouts:** a stack must start within 300 s and its database must be ready within 180 s; each
psql connection attempt gives up after 10 s; each Auth request after 30 s; `docker info` after 30 s.
On any of these the run stops with `SETUP FAILED` and cleans up.

## 3. Commands

Each block is one step. Run them in order from the repository root.

```bash
git fetch origin claude/beautiful-hypatia-d5zt76
```

```bash
git checkout <reviewed commit> && git status --porcelain
```

```bash
mkdir -p ../clh-dev-run-moved && find dev-run -maxdepth 1 -type f -name '*-efvgqmkjscwwmosathan.sql' -exec mv -n {} ../clh-dev-run-moved/ \;
```

```bash
docker pull supabase/postgres:17.12.0.002 && docker pull supabase/postgres:17.12.0.006 && docker pull supabase/gotrue:v2.199.0
```

```bash
mkdir -p ../clh-stage-d-rehearsal
```

**v4.3: both images are run by the run driver** (`scripts/tests/run-stage-d-rehearsal.sh`, R5). It
runs image `17.12.0.002`, then `17.12.0.006` only if the first passed. It stops on the first `FAIL`
line with SIGTERM, waits at most 300 s for the harness's cleanup, and records any timeout or SIGKILL.
It keeps stdout, stderr and the harness's exit status in separate files, and verifies cleanup by
exact resource name. Use a new, empty run folder outside the repository. Do not reuse an earlier one:
- run 1 used `../clh-stage-d-rehearsal/17.12.0.002/`;
- run 2 used `../clh-stage-d-rehearsal/run2/`;
- run 3 used `../clh-stage-d-rehearsal/run3/`.

v4.4 (run 4):

```bash
scripts/tests/run-stage-d-rehearsal.sh ../clh-stage-d-rehearsal/run4; echo "driver exit code: $?"
```

Files in the run folder:
- `driver.log`: every step, with UTC times;
- for each image:
  - `<image>.stdout.log`: PASS/FAIL lines and the RESULT line;
  - `<image>.stderr.log`: SETUP FAILED and the trap and cleanup messages;
  - `<image>.exit`: the harness's own exit status;
  - `<image>.cleanup-verification.txt`;
  - `<image>/`: the harness results folder.

The older per-image commands (before v4.3), kept for reference only:

```bash
( set -o pipefail; PG_IMAGE=supabase/postgres:17.12.0.002 CLH_STAGE_D_OUT="$PWD/../clh-stage-d-rehearsal/17.12.0.002" scripts/tests/test-stage-d.sh 2>&1 | tee ../clh-stage-d-rehearsal/17.12.0.002.log ); echo "exit code: $?"
```

Confirm the source tree is still clean after each run:

```bash
git status --porcelain
```

## 4. Expected results

**For each image:**
- v4.3: `driver exit code: 0`, and `ALL IMAGES PASSED` in `driver.log`. For each image: `<image>.exit` is
  `0`, `<image>.stdout.log` has no `FAIL` and ends with `RESULT: <n> passed, 0 failed`,
  `<image>.stderr.log` has the `cleanup: …` line, and `<image>.cleanup-verification.txt` ends with `CLEAN`.
- (Before v4.3) `exit code: 0`. Before it: `RESULT: <n> passed, 0 failed`, the results folder path, and
  `cleanup: no container or network of run <run id> remains`.
- `git status --porcelain` still prints nothing.
- `RESULTS.txt` in the results folder lists every case as `<id> | PASS | <description>`. It starts
  with the image, run id and source commit, which must have no `+uncommitted`.
- The case IDs must include L0, and, for each of S1–S4:
  - D-T1, the option checks D-T1a/b and D-T1c/d;
  - D-T12e, D-T4-13, D-T14, D-T12f, D-T12g, D-T8, D-T8a, D-T9;
  - D-T16 × 15, D-T16-count, D-T16-x, D-T15a1, D-T15a2, D-T17a, D-T17a-x;
  - v4.4: D-T16-`<table>`-x × 15 and D-T15a2-x; D-T15a1-x on S3 and S4 (opt1=no) only;
  - D-T15, D-T15b, D-T17, D-T17b, D-T17c, D-T17d.
- S1 additionally:
  - D-T2a, D-T2b, D-T2c, D-T2d, D-T2e, D-T2f1, D-T2f2, D-T2g1, D-T2g2, D-T2h1, D-T2h2, D-T2i1,
    D-T2i2, D-T2l, D-T2l-b, D-T2m, D-T2-count, D-T2h2-x, D-T2k;
  - D-T3a to D-T3s, D-T3a-x to D-T3s-x (each: the database is unchanged after that case), D-T3-count;
  - D-T1e, D-T1e-x, D-T16a, D-T16a-x, D-T2j;
  - v4.4 additions:
    - D-T2n, D-T2o;
    - `<case>-x` for each of D-T2a–D-T2o (17; D-T2h2-x as before);
    - D-T2k-x, D-T2j-x;
    - D-T3t, D-T3u, D-T3v, D-T3w, D-T3x, D-T3x2, D-T3y, D-T3z and their `-x` cases.
- `*-count` cases (v4.2): each table-driven loop must execute exactly its planned rows. A `FAIL` there means a planned case was skipped:
  - D-T2: 15 up to v4.3, **17 in v4.4**;
  - D-T3: 19 up to v4.3, **27 in v4.4**;
  - D-T16: 15 per stack.
- Total per image: run 3 (v4.3) gave `RESULT: 224 passed, 0 failed`. For v4.4 the expected total, worked out from the harness code and not yet observed, is **`RESULT: 326 passed, 0 failed`**, 102 more:

  | Addition | Cases |
  |---|---|
  | D-T2n and D-T2o, with 16 new D-T2 `-x` lines | 18 |
  | D-T2k-x | 1 |
  | 8 new D-T3 cases with their `-x` cases | 16 |
  | D-T2j-x | 1 |
  | D-T16 per-table `-x`, 15 × 4 stacks | 60 |
  | D-T15a2-x × 4 and D-T15a1-x × 2 | 6 |

  A different total is investigated before the run is accepted, even with 0 failed.
- S5: D-T2, D-T2-x, D-T18, D-T4-13.
- **Any line with `FAIL`, any `SETUP FAILED`, any `CLEANUP INCOMPLETE`, or an exit code other than 0
  means the rehearsal did not pass.** Do not proceed to any hosted step.

**Key outputs to read** (each `<case>.out` file in the results folder is the full psql output):

| Case | Must show |
|---|---|
| D-T1 | `GUARD PASSED`; `STAGE C STATE CONFIRMED: 8 tables and 3 functions, all owned by postgres … exact privileges for PUBLIC, anon and authenticated (other roles not checked) … future-object defaults: dxtm-defaults`; the Phase 2 notices; `STAGE D STATE CONFIRMED: 14 tables + 1 sequence, all owned by postgres … service_role on admin objects: SELECT on the 2 admin tables only …`; and only the notices of that build's options |
| D-T2* | `STOP (Stage C state check): …` naming the prepared problem |
| D-T3* | `STOP (Stage D state check): …` naming the inserted excess. D-T3n–s: the Q11 label and the exact entry, for example `admin_allowlist SELECT WITH GRANT OPTION` (D-T3o) |
| D-T15 | `ROLLBACK DATA CHECK PASSED`, `Rollback self-check passed`, `TABLE PRIVILEGES RESTRICTED`, `STAGE C STATE CONFIRMED … future-object defaults: restricted`, `FUTURE-OBJECT DEFAULTS PRESERVED` |
| D-T15b | Empty `diff-*` files: the schema report and the ALL-grantees ACL inventory after the rollback equal the Stage C ones. Only the default-privilege rows of role `postgres` may differ |
| D-T12g | `<tag>-D-T12g.observed.txt`: who owns the functions of an extension created by `postgres`, and whether PUBLIC can execute them (input to the D-OPT-1 decision) |

**Inventories kept for review** (all grantees): `S*-c3.acl.tsv`, `S*-d.acl.tsv`, `S*-rb.acl.tsv`,
`S*-d2.acl.tsv`, and the same with `.rep.tsv` (schema reports).

## 5. If something goes wrong

- **`SETUP FAILED: …`:** the harness stops at once and cleans up (5a). Report the message. Nothing
  outside the containers and the results folder was changed.
- **A `FAIL` line:** the run continues, so every result is visible. Report the whole `RESULTS.txt`.
  Decide whether the cause is the harness or the Stage D SQL before changing anything; any change
  needs a new review.
- **Interrupted run (Ctrl-C, closed terminal, `kill`):** the harness cleans up (5a). Then run the
  check in section 6.

### 5a. How cleanup works

- Each run has a run id (shown at the start and saved in `<results>/RUN_ID`). It creates only these
  Docker resources: `clh-sdtd-s<1-5>-<run id>-db`, `…-auth` (containers) and `…-net` (network).
- A stack's name is written to `<results>/STACKS` and to the harness's memory **before** the stack
  is created. So cleanup knows a stack even if its start fails halfway.
- On every exit (normal end, `SETUP FAILED`, Ctrl-C, SIGTERM, SIGHUP) the exit trap removes exactly
  the stacks of this run, then checks each of their containers and networks by exact name. It prints
  `cleanup: no container or network of run <run id> remains`, or `CLEANUP INCOMPLETE, still present:
  <names>`.
- Nothing else is touched: no filter by prefix, no other run's resources, no images. The anonymous
  volumes of those two containers are removed with them (`docker rm -f -v`, v3 change to the stack
  helper); no named volume is ever created.
- It cannot run after `kill -9` or a power loss. Then use section 6 with the run id.
- **Not yet proven by execution:** this behaviour is verified by reading the code (and `bash -n`,
  shellcheck) only. The first approved run should include one deliberate Ctrl-C test if you want it
  proven (see the change log).

## 6. Cleanup check (exact names only)

After each run, or after an interrupted one, check the resources of **that run only**. Replace the
folder with the run's results folder:

```bash
OUTDIR=../clh-stage-d-rehearsal/17.12.0.002; RUN_ID="$(cat "$OUTDIR/RUN_ID")"; for t in s1 s2 s3 s4 s5; do for r in db auth; do docker container inspect "clh-sdtd-$t-$RUN_ID-$r" >/dev/null 2>&1 && echo "still present: clh-sdtd-$t-$RUN_ID-$r"; done; docker network inspect "clh-sdtd-$t-$RUN_ID-net" >/dev/null 2>&1 && echo "still present: clh-sdtd-$t-$RUN_ID-net"; done; echo "check done for run $RUN_ID"
```

It must print only `check done for run <run id>`. If it lists names, remove exactly the stacks of
that run with the stack helper (it removes only `<name>-db`, `<name>-auth` and `<name>-net`):

```bash
OUTDIR=../clh-stage-d-rehearsal/17.12.0.002; while read -r n; do [[ "$n" =~ ^clh-sdtd-s[1-5]-[0-9]+-[a-z0-9]{8}$ ]] && scripts/tests/local-supabase-stack.sh down "$n"; done <"$OUTDIR/STACKS"
```

Then run the check again.

- `dev-run/` is left as it was (the harness removes what it builds). The file `dev-run/.test-lock`
  is an empty lock file and may stay.
- The moved files are in `../clh-dev-run-moved/`. Move them back if you need them.
- The results folders under `../clh-stage-d-rehearsal/` are the evidence. They contain no password.
  Copy them into the repository (a new, clearly named folder) only after review.

## 7. The same core path by hand (for transparency; the harness does exactly this)

For one stack, configuration (a), options yes/yes:
1. `scripts/tests/local-supabase-stack.sh up clh-sdtd-manual 55432 59999` starts the database on
   127.0.0.1:55432 and Auth on 127.0.0.1:59999, and prints the throwaway connection string.
2. Build and run the marker: `scripts/build-dev-sql.sh mark efvgqmkjscwwmosathan`, then
   `psql "<url>" -f dev-run/mark-efvgqmkjscwwmosathan.sql`.
3. Set `dxtm-defaults` as `postgres`:
   - revoke all on tables, sequences and functions from `anon` and `authenticated` in schema
     `public`;
   - grant TRUNCATE, REFERENCES, TRIGGER and MAINTAIN on tables to `anon` and `authenticated`.

   (Four `alter default privileges for role postgres in schema public …` statements, as in
   `fresh`.)
4. Stage C: build `initial-schema` and run it as one query:
   `psql "<url>" -c "$(cat dev-run/initial-schema-efvgqmkjscwwmosathan.sql)"`.
5. Stage D: build `stage-d … --opt1=yes --opt2=yes` and run it the same way.
6. Tests: `psql "<url>" -c "$(cat supabase/tests/stage_d_role_tests.sql)"`, then build `tests` and
   run it the same way.
7. Rollback: build `stage-d-rollback … --opt1=yes --opt2=yes` and run it the same way.
8. Run Stage D again (step 5).
9. Remove the stack: `scripts/tests/local-supabase-stack.sh down clh-sdtd-manual`.
