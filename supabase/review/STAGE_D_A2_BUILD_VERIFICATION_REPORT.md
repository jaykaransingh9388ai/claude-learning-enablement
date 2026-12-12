# Stage D A2: local build verification report

> **Result: PASS.** All six files built, and every hash, line count, line 1, project reference and transaction check matched. There were no discrepancies and no workarounds.
> - **Local only.** Nothing connected to Supabase. No SQL ran on Development or Production. No Netlify, administrator, merge, deployment or rollback action was taken.
> - **A3 and A4 are not started.** A4 (D2, the hosted write) still needs your separate explicit approval.
> - Run on 2026-12-12 at 14:42 UTC.

## 1. Sources and branch

| Item | Value |
|---|---|
| Repository / branch | `jaykaransingh9388ai/claude-learning-enablement`, `claude/beautiful-hypatia-d5zt76` |
| Branch HEAD at the time of the run | `22d78e6f5ee1e34ef577cf0d0ac7bb22f4c54150` (A1 resolution) |
| v4.4 source (D1a, D2, D3a, rollback) | `8c68b86f8cf2` → `8c68b86f8cf2c326bf6f3bb4740f53a0618a2238` |
| T-1 source (D3b, D4a) | `a93a5403d404` → `a93a5403d4040c481df51478ed6bab8444f002de` |
| Transaction checker | `b779d504691b` → `b779d504691b3407d01e658df3814d45331a2cba` |
| Commit order verified | `8c68b86f8cf2` → `a93a5403d404` → `b779d504691b` → HEAD, each an ancestor of the next |
| SQL sources between v4.4 and T-1 | identical: `git diff` printed nothing |
| Parser | pglast v8.9 (PostgreSQL 17 grammar) |

## 2. Commands executed

- The full script is `supabase/stage-d/a2-build/a2-verify.sh`. It stops at the first mismatch and never continues past one.
- Every command and its output, with `[exit N]` after each, is in `supabase/stage-d/a2-build/a2-verify.log`.
- Local paths in the log are shown as `<A2-work>`, `<repo>` and `<pglast-8.9-python>`.

The essential commands:

```
git worktree add --detach <A2-work>/clh-v44 8c68b86f8cf2
git worktree add --detach <A2-work>/clh-t1  a93a5403d404
# in clh-v44:
scripts/build-dev-sql.sh check            efvgqmkjscwwmosathan
scripts/build-dev-sql.sh stage-d          efvgqmkjscwwmosathan --opt1=yes --opt2=yes
scripts/build-dev-sql.sh tests            efvgqmkjscwwmosathan
scripts/build-dev-sql.sh stage-d-rollback efvgqmkjscwwmosathan --opt1=yes --opt2=yes
# in clh-t1:
scripts/build-dev-sql.sh stage-d-tests    efvgqmkjscwwmosathan
scripts/build-dev-sql.sh stage-d-verify   efvgqmkjscwwmosathan --opt1=yes --opt2=yes
# in <A2-work>:
git show b779d504691b:scripts/tests/check-txn-structure.py > check-txn-structure.py
python -I check-txn-structure.py clh-v44/dev-run/check-efvgqmkjscwwmosathan.sql
python -I check-txn-structure.py clh-v44/dev-run/tests-efvgqmkjscwwmosathan.sql
python -I check-txn-structure.py clh-t1/dev-run/stage-d-tests-efvgqmkjscwwmosathan.sql
python -I check-txn-structure.py --only-do clh-t1/dev-run/stage-d-verify-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql
python -I clh-t1/scripts/tests/parse-check-sql.py <all six files>
```

## 3. Generated files and SHA-256

All values were compared automatically with the expected values: proposal §3, T-1 change log §5.2 and A1 resolution §2. **All are MATCH.**

| Step | File | Built at | Lines | SHA-256 | Ends with |
|---|---|---|---|---|---|
| D1a | `check-efvgqmkjscwwmosathan.sql` | `8c68b86f8cf2` | 68 | `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852` | `rollback;` |
| **D2** | `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | `8c68b86f8cf2` | 1706 | `369e3e2c375cbdc9674336a220e023aa3e942a41162b274309b5ad79140baac5` | `commit;` |
| D3a | `tests-efvgqmkjscwwmosathan.sql` | `8c68b86f8cf2` | 709 | `2b5bb438953493b179da801604baf908f6105a5f2452108dfa120e37a43867cb` | `rollback;` |
| D3b | `stage-d-tests-efvgqmkjscwwmosathan.sql` | `a93a5403d404` | 335 | `12c283c70a1e4ef7d99dc839bad7c83b498525049162a9ed312fc606c8265811` | `rollback;` |
| D4a | `stage-d-verify-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | `a93a5403d404` | 389 | `1aa08e09fcc3c3555e1937c1710c0963c975824cbd1ad6e3248dcbb0f423f961` | `rollback;` |
| Rollback | `stage-d-rollback-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql` | `8c68b86f8cf2` | 1002 | `ca4f5cfd8cbeae78503f94ccca574361adc5a33305a9a328c4a13235702af430` | `commit;` |
| Checker | `check-txn-structure.py` (from `b779d504691b`) | — | 22 | `f2cf525e5650b6b8de547e845ab9686f48c8c0f1fbbdacbfc0ea030930ff3e8d` | — |

**Further checks**
- Line 1 of each file names the expected action, options, reference and source commit: `8c68b86f8cf2` for D1a, D2, D3a and the rollback; `a93a5403d404` for D3b and D4a. All MATCH.
- D2 and the rollback are **byte-identical** (`cmp`, exit 0) to the committed v4.4 generated files in `supabase/stage-d/generated/`.

## 4. Development project reference

For each of the six files:
- Line 2 reads `-- Run ONLY in the SQL Editor of the project whose dashboard URL shows efvgqmkjscwwmosathan.`
- The guard has exactly one `v_expected_ref   constant text := 'efvgqmkjscwwmosathan';` line, and no placeholder is left.
- The Production reference `mxnwudtbfzytphxkcsvv` appears **exactly once**, as the guard's refusal constant `v_production_ref`. The guard stops if the expected reference equals it.
- No other quoted 20-letter project-style reference appears.

**The Development reference is exactly `efvgqmkjscwwmosathan` in all six files.**

## 5. Transaction checker and parser output

| File | Command | Output (abridged; full text in the log) | Exit |
|---|---|---|---|
| D1a | `check-txn-structure.py` | `OK … 3 top-level statements; [(0, BEGIN), (2, ROLLBACK)]` | 0 |
| D3a | `check-txn-structure.py` | `OK … 172 top-level statements; [(0, BEGIN), (171, ROLLBACK)]` | 0 |
| D3b | `check-txn-structure.py` | `OK … 44 top-level statements; [(0, BEGIN), (43, ROLLBACK)]` | 0 |
| D4a | `check-txn-structure.py --only-do` | `OK … 6 top-level statements; [(0, BEGIN), (5, ROLLBACK)]; kinds {TransactionStmt: 2, DoStmt: 4}` | 0 |
| All six | `parse-check-sql.py` (unchanged since v4.4) | All OK: D1a 3, D2 126, D3a 172, rollback 71, D3b 44 and D4a 6 statements, with every DO block's PL/pgSQL parsed | 0 |

`BEGIN` and `ROLLBACK` stand for `TRANS_STMT_BEGIN` and `TRANS_STMT_ROLLBACK`. No top-level `END;` or `COMMIT` exists in any of the four files that must end in ROLLBACK.

## 6. D2 and rollback keep their COMMIT endings

| File | Last non-blank line | `begin;` / `commit;` / `rollback;` lines | Parser: top-level transaction statements | Exit |
|---|---|---|---|---|
| D2 | `commit;` | 1 / 1 / 0 | `[(0, TRANS_STMT_BEGIN), (125, TRANS_STMT_COMMIT)]` of 126 | 0 |
| Rollback | `commit;` | 1 / 1 / 0 | `[(0, TRANS_STMT_BEGIN), (70, TRANS_STMT_COMMIT)]` of 71 | 0 |

## 7. Worktree and repository status

- Both worktrees: `git status --porcelain` printed nothing **before and after** the builds. The checker was extracted outside both worktrees.
  - "+uncommitted" therefore does not appear in any line 1.
- Repository: `git status --porcelain -- supabase scripts` printed nothing at the time of the run.
- SQL and generated files are unchanged since the v4.4 generated-files commit `e2ce92363abc`, and Run 1–4 evidence is unchanged since the Run 4 commit `bbada8d`. Both `git diff` commands printed nothing. This covers the migration, the rollback SQL, the Stage D parts, the guard, `supabase/dev`, `supabase/tests` and `supabase/stage-d/rehearsal`.
- **An informational line in the log, not a discrepancy:** `git diff 8c68b86f8cf2 HEAD -- supabase/stage-d/generated` lists the 8 generated files. They were regenerated from the v4.4 sources in the later commit `e2ce92363abc`. The selected D2 and rollback are proven byte-identical to them in §3.
- The temporary worktrees were removed after the evidence was copied: `git worktree list` shows only the main checkout.

## 8. Warnings, failures and deviations

| # | Type | Detail |
|---|---|---|
| — | Failures / mismatches | **None.** 57 automatic MATCH checks; every command had exit 0 |
| V-1 | Deviation (where) | The proposal (§8, A2) and A1 resolution §5 describe A2 as run **on your computer**. At your request it ran in this session's cloud container, offline. **The hosted step will need these exact bytes on your side.** Either rebuild with the same commands and compare against the hashes in §3, or use the copies in `supabase/stage-d/a2-build/` after checking them against `SHA256SUMS.txt`. Any hash mismatch is a stop condition |
| V-2 | Deviation (tooling) | I used the pglast 8.9 environment already installed in this session, the same one used for every earlier parser log, rather than a new `../pglast-venv`. The worktree folders were named `<A2-work>/clh-v44` and `<A2-work>/clh-t1`, not `../clh-t1`. Neither affects any output: the build output depends only on the commit and the reference |
| V-3 | Addition | Beyond what you asked for, I also: ran the grammar check on all six files; ran a COMMIT-structure parser check on D2 and the rollback (§6); counted references (§4); and compared D2 and the rollback byte for byte with the committed v4.4 files (§3) |
| W-1 | Reminder (not a failure) | When pasted into the SQL Editor, D2, D3b and D4a may show the destructive-operation warning (T-1 change log O-3; proposal §4). Confirm the hash and line 1, and do not edit the file |
| W-2 | Limitation | These are file and parser checks. They show the files are the approved bytes and have the intended transaction shape. They **do not** show how Supabase will run them |

## 9. Evidence files

| File | SHA-256 |
|---|---|
| `supabase/stage-d/a2-build/a2-verify.log` | `73081977a193a55f1ac535d94ecfaac10cc570970791ff9c763b39c108eb2672` |
| `supabase/stage-d/a2-build/a2-verify.sh` | `8107e389cc973a0ff95188652a348a30dd4e9bfc18c5106e90c097cffbb584ad` |
| `supabase/stage-d/a2-build/SHA256SUMS.txt` | hashes of the six built files (same values as §3) |
| `supabase/stage-d/a2-build/*.sql` | the six built files: byte-identical evidence copies |

These are committed in the commit that adds this report, on `claude/beautiful-hypatia-d5zt76`. No earlier file was changed.

## 10. Next gate (not started)

| Gate | Action | Status |
|---|---|---|
| A2 | Local build verification | **Done: awaiting your independent review** |
| A3 | D1a guard-only check; D1b read-only ACL inventory (hosted, read-only or rolled back) | Not started; needs your go-ahead |
| **A4** | **D2 hosted write** | **Not started; needs your separate explicit approval** |
