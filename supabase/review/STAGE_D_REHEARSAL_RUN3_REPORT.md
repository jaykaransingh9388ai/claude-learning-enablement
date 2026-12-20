# Stage D local rehearsal, run 3 (v4.3): result report

**Outcome: both images PASSED every driver condition. 224 passed, 0 failed on each image. Driver exit code 0.**

This was a **local Docker rehearsal only**, using throwaway containers on 127.0.0.1. It is not Supabase validation: nothing ran against hosted Supabase Development or Production. There were no Netlify changes, no administrator bootstrap, no merge and no deployment.

## 1. What was run

| Item | Value |
|---|---|
| Approval | Your approval of the v4.3 local rehearsal, 2026-12-12 |
| Reviewed commit | `2b6cb740b0b36ee7c8c2dc4a2340f2773d64f365` (HEAD, identical to the pushed branch) |
| Working tree | Clean before the run; `dev-run/` empty |
| Command | `scripts/tests/run-stage-d-rehearsal.sh /home/user/clh-stage-d-rehearsal/run3` |
| Results folder | `/home/user/clh-stage-d-rehearsal/run3` (new, outside the repository) |
| Images | `supabase/postgres:17.12.0.002` (`0b64586fb841`), then `supabase/postgres:17.12.0.006` (`1fe65f641196`); auth `supabase/gotrue:v2.199.0` |
| Driver limits | 300 s wait after SIGTERM; 5,400 s run limit per image |
| Start and end | 2026-12-12 13:23:20Z to 13:26:29Z |

Pre-run checks:
- Harness, driver, driver test and stack helper hashes equal the v4.3 change log.
- The 8 generated files equal `STAGE_D_HASH_REGISTER_V4_2.md`.
- Run 1 and run 2 evidence hashes are unchanged.
- No container, network or volume existed before the run.

Inside the harness, check L0 rebuilt all files from the clean commit `2b6cb740b0b3`. The 8 Stage D files equal the reviewed copies, except for line 1.

Nothing was changed for this run: no SQL, test expectations, test counts or tooling.

## 2. Driver result (`run3-driver.log`)

| Image | Harness exit | Time | FAIL lines | RESULT line | Harness `cleanup:` line | Exact-name cleanup | Verdict |
|---|---|---|---|---|---|---|---|
| 17.12.0.002 | 0 | 90 s | 0 | 224 passed, 0 failed | present | CLEAN | PASSED |
| 17.12.0.006 | 0 | 98 s | 0 | 224 passed, 0 failed | present | CLEAN | PASSED |

- There was no timeout, no SIGTERM and no forced termination.
- The second image started only after the first had met all five conditions.
- Container, clh-network and volume counts were 0 before and 0 after.

## 3. Coverage on each image (identical case list on both images)

| Section | Configuration | PASS |
|---|---|---|
| L0 | build check | 1 |
| S1 | (a) dxtm-defaults, opt1=yes, opt2=yes, plus all shared negative tests | 102 |
| S2 | (a) opt1=yes, opt2=no | 39 |
| S3 | (a) opt1=no, opt2=yes | 39 |
| S4 | (a) opt1=no, opt2=no | 39 |
| S5 | (b) Supabase defaults | 4 |
| **Total** | | **224** |

### Count checks

- `D-T2-count`: all 15 planned cases executed.
- `D-T3-count`: all 19 planned cases executed.
- `S1`–`S4` `-D-T16-count`: all 15 planned cases executed in each stack.

### Previously skipped or failed cases now executed and passing

- **D-T2, skipped in run 1:** D-T2g2, D-T2h1, D-T2h2, D-T2i1, D-T2i2, D-T2l and D-T2m all ran. D-T2l-b passed as well.
- **R4 (D-T2h2):** D-T2h2-x passed. `set_updated_at()` was restored byte-identical and the exact Stage C state held before the next row.
  - D-T2i1, the run 2 failure, then passed together with its `-x` check.
- **R2 (D-T3m):** the post-check refused at Q1b owners, and D-T3m-x found the database unchanged.
- **R3a (D-T16a):**
  - The rollback stopped with `STOP (Stage D state check): Q0 required Stage D objects missing: public.admin_allowlist, …`.
  - D-T16a-x found the database unchanged, in the exact Stage C state.
- **Grant-option and column negatives** were all refused, each followed by a passing `-x` check that the database was unchanged:
  - D-T3o was refused at Q11a.
  - D-T3p and D-T3r were refused at Q11c.
  - D-T3s (`grant references (reason) … to public`) was refused at Q3 column privileges.

### Planned "not applicable" cases

There are 2 "not applicable" lines per image, both planned:
- S1-D-T15a1 and S2-D-T15a1: an opt1=no rollback on an opt1=yes database checks nothing about D-OPT-1, as documented in the test plan.

There are no skips.

### D-OPT-1

D-OPT-1 was applied and rolled back only in the disposable local databases: S1, S2, and the refusal checks in S3 and S4.

## 4. Evidence preserved (in `supabase/stage-d/rehearsal/`)

| File | SHA-256 |
|---|---|
| `run3-driver.log` | `3e609758eeb7af2225ef9369a919dd1c351ab498520998f180091fe2357b723b` |
| `run3-console.log` (driver console + exit code) | `f62a64595201af620326a24801ce07c643254d8b5697835a46a066f59a443255` |
| `run3-17.12.0.002.stdout.log` | `da591c87187512edbde1a38797a45b80ee019c4e5b36ee967e5b75adcf07b22d` |
| `run3-17.12.0.002.stderr.log` | `4bf18718f17de7a69a82a366c7456ebe2700bb52c8f1f7fe95dff0019d3fdd13` |
| `run3-17.12.0.002.exit` | `9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa` |
| `run3-17.12.0.002.cleanup-verification.txt` | `b51b01c1ed86f1c9bbf917cdc296083d42cf630bc4c029d4626376edab288270` |
| `run3-17.12.0.002.tar.gz` (full per-test folder, 1,000+ files) | `c94f882b1bb5e99a2215a38f91dbf57b86d9f82a35afae758dfd0bd77335feef` |
| `run3-17.12.0.006.stdout.log` | `be7a6ca0c6767b85dd2173c212ef2bf14c1c8064efd0bad8d2ba9531a818a635` |
| `run3-17.12.0.006.stderr.log` | `5ebd13f5a5c396b7bfae7862b8b89b1196c699061d802e39ff26ce6a9335f7ad` |
| `run3-17.12.0.006.exit` | `9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa` |
| `run3-17.12.0.006.cleanup-verification.txt` | `0b9e37aff62f52c3ec8fec1bb41a123740888d526633d8e575a041adadbb5de7` |
| `run3-17.12.0.006.tar.gz` | `09dc86829fec653b796074542b90860ab5e1d1dcc35eba74585559edc099568a` |
| `run3-SHA256SUMS.txt` (every file of the archived copy) | `02d709cc2c88458b1b2bb4f4b7f0a2cbf64d4b5dd5761388c336abe6207d4400` |

**Redaction.** In the archived copy only, the 16 local signup responses (`S*-signup*.json`) have their `access_token` and `refresh_token` values replaced by `[REDACTED]`.
- These were short-lived tokens from throwaway local auth containers that no longer exist.
- `run3-SHA256SUMS.txt` lists the redacted copy.
- The unredacted raw folder stays outside the repository in `/home/user/clh-stage-d-rehearsal/run3`.

**Earlier runs.** Run 1 and run 2 evidence is unchanged: same hashes, and git shows no difference.

**Docker.** The Docker daemon started for this run has been stopped. No container, network or volume remains.

## 5. Limits of this result

- This proves the package behaves as designed on local `supabase/postgres` images with a local GoTrue. It does **not** prove hosted Supabase behaviour, which can differ in roles, extensions, platform-managed grants and event triggers.
- Open items that this run does not change:
  - G1–G4 from Stage C are still pending.
  - The grant-option checks in Q2–Q5 (P3–P5) for anon and authenticated are not checked; this is an open observation awaiting your decision.
  - Table-level privileges reachable only through SET ROLE are outside Q11, as documented.
  - The missing `cleanup:` line in run 2 remains unexplained. In run 3 the line was present on both images, captured in stderr through the new driver.

Next step: independent review of this report and evidence. No further stage is requested here.
