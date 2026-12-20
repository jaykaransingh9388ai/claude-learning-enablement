# Stage D v4.2: change log for independent review

> 2026-12-12. Sources commit **`fa20480`**; generated files **`d933a40`**. Supersedes v4.1
> (`9b17448` / `1f76b39`). It implements the approved corrections R1, R2 and R3a from
> `STAGE_D_REHEARSAL_RUN1_FAILURE_REPORT.md`. R3b was not chosen.
> - **Nothing was executed.** No Docker rehearsal, no database, no Supabase project (Development or
>   Production), no Netlify, no administrator bootstrap, no merge, no deployment.
> - Only static checks were run (`supabase/stage-d/logs/v4.2-*.log`).
> - The Phase 2 migration (`c23133c0…`) and rollback (`0ddbf2ce…`) are **unchanged**. The Run 1 evidence
>   is unchanged.

## 1. R1: harness (`scripts/tests/test-stage-d.sh`)

| Change | Detail |
|---|---|
| `sa` / `sar` | `docker exec` without `-i`, and stdin from `/dev/null`. The SQL is passed with `-c`, so no input is needed |
| Rows not read from stdin | Each of the three table-driven loops (D-T2 pre-flight rejections, D-T3 post-check rejections, D-T16 rollback refusals) now holds its rows in a variable and reads them with `<<<"$rows"`. No loop reads a heredoc on stdin any more (checked: zero `done <<'EOF'`) |
| Every command in those loops | Runs with stdin from `/dev/null` (`eval`, `expect_stop`, `state`, `precheck_c`, `q`, `sar`, `variant_insert`) |
| New count cases | `D-T2-count`, `D-T3-count` and `<stack>-D-T16-count` PASS only if the loop executed exactly the expected number of cases **and** the table holds exactly that number of rows. The fixed constants are 15, 19 and 15 per stack. Any skipped case, or a table changed without updating the constant, becomes a FAIL |

## 2. R2: D-T3m

The inserted statement is now:

```sql
create role d_t3m nologin; grant d_t3m to postgres; grant create on schema public to d_t3m;
alter table public.quizzes owner to d_t3m
```

It runs inside the same test-only transaction, which part 30 aborts.

- **Required in the STOP message:** `STOP (Stage D state check)`, `Q1b owners` and
  `quizzes owner=d_t3m`. The last is the exact Q1b entry, so the case passes only if the ownership
  change reached Q1b.
- **Afterwards, D-T3m-x checks the database is unchanged:**
  - the schema report and the all-grantees ACL inventory equal the baseline (the inventory lists
    every role, so a leftover `d_t3m` or CREATE grant would show);
  - the exact Stage C check passes;
  - no `d_t3*` role exists.

This is a static correction. Whether it reaches Q1b is proven only by the next rehearsal.

## 3. R3a: rollback package correction

| Change | Detail |
|---|---|
| Rollback order (builder) | guard → **part 30** (exact Stage D state) → **part 50** (data check) → 41/42 → Phase 2 rollback body → … Before v4.2, part 50 ran before part 30 |
| Part 30, new **Q0** (first statement after `begin`) | Before any statement that names a Phase 2 object, it checks with `to_regclass`, `to_regprocedure` and `to_regrole` that every object part 30 names exists: the 14 tables, `admin_role_events_id_seq`, `bootstrap_admin(uuid)`, `revoke_admin(uuid, text)` and role `service_role`. If any is missing, it stops at once with `STOP (Stage D state check): Q0 required Stage D objects missing: <list>. This database is not in the Stage D state. Nothing was committed.` |
| Harness D-T16a | Requires `STOP (Stage D state check)`, `Q0 required Stage D objects missing` and `public.admin_allowlist`. A new D-T16a-x checks that the database is unchanged |
| Builder test | Expects the new order |

**Why this does not weaken any check:**
- When every object exists (any real Stage D database, and the apply file, where part 30 runs
  after Phase 2), Q0 finds nothing and every existing check Q1–Q11d runs exactly as before. Q0 only
  adds an earlier, clearer refusal.
- The data check (part 50) is unchanged and still runs before any destructive statement. On a
  database that is both in the wrong state and holds data, the state refusal now comes first;
  either way the rollback refuses and nothing is committed.
- D-T16 (one row per table, on a Stage D database) still expects `STOP (rollback data check)`. Part
  30 has no data checks, so it passes there and part 50 refuses.
- Part 10 (the Stage C check) is unchanged.

Q0 is checked statically: its `raise` is at line 75 of part 30, and the first statement naming a
Phase 2 object is at line 163.

## 4. Generated files

All 8 were rebuilt at `fa20480`. The byte-for-byte comparison with v4.1 is in `v4.2-static-checks.log`:
- **4 apply files:** each is the v4.1 file with the new part 30; nothing else differs except line 1.
- **4 rollback files:** each is the v4.1 file with the new part 30 moved before part 50, and the
  header line describing the order updated; nothing else differs except line 1.
- **Order in each rollback file:** guard notice at line 38, part 30 at line 70, part 50 at line 333.

The hashes are in the new `STAGE_D_HASH_REGISTER_V4_2.md`. The old register is unchanged apart from a
"superseded" banner.

## 5. Static check results (no database)

| Check | Result |
|---|---|
| Builder file tests | 147 passed, 0 failed |
| Parser (PostgreSQL 17) | 24 files OK, 0 failed |
| `bash -n` (harness, stack helper, builder, builder test) | OK |
| shellcheck `-S warning` (harness, stack helper, builder) | No warnings |
| Line 1 of the 8 files | Names `fa20480b8e8b`, no `+uncommitted` |
| Generated files equal a fresh build | 8/8 |
| v4.1 → v4.2 comparison | 8/8 as described in section 4 |
| No `docker exec -i`; no stdin heredoc loop; table rows 15/19/15 | OK |
| Phase 2 migration and rollback | Unchanged since v3 |
| Run 1 evidence | Unchanged since `a861fad` |

**Two corrections in the log**, both in my own check commands, not in the package. The log records
both, and the comparison script is appended to it.
1. The part-order check first passed a pattern beginning with `--` to grep without `-e`, and
   reported FAIL for the 4 rollback files.
2. The v4.1 comparison first assumed two newlines between parts, where the builder writes three.

## 6. Documents updated

- `STAGE_D_TEST_PLAN.md`: D-T3m, D-T16a, and the count cases.
- `STAGE_D_LOCAL_REHEARSAL.md`: the expected case IDs, including the `*-count` cases and D-T16a-x.
- `STAGE_D_SECURITY_DESIGN.md`: the assembled rollback order.
- `supabase/stage-d/README.md`: the part table.

## 7. Limitations

1. **Nothing in v4.2 has run.** R1, R2 and R3a are verified statically only. The next approved
   rehearsal, on both images, is the evidence.
2. The count cases guard the three table-driven loops, which were where cases could be skipped. The
   rest of the harness is straight-line code. A failure there stops the run with `SETUP FAILED`, or
   records a FAIL, rather than skipping.
3. Carried over: local results are not hosted validation; the limitations in
   `STAGE_D_V4_CHANGELOG.md` §7 still apply. G1–G4 remain pending.
