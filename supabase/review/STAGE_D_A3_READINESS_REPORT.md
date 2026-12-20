# Stage D A3: readiness report (for approval; not executed)

> **2026-12-12. Documentation only.**
> - Nothing has been executed.
> - A3 is a separate approval gate: **D1a and D1b are not run until the owner explicitly approves A3.**
> - A3 approval does not authorise A4 (D2).
> - **Authoritative procedure:** `STAGE_D_A3_EXECUTION_PACKAGE.md`, revision 2, which has been accepted. This report summarises it and adds the isolation status; it changes nothing in the package.
> - Labels used: **Observed**, **Interpretation** and **Recommendation**.

## 1. Scope

| Step | Purpose | Writes? |
|---|---|---|
| **D1a** | Guarded Development identity check. Inside `begin; … rollback;`, one read-only `DO` block checks:<br>• the expected reference is not Production;<br>• the marker `clh_env.environment_marker` has exactly 1 row: `development` / `efvgqmkjscwwmosathan`;<br>• the cluster identifier equals the one recorded at Stage B | No. The parser shows 3 statements: BEGIN, DO, ROLLBACK |
| **D1b** | Read-only ACL inventory: one `WITH … SELECT` over the system catalogs, 5 columns (`category, object, grantee, privilege, note`) | No. A single SELECT, no transaction control |

Project: **Development `efvgqmkjscwwmosathan` only.** There is no Production access.

## 2. Exact files and hashes

Re-verified on 2026-12-12 from the repository: **Observed**, all match the package.

| File | Lines | SHA-256 |
|---|---|---|
| D1a `supabase/stage-d/a2-build/check-efvgqmkjscwwmosathan.sql` (commit `3a6802b`) | 68 | `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852` |
| D1b `supabase/reports/acl_inventory_all_grantees.sql` | 81 | `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800` |
| Offline checker `scripts/tests/check-d1b-acl-export.py` v2 | — | `9a65a60f983d97511ead1849c3d574e3931310e1d695f5093a43e3dfda2ae544` |
| Reference `supabase/stage-d/a3-package/D1b-local-reference-stage-c.acl.tsv` | 520 rows | `ccca34b0655e8f0f10e021818176f251643e7d8a9cc270bbbd9834db4f9628f3` |
| Checker self-test log v2 | — | `19569aac03bb4af4927ced4665d6baf6fad37f2e9132abadb0754855f7005393` |

Download links are commit-pinned: package §4.2. Check the hashes on your computer before pasting (package §4.3).

## 3. Expected output and validation criteria

| Step | Pass | Validation afterwards |
|---|---|---|
| D1a | `Success. No rows returned`, no error. The `GUARD PASSED` notice is not displayed by the SQL Editor (H7) | Screenshot showing the result, the address bar with `efvgqmkjscwwmosathan` and the time |
| D1b | A grid of rows in 5 columns, no error, not truncated. The local reference has 520 rows; the hosted count may differ, and a different count alone is not a failure | Unedited CSV export, checked offline with checker v2 against the reference:<br>• **B1** format, with the export-format exception counted (§7a);<br>• **B2** `service_role` is a member of no role;<br>• **B3** API-role privileges on public objects equal the reference exactly (19 rows);<br>• **B4** no grant option held by an API role;<br>• **B5** public objects equal the reference (8 tables, 3 functions);<br>• **B6** no CREATE on `public` for API roles.<br>Other rows are listed as INFO only |

**A3 passes only if:**
- both hashes match;
- the address check passes;
- D1a passes;
- D1b exports 5-column rows;
- B1 to B6 all pass.

## 4. Execution sequence (package §5)

1. Open the Development project **from the project list**, then SQL Editor. The address must contain `/project/efvgqmkjscwwmosathan` and the name must be `Claude-learning-hub-dev`. Otherwise, **stop**.
2. Open a new empty tab; role `postgres`.
3. Paste D1a. The first line names `efvgqmkjscwwmosathan`; the last line is `rollback;`.
4. Make sure nothing is highlighted, then click Run.
5. Read the result. Capture the evidence.
6. **Only if D1a passed:** open a new empty tab in the same project. Set the result limit to none, if the editor offers one.
7. Paste D1b. The first line is `-- Claude Learning Hub: ALL-GRANTEES privilege inventory (read-only).`
8. Make sure nothing is highlighted, then click Run.
9. Note the row count.
10. Export the CSV, unedited.
11. Stop. Run nothing else.

## 5. Stop conditions (package §6)

Stop and report, without running anything further, if:
- the address is wrong, or shows `mxnwudtbfzytphxkcsvv`: stop **before pasting**;
- a hash differs;
- the first or last line differs after pasting;
- D1a raises `GUARD STOP:` or any other error, or returns rows: **D1b is not run**;
- a destructive-operation warning appears: **cancel**;
- D1b errors, returns zero rows, has other than 5 columns, or is limited or truncated;
- the connection is lost or the result is unclear.

After the offline review: if B2 to B6 fails, A3 does not pass. **Stop before A4.**

## 6. Evidence to capture after execution

- The two hash outputs from your computer.
- The D1a screenshot: result, address bar and time. Note the UTC time.
- The D1b row count and the **unedited CSV**.
- A statement that nothing else was run.
- No keys or passwords. If a screenshot shows your email, hide it before sharing.

The reviewer then runs checker v2 offline and writes the A3 results report for independent review.

## 7. Isolation status and its effect on A3

**Observed** (see the consolidated assessment in `STAGE_D_A3_ISOLATION_CHECKS_RECORD.md`):
- **Pass:** N-1, N-2, N-3 and N-4c.
- **Pending:** N-4a (conflicting user count), N-4b (review point), N-4d (coverage and caller limitations) and N-6.
- **N-5:** provisional pass for the repository scope only.
- **No Fail.**

**Interpretation**
- Package §4a: N-1 to N-6 are "recommended" before A3, but "not needed for A3's safety". D1a and D1b change nothing, whatever traffic or users exist.
- The open items all block **A4**, not A3. If users do exist, D1a and D1b are unaffected, and D2 would refuse (part 10).

## 8. Readiness recommendation

**Recommendation:** A3 is **ready to be presented for your approval**.
- The files, hashes, checker and procedure are unchanged from the accepted package and re-verified.
- No isolation result contradicts running a read-only check.
- Whether and when to approve A3 is your decision.

Two options:
- **(a)** approve A3 now, while N-4a, N-4b, N-4d, N-5 and N-6 continue in parallel before A4;
- **(b)** close the open N items first, then approve A3.

Either way, **A4 remains blocked until:**
- N-1 to N-6 all pass;
- N-4a and N-4d are repeated immediately before D2;
- the A3 results are independently reviewed.
