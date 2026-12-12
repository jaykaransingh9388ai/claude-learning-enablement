# Stage D local rehearsal (L1–L4): exact instructions

> **Version 1, 2026-12-12. Instructions only. Nothing here has been run.**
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
| S1 | (a) dxtm | opt1=yes, opt2=yes | Pre-flight rejections D-T2a–l, post-check rejections D-T3a–i, D-T1e, D-T16a, D-T2j |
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
| P3 | Images: `supabase/postgres:17.12.0.002`, `supabase/postgres:17.12.0.006`, `supabase/gotrue:v2.199.0` (the same images as the Stage C rehearsal) | `docker pull` each (commands below) |
| P4 | Client tools: `psql` (17), `python3`, `curl`, `flock`, `git` | `psql --version` etc. |
| P5 | The reviewed commit checked out, with a clean tree | `git status --porcelain` prints nothing |
| P6 | `dev-run/` holds **no** `stage-d-*`, `mark-*`, `initial-schema-*` or `tests-*` file for `efvgqmkjscwwmosathan`. The harness builds into `dev-run/` under a lock and refuses if a file of the same name exists. Move old files aside; do not delete them | `ls dev-run/` |
| P7 | About 4 GB free disk and 15–30 minutes per image | `df -h` |

No password, API key or Supabase credential is needed or used. The harness creates a random
throwaway database password and JWT secret for each run. They exist only in that run's environment
and in the containers, which are removed at the end.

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

Image 1:

```bash
mkdir -p supabase/stage-d/rehearsal && PG_IMAGE=supabase/postgres:17.12.0.002 CLH_STAGE_D_OUT="$PWD/supabase/stage-d/rehearsal/17.12.0.002" scripts/tests/test-stage-d.sh 2>&1 | tee supabase/stage-d/rehearsal/17.12.0.002.log
```

Image 2:

```bash
PG_IMAGE=supabase/postgres:17.12.0.006 CLH_STAGE_D_OUT="$PWD/supabase/stage-d/rehearsal/17.12.0.006" scripts/tests/test-stage-d.sh 2>&1 | tee supabase/stage-d/rehearsal/17.12.0.006.log
```

## 4. Expected results

**For each image:**
- The last lines are `RESULT: <n> passed, 0 failed` and the results folder path. Exit code 0.
- `RESULTS.txt` in the results folder lists every case as `<id> | PASS | <description>`. It starts
  with the image, run id and source commit, which must have no `+uncommitted`.
- The case IDs must include, for each of S1–S4:
  - D-T1, the option checks D-T1a/b and D-T1c/d;
  - D-T12e, D-T4-13, D-T14, D-T12f, D-T12g, D-T8, D-T8a, D-T9;
  - D-T16 × 15, D-T16-x, D-T15a1, D-T15a2, D-T17a, D-T17a-x;
  - D-T15, D-T15b, D-T17, D-T17b, D-T17c, D-T17d.
- S1 additionally:
  - D-T2a, D-T2b, D-T2c, D-T2d, D-T2e, D-T2f1, D-T2f2, D-T2g1, D-T2g2, D-T2h1, D-T2h2, D-T2i1,
    D-T2i2, D-T2l, D-T2l-b, D-T2h2-x, D-T2k;
  - D-T3a to D-T3i;
  - D-T1e, D-T1e-x, D-T16a, D-T2j.
- S5: D-T2, D-T2-x, D-T18, D-T4-13.
- **Any line with `FAIL` means the rehearsal did not pass.** Do not proceed to any hosted step.

**Key outputs to read** (each `<case>.out` file in the results folder is the full psql output):

| Case | Must show |
|---|---|
| D-T1 | `GUARD PASSED`, `STAGE C STATE CONFIRMED: … future-object defaults: dxtm-defaults`, the Phase 2 notices, `STAGE D STATE CONFIRMED`, and only the notices of that build's options |
| D-T2* | `STOP (Stage C state check): …` naming the prepared problem |
| D-T3* | `STOP (Stage D state check): …` naming the inserted excess |
| D-T15 | `ROLLBACK DATA CHECK PASSED`, `Rollback self-check passed`, `TABLE PRIVILEGES RESTRICTED`, `STAGE C STATE CONFIRMED … future-object defaults: restricted`, `FUTURE-OBJECT DEFAULTS PRESERVED` |
| D-T15b | Empty `diff-*` files: the schema report and the ALL-grantees ACL inventory after the rollback equal the Stage C ones. Only the default-privilege rows of role `postgres` may differ |
| D-T12g | `<tag>-D-T12g.observed.txt`: who owns the functions of an extension created by `postgres`, and whether PUBLIC can execute them (input to the D-OPT-1 decision) |

**Inventories kept for review** (all grantees): `S*-c3.acl.tsv`, `S*-d.acl.tsv`, `S*-rb.acl.tsv`,
`S*-d2.acl.tsv`, and the same with `.rep.tsv` (schema reports).

## 5. If something goes wrong

- **`SETUP FAILED: …`:** the harness stops at once and removes the current stack. Report the
  message. Nothing outside the containers was changed.
- **A `FAIL` line:** the run continues, so every result is visible. Report the whole `RESULTS.txt`.
  Decide whether the cause is the harness or the Stage D SQL before changing anything; any change
  needs a new review.
- **Interrupted run (Ctrl-C, closed terminal):** run the cleanup below.

## 6. Cleanup

The harness removes each stack when it finishes or fails (`trap … EXIT`). To confirm, or after an
interrupted run, run:

```bash
docker ps -a --filter name=clh-sdtd --format '{{.Names}}'
```

```bash
docker network ls --filter name=clh-sdtd --format '{{.Name}}'
```

Both must print nothing. If they print names, remove only those:

```bash
for n in $(docker ps -a --filter name=clh-sdtd --format '{{.Names}}'); do docker rm -f "$n"; done; for n in $(docker network ls --filter name=clh-sdtd --format '{{.Name}}'); do docker network rm "$n"; done
```

- `dev-run/` is left as it was (the harness removes what it builds). The file `dev-run/.test-lock`
  is an empty lock file and may stay.
- The moved files are in `../clh-dev-run-moved/`. Move them back if you need them.
- The results folders under `supabase/stage-d/rehearsal/` are the evidence. They contain no
  password. Commit them only after review.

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
