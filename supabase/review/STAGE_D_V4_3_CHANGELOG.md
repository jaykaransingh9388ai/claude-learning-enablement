# Stage D v4.3: rehearsal tooling change summary (R4, R5)

> 2026-12-12. Tooling commit **`aaf3f8e`**. These are the approved corrections R4 and R5 from
> `STAGE_D_REHEARSAL_RUN2_FAILURE_REPORT.md`.
> - **Nothing was run against Docker or any database.** No rehearsal, no Supabase project
>   (Development or Production), no Netlify, no administrator bootstrap, no merge, no deployment.
> - **The Stage D SQL package is unchanged since v4.2.** That covers the parts, the builder, the
>   8 generated files (hashes as in `STAGE_D_HASH_REGISTER_V4_2.md`), and the Phase 2 migration and
>   rollback.
> - **Run 1 and run 2 evidence is unchanged.**
> - The Docker daemon started for run 2 has been stopped.

## 1. R4: harness (`scripts/tests/test-stage-d.sh`)

| Before (v4.2) | After (v4.3) |
|---|---|
| D-T2h2's undo was `true`. The loop skipped its undo and its unchanged-database check, and restored `set_updated_at()` **after** the whole loop. The rows after D-T2h2 ran on a changed database (run 2 failed at D-T2i1-x for this reason) | D-T2h2's undo is `restore_set_updated_at`, a new helper. It runs the exact Stage C `create or replace function public.set_updated_at() …` taken from the Stage C migration, the same text as the old post-loop restore. It runs **inside the loop, straight after D-T2h2** |
| `D-T2h2-x` was checked after the loop | `D-T2h2-x` is checked straight after the restore, in the loop. The schema report (which includes the definition fingerprint of `set_updated_at()`) and the all-grantees ACL inventory must equal the Stage C baseline, and the exact Stage C check (part 10) must pass. Only then does the next row run. It prints `PASS D-T2h2-x set_updated_at() restored byte-identical …` or `FAIL D-T2h2-x …` |
| — | No table has a deferred undo any more, so every row starts from the exact baseline |

**Not weakened** (checked in `v4.3-static-checks.log`):
- the three test tables keep the same case IDs and the same expected texts as v4.2;
- the row counts are still 15/19/15, and `D-T2-count` is unchanged;
- D-T2h2 still requires `P2b function definitions`;
- D-T2l-b is unchanged.

## 2. R5: run driver (`scripts/tests/run-stage-d-rehearsal.sh`, new)

| Requirement | Implementation |
|---|---|
| Wait for the harness and its cleanup handlers after SIGTERM | The driver starts the harness itself and holds its exact PID (no process search). On the first `FAIL ` line it sends SIGTERM, then waits for that PID to exit, so the TERM and EXIT traps (cleanup) can complete |
| Bounded wait; record timeout or forced termination | At most `CLH_DRIVER_TERM_WAIT` (300 s) after SIGTERM, and at most `CLH_DRIVER_RUN_LIMIT` (5,400 s) per image. Each timeout is written to `driver.log` with UTC time. If the harness is still running after the wait, the driver records `FORCED TERMINATION (SIGKILL)`. It then removes **exactly** the stacks named in the harness's `STACKS` file with the stack helper's `down`, the same command as the harness's cleanup, and records each name. Unexpected names are refused |
| Capture stderr and exit status separately | `<image>.stdout.log`, `<image>.stderr.log` (SETUP FAILED, `terminated`, `cleanup: …`, `CLEANUP INCOMPLETE`) and `<image>.exit`, which holds the harness's own exit status, not a pipeline's |
| Independent exact-name cleanup check | For every name in `STACKS`: `<name>-db` and `<name>-auth` containers and the `<name>-net` network must be absent, plus counts of all containers, `clh` networks and volumes, in `<image>.cleanup-verification.txt` (`CLEAN` / `NOT CLEAN` / `UNVERIFIED` if the daemon does not answer) |
| Preserve all logs and evidence | Everything goes under a new, empty run folder **outside** the repository. The driver refuses an existing non-empty folder, and refuses a folder inside the repository without creating it |
| Pass rule | An image passes only with exit 0, no `FAIL` line, a `RESULT: n passed, 0 failed` line, the harness's own `cleanup:` line, **and** a `CLEAN` exact-name check. Otherwise the next image is not started. The driver exits 1 if an image failed or was stopped, 3 if cleanup was not clean, and 2 on usage errors |

**Driver tests:** `scripts/tests/test-run-stage-d-driver.sh` uses **stubs only**: a stub harness,
a stub `docker` and a stub stack helper. No Docker daemon or database is involved. **32 passed, 0
failed.** They cover:
- both images passing;
- the first FAIL, giving SIGTERM, trap cleanup, exit 143, stderr kept, and the next image not
  started;
- a harness that ignores SIGTERM, giving the bounded wait, SIGKILL (exit 137), forced exact-name
  cleanup and a `CLEAN` result;
- the run limit exceeded without a FAIL;
- a setup failure;
- a harness that claims cleanup but leaves resources, which the independent check catches (`NOT
  CLEAN`, exit 3);
- the run-folder refusals.

## 3. Runbook (`STAGE_D_LOCAL_REHEARSAL.md`)

Section 3 now runs both images with one driver command, into a new folder:

```bash
scripts/tests/run-stage-d-rehearsal.sh ../clh-stage-d-rehearsal/run3
```

Section 4 states the v4.3 pass criteria. The older per-image command is kept for reference.

## 4. Static checks (no Docker, no database), `supabase/stage-d/logs/v4.3-*.log`

| Check | Result |
|---|---|
| Driver tests (stubs) | 32 passed, 0 failed |
| Builder file tests | 147 passed, 0 failed |
| Parser (PostgreSQL 17) | 24 files OK, 0 failed |
| `bash -n` (harness, driver, driver test, stack helper, builder, builder test) | OK |
| shellcheck 0.11.0 `-S warning` (harness, driver, driver test, stack helper, builder) | No warnings |
| Stage D package unchanged since v4.2 (parts, builder, migration, rollback, guard, C2 file, generated files) | OK |
| The 8 generated files match `STAGE_D_HASH_REGISTER_V4_2.md` | 8/8 |
| A fresh build at `aaf3f8e` equals the generated files except line 1 (what L0 checks) | 8/8 |
| R4 facts (D-T2h2 undo, no deferred undo, post-loop restore removed, same IDs and expectations) | OK |
| Run 1 and run 2 evidence unchanged | OK |

**One correction in the log, in my check rather than the tooling.** The first run of the
"package unchanged" check compared the generated files with `fa20480`, the v4.2 **sources** commit,
which still holds the v4.1 generated files. The v4.2 generated files are in `d933a40`. The log
records the corrected comparison.

## 5. Hashes (SHA-256)

| File | SHA-256 | Status |
|---|---|---|
| `scripts/tests/test-stage-d.sh` | `10d716c896679daac823547ec8ed9fbbb35b4f9cda942e4c5863725b4f438f58` | Changed (R4) (v4.2: `06a1a73d…1397`) |
| `scripts/tests/run-stage-d-rehearsal.sh` | `328f7e70dd320f78093423fb55e082209396a64ac6737d90fb117c068fdec014` | New (R5) |
| `scripts/tests/test-run-stage-d-driver.sh` | `ce09e12c165c17a4ee2cfaa2fb4f03e7d781d51aaa2ea4a7876251dfa83a8704` | New (R5 tests) |
| `scripts/tests/local-supabase-stack.sh` | `4e762ce5837ea5dcddcf8a360c49de9d6395dae5bb5ea93f6036afd45ea29235` | Unchanged |
| 8 generated files, parts, builder, migration, rollback | as in `STAGE_D_HASH_REGISTER_V4_2.md` | Unchanged |
| `supabase/stage-d/logs/v4.3-static-checks.log` | `2ffda3bf7699ad66de3a6e7ce55f76e0a0cdf5fb641e0539802f89f2a3383bd4` | New |
| `supabase/stage-d/logs/v4.3-test-run-driver.log` | `a263ae50b5d219962d458d412cd81a55b22f516d11d267ba385de47a798447a1` | New |
| `supabase/stage-d/logs/v4.3-test-build-stage-d.log` | `f14f1a78c5e2402402a55beb5c0bcaad077b6b5dc50bbbebcdd423c0e5faad35` | New |
| `supabase/stage-d/logs/v4.3-parse-check.log` | `7d360bac937df51e0040997634142ff23d8e4eaacd3d0449a6e8c4c78e864352` | New |

## 6. Limitations

1. **R4 has not been run.** Whether the restore makes the next row start from the exact baseline is
   shown only by the next rehearsal, whose `D-T2h2-x` and later `-x` checks test it. The restore
   text is the same one the harness used before.
2. **R5 was tested against stubs, not against Docker.** The real harness, containers and stack
   helper are first exercised together in the next rehearsal.
3. The missing `cleanup:` line in run 2's combined log is not explained. The driver now keeps
   stderr in its own file, and checks cleanup independently either way.
