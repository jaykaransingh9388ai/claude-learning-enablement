# Stage D local rehearsal, run 1: failure report

> 2026-12-12. **LOCAL ONLY. Not hosted-Supabase validation.** No Supabase project (Development or
> Production) was contacted. Netlify was not touched, no administrator was bootstrapped, and nothing
> was merged or deployed. The Phase 2 migration and rollback were not changed. The package was **not**
> modified after the failures. As instructed, the rehearsal **stopped after image 1**: image
> `17.12.0.006` was **not** run.

## 1. What was run

| Item | Value |
|---|---|
| Checkout | `324d03c67755`, clean tree. Sources are identical to the reviewed v4.1 sources commit `9b1744829585`: only review documents, the generated files and logs differ between the two commits |
| Generated files | All 8 match `STAGE_D_HASH_REGISTER.md` v4.1 (checked before the run). Harness step L0 passed: each equals a fresh build, line 1 excepted |
| Image | `supabase/postgres:17.12.0.002` (`sha256:0b64586f…3ba92`), Auth `supabase/gotrue:v2.199.0` (`sha256:85c8323c…7cf01f`) |
| Command | The runbook command for image 1, unchanged |
| Run id | `885-b8f8rdwe`; stacks S1–S5, all on 127.0.0.1 |
| Result line | `RESULT: 151 passed, 3 failed` |
| Cleanup | `cleanup: no container or network of run 885-b8f8rdwe remains`. Confirmed afterwards: 0 containers, 0 volumes, no `clh` network. `git status --porcelain` was empty |

The harness's exit code was not recorded. The harness had already printed its result and cleanup
lines when I sent the stop signal for the first FAIL. The signal ended the wrapper shell before its
`echo "exit code: $?"` ran. The harness exits non-zero when any case fails.

**Evidence** (in `supabase/stage-d/rehearsal/`):
- `run1-17.12.0.002-RESULTS.txt`
- `run1-17.12.0.002-console.log`
- `run1-17.12.0.002-885-b8f8rdwe.tar.gz` (SHA-256 `1908e1cd…77098`). It holds every `<case>.out`,
  schema report, all-grantees ACL inventory and diff. In the 8 `*signup*.json` files the throwaway
  local Auth tokens were replaced by `[REDACTED …]`. The unredacted originals remain outside the
  repository in `../clh-stage-d-rehearsal/`.

## 2. The 3 failures, and a 4th defect they revealed

### Defect A (harness, serious): table-driven loops silently stopped early

The helpers `sa` and `sar` run `docker exec -i`. The `-i` makes `docker exec` read the loop's
standard input, which is the heredoc that holds the remaining test rows. The first `sa`/`sar` call
inside a `while read … done <<EOF` loop swallowed the rest of the table, and the loop ended without
an error.

- **Pre-flight rejections:** only D-T2a to D-T2g1 ran. **D-T2g2, D-T2h1, D-T2h2, D-T2i1, D-T2i2,
  D-T2l and D-T2m did not run.** D-T2h2-x passed, but only because D-T2h2 never changed anything.
- **D-T16 rollback refusals:** in each of S1–S4 only `auth.users` ran. The other **14 tables did not
  run (56 cases in total)**. `D-T16-x` says "after the 15 refusals", but only 1 refusal happened per
  stack.
- The D-T3 loop has no `sa` call, so all 19 D-T3 cases ran. All of D-T3a–s passed except D-T3m
  (see C), and every D-T3a-x to D-T3s-x passed. That includes D-T3n–s for Q11c/Q11d.

**So the "151 passed" overstates the coverage.** 63 planned cases did not run, and the harness did
not report it.

### Failure B: D-T2l-b (consequence of A)

D-T2l never ran, so its output file does not exist, and the follow-up check D-T2l-b failed. This is
not a defect in the SQL.

### Failure C: D-T3m (harness test design)

The inserted statement `alter table public.quizzes owner to d_t3m` failed with
`permission denied for schema public` before part 30 ran. PostgreSQL requires the new owner to have
CREATE on the table's schema, and `d_t3m` does not. The transaction was rolled back (D-T3m-x: the
database is unchanged). However, Q1b was **not** exercised by this case.

### Failure D: D-T16a (package behaviour, safe but not as designed)

Running the rollback file on a Stage C database is refused, but with the raw error
`relation "public.admin_allowlist" does not exist` instead of the designed
`STOP (Stage D state check)`. The rollback runs part 50 (data check) **before** part 30, and part 50
counts rows in the 14 tables, which do not exist yet.

Nothing was changed: the transaction aborted. The next case, the S1 Stage D apply, started with the
exact Stage C check and passed. A Stage D state check that runs first would not fix the message on
its own, because part 30 also names the Phase 2 objects directly (`'public.admin_allowlist'::regclass`).
It would fail with the same kind of raw error.

## 3. What did pass on this image (with the limits above)

These all passed in S1–S4:
- L0;
- every apply (D-T1) with its option checks;
- D-T12e, the role tests D-T4-13, and the 97-check Phase 2 suite D-T14;
- D-T12f/g;
- the real sign-ups D-T8, D-T8a and D-T9;
- D-T15a, D-T17a and the rollback itself, D-T15 and D-T15b (schema report and all-grantees
  inventory equal to Stage C, except `postgres`'s default privileges);
- D-T17, D-T17b, and the re-apply checks D-T17c and D-T17d.

S5 passed: configuration (b) is refused (D-T2), and the build without the pre-flight reaches the same
end state (D-T18).

All D-T3 cases except D-T3m passed, including the new Q11 tests.

These results are from one image only. The coverage gaps in section 2 make this run **not** a pass of
the rehearsal.

## 4. Proposed corrections (not applied; need your approval)

| # | Kind | Change |
|---|---|---|
| R1 | Harness | `sa`/`sar`: drop `-i` from `docker exec` (the SQL is passed with `-c`, so no input is needed) and add `</dev/null`. Every table-driven loop counts the rows it processed and reports FAIL if it processed fewer than listed. A silent skip then becomes impossible |
| R2 | Harness | D-T3m: add `grant create on schema public to d_t3m` before the owner change, inside the same rolled-back transaction. Q9 checks CREATE only for PUBLIC/anon/authenticated, so only Q1b is targeted |
| R3a | **Package** (recommended) | Rollback order: guard, then part 30, then part 50 (builder). At the top of part 30, add an existence check: if any Phase 2 object is missing (`to_regclass`/`to_regprocedure` on the 14 tables, the sequence and the 2 admin functions), raise `STOP (Stage D state check): Phase 2 objects missing: …` before any other query. This regenerates all 8 files, and needs a new review and hash register |
| R3b | Harness only (alternative) | Leave the package as is. D-T16a accepts any error that leaves the database unchanged, and adds a D-T16a-x check. The refusal would remain a raw PostgreSQL error message |

After approved corrections, the rehearsal would be re-run from the start on **both** images, with new
result folders. Run 1's evidence is kept unchanged.
