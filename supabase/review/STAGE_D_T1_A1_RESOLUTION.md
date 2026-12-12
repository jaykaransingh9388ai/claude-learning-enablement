# Stage D T-1: A1 evidence point resolved (`check-txn-structure.py`)

> **Status:** for A1 closure. Offline only. Nothing here ran against any database.
> - No hosted SQL, Supabase change, administrator bootstrap, Netlify change, merge, deployment or rollback.
> - This document **corrects** `STAGE_D_T1_CHANGELOG.md`; that file is left unchanged as submitted.
> - No commit was rewritten. No SQL, generated file, registered hash or Run 1–4 evidence changed.

## 1. Answers

| # | Your question | Answer |
|---|---|---|
| 1 | The complete checker file | §2: the file verbatim, 22 lines, SHA-256 `f2cf525e5650b6b8de547e845ab9686f48c8c0f1fbbdacbfc0ea030930ff3e8d`, git blob `8875f805a4ac54db9b5ed3efab9d0b9318ebedbc` |
| 2 | Is it in code commit `a93a5403d404`? | **No.** It was first added in the evidence commit **`b779d504691b`**, whose parent is `a93a5403d404`. §3 has the `git show` output |
| 3 | Why the diff lists two files | `t1-source-changes.diff` is `git diff 6b270da a93a5403d404`, so it covers the **code commit only**: the builder and the builder tests. I wrote the checker afterwards, while preparing the parser evidence, and committed it with the documents and logs. The change log mislabelled this (§4) |
| 4 | Reproducible A2 command | §5, rehearsed exactly in clean worktrees: `logs/t1-a1-parser-rehearsal.log` |

## 2. `scripts/tests/check-txn-structure.py` (complete, verbatim from `b779d504691b`)

```python
# Claude Learning Hub (T-1): top-level transaction structure of files that must end in ROLLBACK.
# Parser only (libpg_query, the PostgreSQL 17 parser, via pglast). NO database is started or contacted.
# Passes a file only if its top level has exactly two transaction statements: BEGIN as the first statement
# and ROLLBACK as the last. Any other COMMIT, END, ROLLBACK, SAVEPOINT or START TRANSACTION fails it.
# This covers what the builder's line-based check cannot: a top-level "end;" (a synonym for COMMIT)
# looks the same, line by line, as the "end;" that closes a PL/pgSQL block inside a DO body.
# With --only-do, every statement between BEGIN and ROLLBACK must also be a DO block (stage-d-verify).
# Usage: /tmp/v/bin/python -I scripts/tests/check-txn-structure.py [--only-do] <file.sql>...
import sys, collections
from pglast import parser
args = sys.argv[1:]; only_do = '--only-do' in args; files = [a for a in args if a != '--only-do']
bad = 0
for path in files:
    stmts = [r.stmt for r in parser.parse_sql(open(path).read())]
    kinds = [type(s).__name__ for s in stmts]
    tx = [(i, s.kind.name) for i, s in enumerate(stmts) if kinds[i] == 'TransactionStmt']
    ok = len(tx) == 2 and tx[0] == (0, 'TRANS_STMT_BEGIN') and tx[1] == (len(stmts) - 1, 'TRANS_STMT_ROLLBACK')
    if only_do: ok = ok and len(stmts) > 2 and set(kinds[1:-1]) == {'DoStmt'}
    print(f"{'OK ' if ok else 'BAD'} {path.split('/')[-1]}: {len(stmts)} top-level statements; transaction statements {tx}; "
          f"kinds {dict(collections.Counter(kinds))}{' (only DO blocks between BEGIN and ROLLBACK required)' if only_do else ''}")
    bad += not ok
sys.exit(1 if bad else 0)
```

**What the checker does**
- It only parses the file, using the PostgreSQL 17 parser through pglast. It does not connect to anything.
- It passes a file only if the top level of the file has exactly two transaction statements:
  - `BEGIN` as the first statement;
  - `ROLLBACK` as the last statement.
- Any other top-level `COMMIT`, **`END`** (which the parser reports as `TRANS_STMT_COMMIT`), `ROLLBACK`, `SAVEPOINT` or `START TRANSACTION` fails the file.
  - An `end;` inside a DO body is not a top-level statement, so it does not count.
- `--only-do` adds one more requirement, used for the verify file: every statement in between must be a DO block.
- **Tested negative cases** (`t1-parse-check.log`):
  - final `rollback;` replaced by `end;`: rejected, shown as `TRANS_STMT_COMMIT`;
  - final `rollback;` replaced by `commit;`: rejected;
  - a statement after `rollback;`: rejected;
  - a `savepoint`: rejected.

## 3. `git show` evidence

```
$ git show --stat --format="commit %H%nparents %P%n%s" a93a5403d404
commit a93a5403d4040c481df51478ed6bab8444f002de
parents 6b270da9de09cb4c2d52a1aae9845328de1aa6a5
Stage D T-1: guarded stage-d-tests and stage-d-verify builder actions (offline tooling only)

 scripts/build-dev-sql.sh            |  45 +++++++++--
 scripts/tests/test-build-stage-d.sh | 156 ++++++++++++++++++++++++++++++++++--
 2 files changed, 189 insertions(+), 12 deletions(-)

$ git ls-tree a93a5403d404 scripts/tests/ | grep -c check-txn-structure
0

$ git show --stat --format="commit %H%nparents %P%n%s" b779d504691b
commit b779d504691b3407d01e658df3814d45331a2cba
parents a93a5403d4040c481df51478ed6bab8444f002de
Stage D T-1 evidence for A1 review: change log, hash addendum, logs, structure check

 scripts/tests/check-txn-structure.py            |  22 ++
 supabase/review/STAGE_D_APPROVAL_CHECKLIST.md   |   5 +
 supabase/review/STAGE_D_T1_CHANGELOG.md         | 203 +++++++++++++++++
 supabase/stage-d/logs/t1-byte-comparison.log    |  96 ++++++++
 supabase/stage-d/logs/t1-parse-check.log        |  27 +++
 supabase/stage-d/logs/t1-source-changes.diff    | 281 +++++++++++++++++++++++
 supabase/stage-d/logs/t1-static-checks.log      |  40 ++++
 supabase/stage-d/logs/t1-test-build-stage-d.log | 288 ++++++++++++++++++++++++
 supabase/stage-d/logs/t1-test-run-driver.log    |  35 +++
 9 files changed, 997 insertions(+)

$ git log --diff-filter=A --format="%H %s" -- scripts/tests/check-txn-structure.py
b779d504691b3407d01e658df3814d45331a2cba Stage D T-1 evidence for A1 review: change log, hash addendum, logs, structure check

$ git ls-tree b779d504691b scripts/tests/check-txn-structure.py
100644 blob 8875f805a4ac54db9b5ed3efab9d0b9318ebedbc	scripts/tests/check-txn-structure.py
$ git show b779d504691b:scripts/tests/check-txn-structure.py | sha256sum
f2cf525e5650b6b8de547e845ab9686f48c8c0f1fbbdacbfc0ea030930ff3e8d  -
$ git diff --stat a93a5403d404 b779d504691b -- scripts supabase/*.sql supabase/stage-d/generated supabase/stage-d/rehearsal supabase/migrations supabase/rollback supabase/tests supabase/dev
 scripts/tests/check-txn-structure.py | 22 ++++++++++++++++++++++
 1 file changed, 22 insertions(+)
```

**Summary**
- `a93a5403d404` contains only the two code files.
- The checker exists from `b779d504691b` onward.
- Between the two commits, the checker is the only change under `scripts/` and in the SQL, generated-file and rehearsal folders.
- The builder (`54ffa999…59c2`) and the builder tests (`2cacd96a…1efd`) are identical at both commits.
  - Building at either commit gives the same lines 2 onward.
  - Line 1 names the commit, so **A2 must build at `a93a5403d404`** to match the registered hashes.

## 4. Corrections to `STAGE_D_T1_CHANGELOG.md` (file left unchanged)

| Where | It says | Correct statement |
|---|---|---|
| Status box | "Code commit: `a93a5403d404` … The documents and logs are in the next commit; they change no code or SQL." | The next commit, `b779d504691b`, also adds one tooling file: `scripts/tests/check-txn-structure.py`. It changes no SQL, and it is not used by the builder or by any hosted file |
| §1 table, row 3 | "`scripts/tests/check-txn-structure.py` — **New** … — this commit" | New in **`b779d504691b`**, not in `a93a5403d404` |
| §1 table, "Evidence" for the code rows | `logs/t1-source-changes.diff` | That diff covers `a93a5403d404` only. The checker's full text is §2 above. Its addition is the only `scripts/` change between `a93a5403d404` and `b779d504691b` (§3) |
| §5.1 | lists the checker with the T-1 tooling | Correct hash. Its commit is `b779d504691b` |

**What these corrections do not affect**
- The parser results.
- Every hash in the change log, including the checker's `f2cf525e…` and the D3b/D4a hashes `12c283c7…` and `1aa08e09…`.
- The byte comparison and the 263/263 builder tests.
- The checker used for `t1-parse-check.log` was the working-tree copy. Its hash, `f2cf525e…`, equals the committed blob.

## 5. A2: exact, reproducible commands

**Before you start**
- Do this on your own computer, in a clone of the repository with branch `claude/beautiful-hypatia-d5zt76` fetched.
- The commands assume a bash shell. Replace `CLONE` with the path of your clone.
- They only build files and check them. **Nothing connects to Supabase.**

**Step 1: build D3b and D4a at `a93a5403d404` in a clean worktree.** (D1a, D2, D3a and the rollback are still built at `8c68b86f8cf2`, as in proposal §3; that is unchanged.)

```bash
cd CLONE && git fetch origin claude/beautiful-hypatia-d5zt76 && git worktree add --detach ../clh-t1 a93a5403d404
```
```bash
cd ../clh-t1 && scripts/build-dev-sql.sh stage-d-tests efvgqmkjscwwmosathan && scripts/build-dev-sql.sh stage-d-verify efvgqmkjscwwmosathan --opt1=yes --opt2=yes
```

**Expected result**
- The two printed hashes are `12c283c70a1e4ef7d99dc839bad7c83b498525049162a9ed312fc606c8265811` (D3b) and `1aa08e09fcc3c3555e1937c1710c0963c975824cbd1ad6e3248dcbb0f423f961` (D4a).
- Line 1 of each file ends `(sources: commit a93a5403d404).`

**Step 2: take the checker from `b779d504691b`, outside the worktree, so the worktree stays clean.**

```bash
git show b779d504691b:scripts/tests/check-txn-structure.py > ../check-txn-structure.py && sha256sum ../check-txn-structure.py
```

**Expected result:** `f2cf525e5650b6b8de547e845ab9686f48c8c0f1fbbdacbfc0ea030930ff3e8d`.

**Step 3: a parser-only Python environment.** This installs one package, pglast 8.9, into a throwaway folder: the same version used for every parser log. If you prefer not to install anything, skip steps 3 and 4. The rehearsal log below already shows the result on byte-identical files, whose hashes you can compare in step 1.

```bash
python3 -m venv ../pglast-venv && ../pglast-venv/bin/pip install pglast==8.9
```

**Step 4: run the checker.**

```bash
../pglast-venv/bin/python -I ../check-txn-structure.py dev-run/stage-d-tests-efvgqmkjscwwmosathan.sql
```
```bash
../pglast-venv/bin/python -I ../check-txn-structure.py --only-do dev-run/stage-d-verify-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql
```

**Expected result**
- Each command prints one line starting `OK` and exits 0.
- The transaction statements are `[(0, 'TRANS_STMT_BEGIN'), (43, 'TRANS_STMT_ROLLBACK')]` for D3b and `[(0, 'TRANS_STMT_BEGIN'), (5, 'TRANS_STMT_ROLLBACK')]` for D4a.
- **Any `BAD` line, or any other exit code, is a stop condition.**

**Scope**
- The checker applies only to files that must end in ROLLBACK: D3b, D4a, and optionally D1a `check` and D3a `tests`.
  - D1a and D3a were checked informationally in the rehearsal log; both are OK.
- D2 and the rollback file end in COMMIT by design, so this checker does not apply to them. Their structure is covered by the builder's whole-file checks and the v4.4 evidence.

**Rehearsal:** `supabase/stage-d/logs/t1-a1-parser-rehearsal.log`
- I ran exactly these build, extract and check commands in clean temporary worktrees, using the same pglast 8.9 already installed for the earlier logs. Only the location of that pglast environment differs.
- Results:
  - both hashes as expected;
  - checker hash `f2cf525e…`;
  - `git status --porcelain` empty after extraction;
  - both checks `OK`, exit 0.

## 6. Approval checklist

`STAGE_D_APPROVAL_CHECKLIST.md`:
- **Line 4** now records the outcome. Stage C closure evidence is **closed with a disclosed evidence limitation**:
  - G4 is recorded verbatim (§9.11a);
  - G1–G3 are retained as outstanding gaps, accepted and formally disclosed (§9.11b, proposal §0), not recreated, and no C3 query is re-run;
  - line 4 no longer blocks line 9;
  - any Stage D closure report must repeat the disclosure.
- A new status note at the top says the same.
- The earlier status notes that call line 4 "open" are kept unchanged as history.

## 7. Hashes added by this resolution

| File | SHA-256 |
|---|---|
| `supabase/stage-d/logs/t1-a1-parser-rehearsal.log` | `50fe0b49c464ae5d3ee8ce323cc02d7d6ce048874fcceccc61e9c4d853f82d17` |
