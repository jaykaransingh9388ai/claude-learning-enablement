# Stage D local rehearsal, run 2 (v4.2): failure report

> 2026-12-12. **LOCAL ONLY. Not hosted-Supabase validation.** No Supabase project (Development or
> Production) was contacted. Netlify was not touched, no administrator was bootstrapped, and nothing
> was merged or deployed. The package and the test expectations were **not** modified. Run 1's
> evidence is unchanged.

## 1. Outcome

| Item | Value |
|---|---|
| Checkout | `cb3d39720353`, clean tree. Sources are identical to the v4.2 sources commit `fa20480` (only documents and logs differ). All 8 generated files match `STAGE_D_HASH_REGISTER_V4_2.md`; harness step L0 passed |
| Image | `supabase/postgres:17.12.0.002` (`sha256:0b64586f…3ba92`), Auth `supabase/gotrue:v2.199.0` |
| Run id | `812-sgqjxsxi` (stack S1 only) |
| Stopped at | 13:03:57 UTC, 23 s after the start, on the **first FAIL**: `D-T2i1-x database not back to the exact Stage C state after D-T2i1` |
| Before the stop | 13 PASS: L0, and D-T2a to D-T2i1 |
| Exit code | `143` (the harness ended by SIGTERM from the stop-on-first-failure watcher) |
| Image `17.12.0.006` | **Not started**, as instructed |
| Cleanup | 0 containers, 0 `clh` networks and 0 volumes. The run's exact resource names were checked one by one, and all are absent (`run2-cleanup-verification.txt`). The harness's own `cleanup:` line is **missing** from the console log (see section 4) |

## 2. The failure: a test-ordering defect in the harness (D-T2h2)

**What the diff shows** (`diff-rej-base-D-T2i1-after.rep.txt`): one line differs from the Stage C
baseline, the definition fingerprint of `set_updated_at()`:

```
< function set_updated_at() md5=4d6804d5…a714 …   (baseline: the Stage C definition)
> function set_updated_at() md5=884bbfb7…f30f …   (after D-T2i1)
```

**Cause.** In the pre-flight rejection table, D-T2h2 deliberately changes the body of
`set_updated_at()`. Its "undo" is `true`, meaning the harness restores it **after the loop**, not
straight away. Every row after D-T2h2 therefore runs on a database that still carries D-T2h2's
change. The first of them, D-T2i1, correctly found that the database was not back to the baseline,
and the run stopped.

- D-T2i1 did **not** cause the difference. The ACL inventory is identical, and D-T2i1's own change (one
  `auth.users` row) was undone.
- D-T2i1 itself passed, but it was contaminated. Its STOP message lists `P2b function definitions`
  (D-T2h2's change) as well as the expected `P9 auth.users rows: 1`.
- In run 1 this defect was hidden: the loop stopped at D-T2g1 (the stdin defect) and never reached
  D-T2h2. R1 fixed that, so the row now runs and exposes this ordering defect.

**The Stage D package is not implicated.** The pre-flight (part 10) refused every prepared change,
including D-T2g2, D-T2h1, D-T2h2 and D-T2i1, which were skipped in run 1.

## 3. What this run did show (partial; not a pass)

- L0: the reviewed files were built and matched.
- D-T2a–D-T2i1, all PASS. This includes D-T2g2, D-T2h1, D-T2h2 and D-T2i1, which had never run before.
  Their `-x` unchanged-database checks passed up to D-T2h1. D-T2h2's own `-x` comes after the loop
  and was not reached.
- **Not reached:**
  - D-T2i2, D-T2l, D-T2m, D-T2-count and D-T2l-b;
  - all D-T3 cases and the rest of S1;
  - S2–S5;
  - image `17.12.0.006`.

  So the corrected counts were not yet exercised to completion.

## 4. Observation: harness messages after SIGTERM are missing from the console log

`terminated` (TERM trap) and the `cleanup:` line (EXIT trap) are written to the harness's stderr,
which goes to the `tee` log. Neither appears in `run2-17.12.0.002-console.log`, although the cleanup
evidently ran: the containers and network were removed within a second. The cause is not
established.

The independent check by exact name (`run2-cleanup-verification.txt`) confirms that nothing remains.
For the next run, the watcher will also record the harness's cleanup result itself (proposal R5).

## 5. Proposed corrections (not applied; need your approval)

| # | Kind | Change |
|---|---|---|
| R4 | Harness | D-T2h2's undo restores `set_updated_at()` immediately, inside the loop: the restore that currently runs after the loop becomes D-T2h2's undo step. D-T2h2 then gets its own `-x` check in the loop, like every other row, and `D-T2h2-x` stays as the byte-identical-restore check. Every later row then starts from the exact baseline. No expectation is loosened |
| R5 | Run driver (outside the package) | After a stop, the driver waits for the harness to exit and records the exact-name cleanup check in the results. It also writes the harness's stderr to its own file, so the trap messages are kept |

After approval, the next run starts from the beginning on both images, with new result folders.
Runs 1 and 2 stay as evidence.

## 6. Evidence (in `supabase/stage-d/rehearsal/`)

| File | SHA-256 |
|---|---|
| `run2-17.12.0.002-812-sgqjxsxi.tar.gz` (all `.out` files, reports, inventories, diffs, logs) | `5921f97cb35b50f683821b7d9d0ff79b1eb49b424eb134a0034f1d9f54f70927` |
| `run2-17.12.0.002-console.log` | `532804e9ae45834d0522e0d0a1579a69e078f4bac9c97c6667089a79c12e5412` |
| `run2-driver.log` | `66b92e9e764b32814e949611a649358a548d1d0ffada603584f2c7faaa2b7569` |
| `run2-driver.sh` (the stop-on-first-FAIL driver used) | `67c17bd3601a7ed23d9e8733da2cfd095f5ca6027776360cec71a62a419c4a84` |
| `run2-cleanup-verification.txt` | `2db49681d8781743af44a99203e73b542941dc35107aed74225f586e133e14b6` |

No secrets were found in the run 2 outputs. The run stopped before any sign-up, so it produced no
token files.
