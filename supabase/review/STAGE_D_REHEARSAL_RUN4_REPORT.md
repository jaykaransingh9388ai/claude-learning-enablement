# Stage D local rehearsal, run 4 (v4.4): result report

**Outcome: both images PASSED every driver condition. 326 passed, 0 failed on each image, exactly the total derived in advance from the code. Driver exit code 0.**

**Scope:**
- This was a **local Docker rehearsal only**, using throwaway containers on 127.0.0.1. It is not Supabase validation.
- Nothing ran against hosted Supabase Development or Production.
- There were no Netlify changes, no administrator bootstrap, no merge and no deployment.

## 1. What was run

| Item | Value |
|---|---|
| Approval | Your approval of local Run 4 of the v4.4 package, 2026-12-12 |
| Reviewed commit | `dcb7467dc85498fd8625d83a0a5182ae975161d6` (HEAD, identical to the pushed branch); SQL sources `8c68b86f8cf2` |
| Working tree | Clean; `dev-run/` empty |
| Pre-checks | The 8 generated files and all source, tooling and log hashes equal `STAGE_D_HASH_REGISTER_V4_4.md`; run 1–3 evidence unchanged; no container, network or volume before the run |
| Command | `scripts/tests/run-stage-d-rehearsal.sh /home/user/clh-stage-d-rehearsal/run4` |
| Results folder | `/home/user/clh-stage-d-rehearsal/run4` (new, outside the repository) |
| Images | `supabase/postgres:17.12.0.002` (`0b64586fb841`), then `17.12.0.006` (`1fe65f641196`); `supabase/gotrue:v2.199.0` |
| Time | 2026-12-12 13:51:39Z to 13:55:08Z |

Nothing was changed for this run: no SQL, test expectations, test counts or tooling.

## 2. Driver result

| Image | Harness exit | Time | FAIL lines | RESULT | Harness `cleanup:` line | Exact-name cleanup | Verdict |
|---|---|---|---|---|---|---|---|
| 17.12.0.002 | 0 | 104 s | 0 | 326 passed, 0 failed | present | CLEAN | PASSED |
| 17.12.0.006 | 0 | 103 s | 0 | 326 passed, 0 failed | present | CLEAN | PASSED |

- No timeout, no SIGTERM and no forced termination occurred.
- The second image started only after the first had passed.
- Container, clh-network and volume counts were 0 before and 0 after.
- Both images produced the identical case list, with no duplicate IDs.

## 3. v4.4 results (identical on both images)

**Count checks:** `D-T2-count` 17, `D-T3-count` 27, and `S1`–`S4` `-D-T16-count` 15 each. Every planned case executed.

The full error message of each new case is in `<case>.out` in the archives. It names **only** the checks below:

| Case | Checks reported (full message) | Result |
|---|---|---|
| D-T2n | P3, entry `courses anon SELECT WITH GRANT OPTION` | PASS; D-T2n-x PASS |
| D-T2o | P5, entry `current_user_is_admin() anon WITH GRANT OPTION` | PASS; D-T2o-x PASS |
| D-T3t | Q3 and Q11c (`admin_role_events.reason PUBLIC SELECT`); **no Q11d, Q11b or Q11e** | PASS; -x PASS |
| D-T3u | Q2 (`courses anon SELECT WITH GRANT OPTION`) | PASS; -x PASS |
| D-T3v | Q3 (`profiles.display_name authenticated UPDATE WITH GRANT OPTION`) | PASS; -x PASS |
| D-T3w | Q5 (`verify_certificate(text) anon WITH GRANT OPTION`) | PASS; -x PASS |
| D-T3x | **Q11e only**: `admin_allowlist d_t3x INSERT` | PASS; -x PASS |
| D-T3x2 | **Q11e only**: `admin_role_events d_t3x2a DELETE WITH GRANT OPTION` (indirect chain) | PASS; -x PASS |
| D-T3y | **Q11e only**: `admin_role_events_id_seq d_t3y USAGE` | PASS; -x PASS |
| D-T3z | **Q11e only**: `bootstrap_admin(uuid) d_t3z EXECUTE` | PASS; -x PASS |

**SET ROLE premise.** No output on either image contains `premise not met`. In all four Q11e cases, therefore, all of the following held:
- `service_role` could switch to the test role (`pg_has_role … 'SET'` true);
- it did not inherit the role (`'USAGE'` false);
- the role held the privilege;
- `service_role` itself did not hold it.

Each was refused by Q11e alone, as designed.

**Grant-option undo.** `revoke grant option for …` restored the exact baseline: D-T2n-x and D-T2o-x passed.

**Unchanged-database checks.** All new `-x` cases passed:
- D-T2a-x … D-T2o-x (17);
- D-T2k-x and S1-D-T2j-x;
- the 60 per-table D-T16 `-x` cases (15 per stack);
- D-T15a2-x on all four stacks;
- D-T15a1-x on S3 and S4.

The existing checks also passed: D-T3*-x, D-T1e-x, D-T16a-x, D-T16-x, D-T17a-x and S5-D-T2-x.

**Unchanged from run 3:** all 224 v4.3 cases passed again. The two "not applicable" lines per image (S1/S2 D-T15a1) are as documented. Nothing was skipped.

**Decided build.** The selected build `opt1=yes opt2=yes` (S1) applied, passed every test, rolled back and re-applied identically (S1-D-T17d). It did this on both images.

## 4. Evidence (in `supabase/stage-d/rehearsal/`)

| File | SHA-256 |
|---|---|
| `run4-driver.log` | `1862e49302acc645933eae8a52cb78a0549de04f69394da24711f816da296610` |
| `run4-console.log` (driver console and exit code) | `64855ecaaa26f6136dee8c703fc05ca4b86492acc8889250f5c151142126d824` |
| `run4-17.12.0.002.stdout.log` | `cef31e30f056a69ad5921e2c4d9bd5265ed7a23e5e2a798b73ae156942b7cbfd` |
| `run4-17.12.0.002.stderr.log` | `b1171483fe064fff7bb4bcf84cff63d999129f1e040994a654f0208c14f2ad67` |
| `run4-17.12.0.002.exit` | `9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa` |
| `run4-17.12.0.002.cleanup-verification.txt` | `25644d5e9e1189631babcfbefa1f86402bd907fa2fa22af0b3d7726269c27dda` |
| `run4-17.12.0.002.tar.gz` (full per-test folder) | `448b0204bbf0c4129dd2a4bd3d8a5b893ea59836e26f4e3bf22d65309dc92147` |
| `run4-17.12.0.006.stdout.log` | `07a45dc70adf5601aa06c08627da5a38c43e034038d2c980f183650e80d03a9e` |
| `run4-17.12.0.006.stderr.log` | `65b68ac8c6afabe27faf340f78e26f65f9c9449a514601e0551bc2c837668c15` |
| `run4-17.12.0.006.exit` | `9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa` |
| `run4-17.12.0.006.cleanup-verification.txt` | `815d119d1da8a33d6778bb88525db2de1b041db707fc83e4bbb03466d80c9287` |
| `run4-17.12.0.006.tar.gz` | `6a43fa9ec295fccb3d96fb4877c8f172204521457144171c07bcafa80ee50b9a` |
| `run4-SHA256SUMS.txt` (every file of the archived copy) | `59e026c922bca05fb0a9a8358510ee5cf929726ae9c37c2046205907d5bb0b22` |

**Redaction.** In the archived copy only, the 16 local signup responses have their `access_token` and `refresh_token` values replaced by `[REDACTED]`.
- These were short-lived tokens from throwaway local auth containers that no longer exist.
- `run4-SHA256SUMS.txt` lists the redacted copy.
- The unredacted raw folder stays outside the repository.

**Earlier runs.** Run 1–3 evidence is unchanged.

**Docker.** The Docker daemon started for this run has been stopped. No container, network or volume remains.

## 5. Limits of this result

- **Local images only.** It proves the v4.4 package behaves as designed on local `supabase/postgres` images with a local GoTrue. It does **not** prove hosted Supabase behaviour: roles, memberships, platform grants and extension handling may differ there. Where they differ, the checks fail closed and commit nothing.
- **Stage C G1–G4 are still open.** They must be archived and reconciled before any hosted write (checklist line 4 before line 9).
- **Outside the checks:** Q11e covers only the 5 admin objects, and other roles' privileges remain outside the checks (`STAGE_D_ACL_COVERAGE.md` §5b).

**Next step:** independent review of this report (checklist line 6a). No hosted step is requested here.
