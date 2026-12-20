# Stage D closure package (before any hosted Development activity)

> **Version 1, 2026-12-12.** Prepared from files in this repository and the run 3 evidence. Nothing
> was executed to prepare it:
> - no Docker run, no database and no hosted query;
> - no SQL, test, generated file, migration or rollback was changed;
> - no Netlify, administrator, merge or deployment action.
>
> Every proposal below needs your separate approval before it is implemented.

## 0. Run 3 recorded as PASS — Local Rehearsal

| Item | Record |
|---|---|
| Status | **PASS — Local Rehearsal** (accepted after independent review, 2026-12-12) |
| Package | v4.3. Reviewed commit `2b6cb740b0b3`; SQL and generated files as in `STAGE_D_HASH_REGISTER_V4_2.md` |
| Images | `supabase/postgres:17.12.0.002` and `17.12.0.006`: 224 passed, 0 failed each; driver exit code 0; exact-name cleanup CLEAN |
| Evidence | `supabase/stage-d/rehearsal/run3-*`, `STAGE_D_REHEARSAL_RUN3_REPORT.md` (commit `f6d9ee0`) |
| Scope | Local only. It is **not** hosted Supabase validation |

Run 1 and run 2 evidence, and every earlier commit, are unchanged.

**Validity condition:** run 3 is valid for this exact package only. If any SQL part or generated file changes, for example through proposals P-1 or P-2 below, the changed package needs a new local rehearsal (run 4) before hosted use.

## 1. Stage C G1–G4: archival and reconciliation

**Status: open. It needs files only you have.** Nothing can be produced on my side without rerunning C3, and that is forbidden.

| Slot | What is needed | Where it goes | Status today |
|---|---|---|---|
| G1 | The C3 snapshot CSV you exported after C2 | `supabase/evidence/stage-c/c3_snapshot.csv` | Missing |
| G2 | The full console output of the C3 checker, including its two SHA-256 lines and `C3 OK (permissions: variant dxtm-defaults)` | `…/c3_checker_output.txt` | Missing (summary only in `BACKUP_RESTORE_EVIDENCE.md` 9.11) |
| G3 | The C1 → C3 schema comparison output, plus the C3 schema report CSV if you kept it | `…/c1_c3_schema_comparison.txt` (`…/c3_schema_report.csv`) | Missing (summary only) |
| G4 | Your confirmation, or correction, of the draft approval line in `BACKUP_RESTORE_EVIDENCE.md` 9.11, with the date | 9.11 | Draft awaiting you |

**How to close it (no database involved):**
1. Send or upload the files exactly as you have them. I commit them unedited under the names above.
2. I record their SHA-256 hashes in 9.11, as a new dated sub-entry. Earlier text is not changed.
3. I reconcile offline, without running any query. Each check is pass or fail:
   - G1/G2: the C3 hash printed by the checker equals the hash of `c3_snapshot.csv`, and the output ends `C3 OK (permissions: variant dxtm-defaults)`;
   - optional cross-check: `python3 -I scripts/check-stage-c-snapshots.py c3 <C1 csv> <C3 csv>` prints the same line. This reads files only;
   - G3: the three function fingerprints equal `STAGE_C_FINAL_AUDIT.md` §5:
     - `current_user_is_admin()` `21c04920…d6fe`;
     - `handle_new_user()` `cec40ff5…75a7`;
     - `set_updated_at()` `4d6804d5…a714`;
   - G3: every C1 → C3 difference is "only in B";
   - G4: your confirmation text is entered verbatim.
4. If all hold, Stage C is recorded as **closed: PASS WITH OBSERVATIONS** (F1–F9).

**If a file cannot be found:** it stays listed as missing and is never recreated. You would then decide whether to accept Stage C closure without it. The Stage D pre-flight (part 10) re-checks the exact C3 state for PUBLIC, anon and authenticated inside the Stage D transaction, before any change. That is a safety net, not a replacement for the archive.

**Checklist line 4 requires G1–G4 before D2 (line 9).**

## 2. Grant options for PUBLIC, anon and authenticated (Q2–Q5 / P3–P5)

### Finding (confirmed by reading the code)

| Check | Reads `is_grantable`? | Effect of a hidden `WITH GRANT OPTION` on an expected privilege |
|---|---|---|
| P3 / Q2 (table) | No | **Not detected.** The entry text (`courses anon SELECT`) is identical with or without the option |
| P4 / Q3 (column) | No | P4: detected, because any column grant fails there. Q3: **not detected** on the 4 expected column grants |
| P4 / Q4 (sequence) | — | Detected: any entry fails |
| P5 / Q5 (function) | No | **Not detected** on the expected EXECUTE grants |

PUBLIC cannot hold a grant option, so only `anon` and `authenticated` are concerned.

**Risk: low.** A grant option lets that role re-grant the privilege to other roles. The app reaches the database through the Supabase API, which cannot issue GRANT. None of the 22 functions runs a GRANT as the caller.

The exposure is therefore a **detection gap**: an unexpected state would not stop Stage D. It is not a known escalation path.

The Stage C migration grants no grant options, so a hosted grant option would mean someone changed privileges outside the reviewed files.

### Options

| Option | What changes | Cost |
|---|---|---|
| **P-1 (recommended): tighten** | In parts 10 and 30, append ` WITH GRANT OPTION` to the entry text when `is_grantable`, in P3, P5, Q2, Q3 and Q5. This is the same technique Q11a already uses. The expected lists stay exactly as they are, so a grantable entry no longer matches and the check fails. P4 and Q4 are unchanged. **No existing check is removed or loosened.** New negative cases (IDs to be assigned): one pre-flight case (D-T2) and three post-check cases (D-T3), one each for table, column and function, each with a `-x` unchanged-database check. The counts become D-T2 16 and D-T3 22; the new values are stated in the change log | Regenerate the 8 files, new hash register, builder and parser checks, **run 4** |
| P-1b | Only a read-only look: the D1 all-grantees inventory (checklist line 8) already marks every `grantable` entry, so a hosted grant option would be visible there | No package change, but relies on a person reading the inventory, and D1 is optional |
| P-1c | Accept and document as an observation | None |

**Recommendation: P-1.** It is a strict tightening, it uses an approach already reviewed in Q11a, and it closes the gap inside the fail-closed transaction itself rather than relying on a manual read.

## 3. SET ROLE coverage limitation

### What is not covered

TABLE-level privileges on the five admin objects that `service_role` could use only by running `SET ROLE` to a role it is a member of without inheriting (`inherit=false, set=true`).
- Q11a reads `service_role`'s own entries only.
- Q11b counts inherited privileges only.
- Q11c already closes this route for **columns**.

This is documented in three places:
- part 30, the Q11 header comment;
- `STAGE_D_ACL_COVERAGE.md` §5a;
- `STAGE_D_V4_1_CLARIFICATION.md` §3.

### Evidence from run 3

On both local images, the all-grantees inventory shows that `service_role` is a **member of no role**. Its only membership rows are roles that are members *of* it:
- `authenticator` (inherit=false, set=true);
- `postgres` (admin).

That is the reverse direction and does not give `service_role` anything. Locally, the gap has nothing to act on.

**Hosted: not known.** It would only be seen in the D1 inventory (read-only, optional, separate approval).

### Options

| Option | What changes | Cost |
|---|---|---|
| P-2a | Document only (current state); the D1 inventory reveals any membership | None |
| **P-2b (recommended)** | Add **Q11e**, the table-level twin of Q11c. Any table, sequence or function ACL entry on the five admin objects whose grantee is a role `service_role` is a member of (`pg_has_role(…, 'MEMBER')`, excluding `service_role`'s own entries, which Q11a checks) fails. It uses the same CASE guard as Q11c. New negative case: a role with SELECT on `admin_allowlist`, granted to `service_role` with `inherit false, set true`, plus its `-x` check. D-T3 count +1 | As P-1; best done in the same package version, so there is **one** run 4 |
| P-2c | Stricter: fail if `service_role` is a member of **any** role | Simpler, but could stop Stage D on a hosted platform membership that is harmless. Not recommended without D1 evidence |

**Recommendation: P-2b together with P-1.** It is narrow, it cannot fire on the observed local or expected hosted state (no memberships), and it removes the only documented Q11 gap.

## 4. D-OPT-1: decision and implications

**Status: undecided. It is checklist line 2, your decision.** The decision selects `--opt1=yes|no` for the D0 build.

| | D-OPT-1 = yes (recommended) | D-OPT-1 = no |
|---|---|---|
| Effect | Role-wide `alter default privileges for role postgres revoke execute on functions from public` | Nothing role-wide is changed |
| New functions by `postgres`, any schema | No PUBLIC EXECUTE until a migration grants it: closed by default | PUBLIC EXECUTE by default. Every future migration must revoke it itself, as Phase 2 §9 does |
| Existing functions, other roles' functions | Unaffected. Run 3: D-T12e, no existing function outside `public` changed; D-T12f, a `supabase_admin` function keeps PUBLIC EXECUTE | — |
| Extensions | Locally, D-T12g on both images: `pg_trgm` functions are owned by `supabase_admin`, so D-OPT-1 does **not** apply to them (`public_execute=true`). Hosted behaviour (supautils) is **not known** | — |
| Rollback | The rollback **keeps** the default: S1/S2 D-T17 "role-wide D-OPT-1 default kept". Removing it later needs its own approval and one statement | — |
| Mismatch protection | A rollback built with the other option refuses: S3/S4 D-T15a1 refused an opt1=yes rollback on an opt1=no database | Same |
| Main risk | A future function that needs PUBLIC EXECUTE fails visibly with `permission denied` until a grant is added. That is a safe failure | A future migration forgets to revoke PUBLIC EXECUTE: a silent exposure |

**Test status:** D-T1a/b, D-T12a–g, D-T15a1 and D-T17 passed on both images in run 3. The D-T12g observation is above, for your review, as `STAGE_D_OPT1_IMPACT.md` §4 requires.

**Recommendation (unchanged): yes.**

**Related decision, D-OPT-2 (line 3):** pinning `set_updated_at()`'s search_path. Also undecided, recommended yes (low value). Both options passed in run 3.

## 5. D-T3s: correction of my run 3 wording, and a focused Q11c test

### Correction

My run 3 report (`STAGE_D_REHEARSAL_RUN3_REPORT.md` §3) said D-T3s "was refused at Q3 column privileges". **That was incomplete, and it is the source of the "refused at Q3, not Q11c" reading.**

The post-check does not stop at the first problem. It collects every problem and raises **one** error listing them all.

The PASS line shows only the first ~110 characters of that error. The first item happens to be Q3.

The full error in `D-T3s.out` (both images, inside the run 3 archives) is:

```
STOP (Stage D state check): the result is not the expected Stage D state:
  Q3 column privileges: admin_role_events.reason PUBLIC REFERENCES; …(the 4 expected grants)
| Q11c service_role column privileges (direct, PUBLIC or via membership) on admin tables: admin_role_events.reason PUBLIC REFERENCES
| Q11d service_role effective column privileges on admin tables are not SELECT-only: admin_role_events.reason REFERENCES
```

The harness **requires** the Q11c texts (`Q11c service_role column privileges`, `admin_role_events.reason PUBLIC REFERENCES`) and the Q11d texts. They were present, so **Q11c's PUBLIC branch did report the grant in run 3**, together with Q3 and Q11d.

The committed run 3 report is left unchanged as a record; this section is its erratum.

### Is Q11c already tested on its own?

Yes, for the direct and membership branches:

| Case | Problems reported (full error) |
|---|---|
| D-T3r (column grant via a SET-only role) | **Q11c only** |
| D-T3p (direct column grant with grant option) | Q11c, Q11d |
| D-T3n (direct column UPDATE) | Q11c, Q11d (required texts) |
| D-T3s (PUBLIC column REFERENCES) | Q3, Q11c (PUBLIC), Q11d |

### Can a focused test of Q11c's PUBLIC branch be added?

- **Isolated from Q3: no, by design.** Q3 compares every PUBLIC column grant in `public` against an exact list, so any PUBLIC column grant on an admin table is also a Q3 problem. Making Q11c fire alone would mean weakening Q3, which I won't do. This limitation is documented here.
- **Isolated from Q11d: yes.** Proposed case D-T3t: `grant select (reason) on public.admin_role_events to public`.
  - `service_role` already has effective SELECT from its table grant, so Q11d has nothing to report.
  - Q3 and Q11c's PUBLIC branch both report `admin_role_events.reason PUBLIC SELECT`.
  - Required texts: `Q11c service_role column privileges` and `admin_role_events.reason PUBLIC SELECT`.
  - It has a `-x` unchanged-database check, and the D-T3 count goes up by 1.
  - This changes the harness only, not the SQL. It is not verified until run 4.

**Recommendation:** add D-T3t, and if you approve P-1/P-2b, in the same package version.

## 6. Proposed path, each step needing your approval

1. **You decide:**
   - P-1 (grant options);
   - P-2 (SET ROLE, Q11e);
   - D-T3t;
   - D-OPT-1 (line 2) and D-OPT-2 (line 3).
2. **You provide G1–G4.** I archive and reconcile them offline (checklist line 4).
3. If P-1, P-2b or D-T3t is approved, I build **v4.4**:
   - parts 10 and 30, and the harness;
   - regenerated 8 files;
   - a new hash register and change log;
   - static checks.

   It goes to your review, then **run 4** (local only, separate approval).
   - If all three are approved, the counts become D-T2 15 → 16 and D-T3 19 → 24 (P-1 +3, P-2b +1, D-T3t +1).
   - No existing case, expected text or check is removed or changed.
4. Only after that would I propose checklist line 7 (D0 local build) and the hosted steps, each with its own approval.

If you decline P-1, P-2b and D-T3t, run 3 stands as the rehearsal of the final package. Steps 3 and 4 are skipped, and the open points stay documented as observations.

## 7. Still out of scope here

Each of these needs its own approval:
- hosted Supabase SQL of any kind, including read-only D1;
- Netlify;
- administrator bootstrap (Stage E);
- merge;
- deployment;
- Production.
