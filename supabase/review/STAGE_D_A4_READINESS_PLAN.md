# Stage D: A4 readiness plan (O-3 to O-9)

> **CURRENT STATUS, 15 December 2026 (O-7 and O-8 closed – PASS WITH OBSERVATIONS; R-G3-2 renewal with amendment effective; documentation previously reconciled after the Step 7.4 closure on 14 December 2026). This supersedes the 2026-12-12 notes below for current status; those notes, the dated notes and records below, and the Step 1 snapshot are kept as history.** *(Until 15 December 2026 this heading read "CURRENT STATUS, 2026-12-14 (documentation reconciled after Step 7.4 closure)".)*
> - **CLOSED:** O-1 (resolved), O-2, O-3 (PASS), O-4 (PASS), O-5 (PASS WITH OBSERVATIONS), O-6 (PASS, owner's Option C commitment), O-7 (**CLOSED – PASS WITH OBSERVATIONS**, 15 December 2026, owner's explicit closure decision; F-7.2-1 OPEN and NOT RISK-ACCEPTED, historical OAuth usage UNVERIFIED; U-2 OPEN and UNVERIFIED; both carried forward; see the O-7 closure record), O-8 (**CLOSED – PASS WITH OBSERVATIONS**, 15 December 2026, owner's explicit closure confirmation; restrictive `service_role` design (Option (a)) remains accepted; see the O-8 closure record).
> - **OPEN:** *(O-7 was listed here as OPEN until 15 December 2026; it is now CLOSED – PASS WITH OBSERVATIONS, see the line above. The O-7 details that follow are kept as history.)* O-7 (in progress: 7.1 CLOSED PASS; 7.2 CLOSED PASS WITH OBSERVATIONS; 7.3 CLOSED PASS WITH OBSERVATIONS; F-7.2-1 OPEN (historical usage unverified); 7.4 CLOSED – PASS WITH OBSERVATIONS (14 December 2026, owner's decision, Option A; not a risk acceptance; F-7.2-1 OPEN and NOT RISK-ACCEPTED, U-2 OPEN, both carried forward): 7.4-1 PASS WITH OBSERVATIONS, S-1 CLOSED PASS WITH OBSERVATIONS on the owner's risk acceptance, S-2 CLOSED – PASS WITH OBSERVATIONS (owner's closure confirmation dated 14 December 2026; Option A acceptance 13 December 2026; safeguards owner-reported, not independently verified; previously OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING), G-2 CLOSED PASS WITH OBSERVATIONS (owner-observed, not independently verified), G-3 CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS (14 December 2026; R-G3-1 accepted; Development only; R-G3-2: Previous conditional acceptance ceased at the O-8 decision on 14 December 2026. Renewed with amendment: owner approval 15 December 2026; fresh owner confirmations of C1, C2 and C4 15 December 2026; EFFECTIVE from 15 December 2026 (provisional Medium; Development only; mandatory reassessment at O-9).), G-4 CLOSED – CONCLUDED WITH LIMITATIONS (14 December 2026; organisation Audit Logs unavailable on the Free plan; G-4.2 not performed)),
> - **Commit `67fbf8a` (`IMPLEMENTATION_STATUS.md` wording correction):** accepted by the owner as PASS WITH DOCUMENTED EVIDENCE LIMITATION. The complete diff attachment could not be independently inspected in ChatGPT. O-8 (*now CLOSED – PASS WITH OBSERVATIONS, 15 December 2026, see the CLOSED line above; the following is kept as history:* Owner decision recorded on 14 December 2026: Option (a) accepted. O-8 remains OPEN pending documentation and formal closure. R-G3-2: Previous conditional acceptance ceased at the O-8 decision on 14 December 2026. Renewed with amendment: owner approval 15 December 2026; fresh owner confirmations of C1, C2 and C4 15 December 2026; EFFECTIVE from 15 December 2026 (provisional Medium; Development only; mandatory reassessment at O-9).), O-9 (pre-D2 repeats; performed only immediately before a proposed D2 session).
> - **A4/D2: NOT AUTHORISED.** Closing O-7 and O-8 makes A4 ready to be *considered*; A4 then needs the owner's separate explicit approval, and D2 needs a further separate approval after O-9.
> - **Retained observations and limitations:** checker B3 FAIL and the `implicit` annotation; the unavailable original D1a execution screenshot; the O-5 observations; the Stage C G1–G3 evidence limitations (carried into the final report, Step 5).

> **2026-12-12. Documentation only. A4/D2: NOT AUTHORISED.**
> - A3 is CLOSED: accepted as PASS WITH DOCUMENTED OBSERVATION (results report revision 2.6, §9).
> - This plan sets out how each A4 prerequisite can be closed with evidence. Items are worked through **one at a time**, starting with O-3.
> - Closing every item makes A4 **ready to be considered**. It does not approve A4, and A4 approval is not D2 execution.
> - **Boundaries:** no SQL; no Supabase, sign-up, Netlify or GitHub change; no Production access; no D2, D3, D4 or rollback; no change to approved SQL, checkers or reference files; no credentials requested or stored.

## Step 1: repository status, confirmed 2026-12-12 (commit `a24cbed`)

> **Historical snapshot, superseded 2026-12-13.** This table records the position at commit `a24cbed`. Its row "O-3 to O-9 open" is no longer current: O-3 to O-6 have since closed. See the current-status note at the top and Step 1a.

| Point | Confirmed in |
|---|---|
| A3 CLOSED | Results report revision 2.6 §9; register header; checklist current-status note; `IMPLEMENTATION_STATUS.md` |
| O-1 resolved; O-2 closed | Register rows O-1 and O-2 |
| O-3 to O-9 open | Register rows O-3 to O-9 |
| B3 FAIL preserved | Results report header and §3 |
| D1a screenshot limitation disclosed | Results report §2a and §9; checklist |
| A4/D2 NOT AUTHORISED | All four documents |

## Step 1a: repository status, confirmed 2026-12-13 (reconciliation after O-6 closure)

| Point | Confirmed in |
|---|---|
| A3 CLOSED (PASS WITH DOCUMENTED OBSERVATION) | Results report revision 2.6 §9; register header; checklist; `IMPLEMENTATION_STATUS.md` |
| O-1 to O-6 CLOSED | Register rows O-1 to O-6; outcome notes in Step 2 |
| O-7 to O-9 OPEN | Register rows O-7 to O-9 |
| B3 FAIL and `implicit` observation preserved | Results report header, §3 to §5 |
| D1a screenshot limitation disclosed | Results report §2a and §9; checklist |
| O-5 observations accepted and disclosed | Register row O-5; Step 2, O-5 outcome |
| Stage C G1–G3 limitations to be carried into the A4 report | Register header; Step 5 below; source: `STAGE_C_FINAL_AUDIT.md` §8 |
| A4/D2 NOT AUTHORISED | All four documents |

## Step 2: per-item plan

### O-3: N-4a, Development user count

> **Outcome (2026-12-12): CLOSED: PASS, on the owner's confirmation and acceptance (not independently verified by Claude).**
> - Users page: no rows; search empty; footer "Total: 10 users (estimated)", whose tooltip says the value is an estimate that may not be accurate.
> - Table Editor → `auth.users`: empty, 0 records.
> - The owner accepted that the 10 is an estimate and that both views showed no actual users.
> - The D2 P9 fail-closed safeguard is retained, and N-4a is repeated before D2 (O-9).

| | |
|---|---|
| **Known** | Authentication → Users shows "No users in your project", with no search or filter. The same page's footer shows "Total: 10 users (estimated)" (E-5) |
| **Unresolved** | Which one is right. The empty-state message lists actual users; "estimated" suggests a database statistic, which can be out of date (for example after test users were deleted). Not proven |
| **Why it matters** | D2 requires an empty `auth.users`. Its part 10 (P9) refuses and commits nothing if any account exists. A user would also mean the project is not in the exact Stage C state, or is in use |
| **Owner's instructions** | Look-only, in two views (see the chat guide for the exact steps):<br>(1) Users page again, after the page's refresh button, plus the tooltip text of the "?" next to "Total";<br>(2) Table Editor → schema `auth` → table `users`, if the dashboard offers it, which lists actual rows |
| **Evidence** | Screenshots showing the project name or address, the page, and the empty state or rows; the tooltip text; the date and time |
| **PASS** | Both views show no user rows, with no filter applied, and the "estimated" figure is shown or explained to be an estimate. Plus the owner's acceptance that the estimate is a statistic, with D2 P9 as the fail-closed backstop |
| **FAIL** (stop before A4) | Any user row is visible in either view |
| **PENDING** | A view is unavailable or unclear, or the views disagree in a way that cannot be explained. Option then: a separately approved read-only exact count (not proposed now) |

### O-4: N-4b, sign-up and Confirm email

> **Outcome (2026-12-12): CLOSED: PASS, on the owner's decision, Option A:** "Retain sign-up and Confirm email ON, relying on the fail-closed safeguards."
> - Settings: sign-up ON, Confirm email ON, manual linking OFF, anonymous sign-ins OFF.
> - No setting was changed.
> - Any unexpected registration in the controlled window triggers the fail-closed safeguards.
> - No configuration change without separate explicit approval.

| | |
|---|---|
| **Known** | "Allow new users to sign up": On; "Confirm email": On; manual linking and anonymous sign-ins: Off (E-7). The Development project ID is public (E-27). No Development key was found in the repository |
| **Unresolved** | The owner's decision on whether sign-up may stay on during D2–D4 |
| **Why it matters** | A sign-up before D2 makes D2 refuse (safe, but blocks). A sign-up during D2–D4 makes the rollback refuse, by design |
| **Owner's instructions** | No new check. A decision: (a) accept as is, relying on the fail-closed refusals and on N-6; or (b) a separately approved proposal to turn sign-ups off for D2–D4 |
| **PASS** | Decision (a) recorded, or (b) approved and evidenced later |
| **PENDING** | No decision yet |

### O-5: N-4d, API Gateway and Auth logs

> **Outcome (2026-12-13): CLOSED, PASS WITH OBSERVATIONS, on the owner's explicit acceptance; not independently verified by Claude.**
> - Step 5.3, reported by the owner: API Gateway pathname `rest/v1`, `auth/v1/recover` and `auth/v1/user`: **no results**. The window total, exact times and time zone were not reported.
> - Together with R-1 to R-5 below: no FAIL condition was observed.
> - **Observations accepted by the owner:** caller not shown; time zone not reported; incomplete historical (2026-12-12) review; Auth log does not record every call; point-in-time check.
> - Owner's statement (verbatim, excerpt): "I have reviewed and accept the O-5 evidence and its documented limitations. [...] I accept the documented limitations regarding caller identification, time-zone information, incomplete historical logs, Auth log coverage and the point-in-time nature of the checks. I approve closing O-5 as PASS WITH OBSERVATIONS, strictly for the Stage D readiness review. This acceptance does not authorise D2, SQL execution, Supabase configuration changes, Production activity, deployment or rollback."
> - O-9 still repeats N-4d immediately before D2.
>
> **Status update (2026-12-13, superseded by the outcome above): STILL OPEN. Not closed; it needs one more look-only check (step 5.3) and the owner's explicit acceptance.** See "O-5 evidence, 2026-12-13" below.
>
> **Status (2026-12-12): IN PROGRESS.** Guided one step at a time.
> - The earlier observations (121 API Gateway entries loaded, about 24 inspected; 7 Auth entries loaded, 5 inspected) are **historical observations, not a completed validation**.

#### O-5 evidence, 2026-12-13 (owner's reported observations; not independently verified by Claude)

The owner reported these on 2026-12-13, from the Development project's Logs pages, each for a selected 24-hour window. The exact window start and end times, the display time zone and the API Gateway total for the window were not reported. Claude did not see screenshots for this record and did not access Supabase.

| # | Where | Filter | Reported result |
|---|---|---|---|
| R-1 | Auth logs | none (24-hour window) | **11 entries, all HTTP 200, all `GET /admin/custom-providers`** |
| R-2 | API Gateway | Status **not equal to 200** | **No results** |
| R-3 | API Gateway | Pathname `auth/v1/health` | **16 entries, all HTTP 200** |
| R-4 | API Gateway | Pathname `auth/v1/signup` | **No results** |
| R-5 | API Gateway | Pathname `auth/v1/token` | **No results** |

**What the evidence shows (observed, as reported)**
- **No non-200 response in the window (R-2).** A filter applies to the whole window, so this removes the need to scroll through every entry. It replaces the earlier "about 97 entries not seen" gap **for errors and failures**.
- **The pathname filter matches request paths (R-3).** It returned 16 health entries. This resolves the earlier gap "search not confirmed to match paths" **for the pathname filter**. The 2026-12-12 searches (`rest/v1`, `signup`, `token`) used the search box and remain unproven history.
- **No sign-up request (R-4) and no token request (R-5) reached the API Gateway in the window.** The app's own code calls these two paths for sign-up (`auth.signUp`) and sign-in (`auth.signInWithPassword`).
- **The Auth service logged only dashboard-type calls (R-1):** 11 successful `GET /admin/custom-providers`. No sign-up, sign-in, token, recovery or user event appears in it.

**Assumptions (not evidenced)**
- That the 11 `/admin/custom-providers` calls came from the owner's own dashboard browsing (for example the Authentication pages). The caller is not shown in the logs.
- That the "not equal to 200" filter is applied by the log query to the whole window, not only to entries already loaded on screen. This is how the Logs Explorer normally works, but it was not separately demonstrated.
- That the filter was applied to the same 24-hour window as R-3 to R-5.

**Limitations**
- **Historical, retained:** the 2026-12-12 review saw only about 24 of 121 API Gateway entries and 5 of 7 Auth entries, and its searches were not proven. That review remains a **historical observation, not a validation**; R-1 to R-5 cover a later window.
- **The Auth log is not a complete request log.** It shows 11 entries, but the gateway shows 16 health calls to the Auth service in the window, so the Auth log does not record every call (health checks at least). R-1 corroborates, but does not replace, the gateway checks.
- **The caller is not shown, and the display time zone was not reported.**
- **Each check covers only its own 24-hour window.** It says nothing about activity at D2 time; O-9 repeats it immediately before D2.

**Not yet covered at the time: the remaining check (step 5.3).** *(Covered on 2026-12-13; see the O-5 outcome above.)*
- **`/rest/v1/` with the proven pathname filter.** This is a PASS criterion ("no `/rest/v1/` request"). Its only evidence so far is the unproven 2026-12-12 search box result. The app reads and writes data through `/rest/v1/`, so it is the most likely sign of the live site or a local build reaching Development.
- **Recommended in the same step**, because the app's code also calls them: pathname `auth/v1/recover` (password reset, `auth.resetPasswordForEmail`) and `auth/v1/user` (the signed-in user lookup).

**Assessment at the time: OPEN.** *(Superseded on 2026-12-13 by the O-5 outcome above: CLOSED, PASS WITH OBSERVATIONS.)*
- On the evidence so far, nothing points to a FAIL condition.
- If step 5.3 shows no results and the owner explicitly accepts the limitations above, the expected outcome is **PASS WITH OBSERVATIONS**. The observations would be: caller not shown, time zone not reported, the historical incomplete review, the Auth log's incomplete coverage, and the check being point-in-time.
- **Not PASS outright:** the item relies on the owner's reported observations, with no caller attribution.
- **O-5 is not closed until the owner gives explicit acceptance.**

| | |
|---|---|
| **Known** | API Gateway: 121 results loaded, about 24 seen, all status 200, administrative and health paths only. Searches `rest/v1`, `signup` and `token`: no results. Auth: 7 loaded, 5 seen, all INFO. No error seen. Caller never shown |
| **Unresolved** | About 97 API Gateway and 2 Auth entries not seen; the search not confirmed to match paths; the caller and time-zone limitations not yet accepted |
| **Why it matters** | It shows whether anything other than dashboard-type traffic reached Development |
| **Owner's instructions** | Look-only:<br>• in each log page, use the Status filter for anything other than 200, or the download button;<br>• search `health` (it should return entries, which proves the search matches paths);<br>• Auth: "Load older" to the end.<br>Then accept or reject the caller and time-zone limitations |
| **PASS** | No sign-up, sign-in or token event; no `/rest/v1/` request; nothing from the live site; no error; the search proven to work; limitations accepted |
| **FAIL** (stop) | Any of those events or requests |
| **PENDING** | Coverage still incomplete |

### O-6: N-5, the owner's computer

> **Outcome (2026-12-13): CLOSED, PASS, on the owner's explicit acceptance of Option C.** This is an owner commitment, not a verification; the existence of a local `.env` was not established.
> - Owner's statement (verbatim): "I confirm that I will not run `npm run dev` or start any local copy of the Claude Learning Hub application from the commencement of D2 until D4 has been completed and reviewed. If anyone assists me with this project, I will ensure that the same restriction is followed."
> - The commitment is re-confirmed at the O-9 pre-D2 checks. The live website (Production) is not covered by it; N-1 to N-3 in O-9 check that again.
> - The acceptance authorises no SQL execution, Supabase configuration change, Production activity, deployment or rollback.

| | |
|---|---|
| **Known** | The repository has never tracked a real `.env` file and holds no key (E-22) |
| **Unresolved** | The owner's own computer |
| **Why it matters** | A local `.env` pointing at Development would let a local `npm run dev` send traffic to Development during D2–D4 |
| **Owner's instructions** | A statement: no local copy of the repository; or the package's search found nothing; or no `npm run dev` until D4 is reviewed |
| **PASS** | Any one of those statements |
| **PENDING** | None given |

### O-7: N-6, access and key holders

> **O-7 closure (15 December 2026): CLOSED – PASS WITH OBSERVATIONS, on the owner's explicit closure decision (D-5). This supersedes the O-7 status notes that follow, which are kept as history.**
>   1. **Closure conditions** (step 7.4 outcome, item 6): (a) the PASS criterion ("No unexplained token or integration; MFA status recorded; the statement given") assessed as a whole: met, owner-confirmed (D-1); (b) the review condition ("An unknown token or integration, or keys shared, means review before A4"): triggered and addressed, owner-confirmed (D-2); (c) the owner's explicit closure decision: given (D-3, Option A; D-5).
>   2. **PASS criterion, element by element.** *No unexplained token:* step 7.1 CLOSED PASS (13 December 2026; owner-observed; point in time). *No unexplained integration:* current state, step 7.2 CLOSED PASS WITH OBSERVATIONS (7.2a based on the owner's description; Claude did not inspect that screenshot); the historical ChatGPT OAuth authorisation had a known origin, was owner-authorised and has since been revoked (D-1); its historical usage remains UNVERIFIED and continues to be tracked under F-7.2-1. *MFA status recorded:* step 7.3 CLOSED PASS WITH OBSERVATIONS. *The statement given:* step 7.4 CLOSED – PASS WITH OBSERVATIONS.
>   3. **Review condition (owner's confirmation, D-2).** Triggered: the public-type keys were shared with ChatGPT (S-1); possible shared-link exposure (F-G3-1); the Development database password was held on the employer-managed laptop (S-2). Addressed through the documented review (S-1, S-2, G-2, G-3, F-G3-1, G-4), the owner's risk decisions (S-1, S-2, F-G3-1, R-G3-1, R-G3-2 renewed with amendment and effective from 15 December 2026, R-G3-3 under S-2) and the recorded limitations. **This does not establish that no exposure occurred.**
>   4. **Observations and limitations retained:** F-7.2-1 (OPEN; NOT RISK-ACCEPTED; historical OAuth usage UNVERIFIED for Development and Production; authorisation date unknown; organisation Audit Logs unavailable on the Free plan); U-2 (OPEN; UNVERIFIED); steps 7.1 to 7.3 are point-in-time checks as at 13 December 2026, with no later confirmation (the optional fresh owner confirmation D-4 was not provided and is not treated as given; no additional check was performed); evidence mostly owner-reported, owner-observed or owner-confirmed, with only the repository checks Claude-verified; the 7.2a screenshot was not inspected by Claude; the N-6 limitation; administrator MFA not enforced (D-13); both authenticators on the same phone; copies of keys in excluded locations unknown; possible historical copies of the Development database password in employer-managed systems; and all observations, limitations, exclusions, risk-acceptance records and reassessment triggers of steps 7.1 to 7.4, S-1, S-2, G-2, G-3, F-G3-1 and G-4.
>   5. **Meaning:** O-7's documented scope has been completed to the extent obtainable within the approved boundaries. The closure does not establish the absence of exposure, misuse or historical OAuth activity; it is not a risk acceptance of F-7.2-1; it does not upgrade owner-supplied evidence to independently verified evidence.
>   6. **Carried forward into the A4 readiness report (Step 5):** F-7.2-1 (OPEN; NOT RISK-ACCEPTED; historical OAuth usage UNVERIFIED) and U-2 (OPEN; UNVERIFIED). Whether A4 may be approved while F-7.2-1 is OPEN and not risk-accepted remains the owner's separate decision.
>   7. **Not affected:** O-8 remains OPEN pending its separate formal closure; O-9 has not been performed; R-G3-2 (renewed with amendment, effective from 15 December 2026) is unchanged. **A4/D2: NOT AUTHORISED.** *(Updated 15 December 2026: O-8 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure confirmation; see the O-8 closure record.)*
>   8. **Authorisations:** none. No SQL, Supabase access, credential or key change, permission or configuration change, remediation, A4, O-9 or D2 activity is authorised.
>
> **Step 7.4 outcome (14 December 2026): CLOSED – PASS WITH OBSERVATIONS** (owner's decision, Option A; see "Step 7.4 outcome (14 December 2026)" below). F-7.2-1 OPEN, NOT RISK-ACCEPTED; U-2 OPEN; O-7 OPEN. The progress heading that follows is kept as history.
>
> **Step 7.4 progress (2026-12-13): IN PROGRESS, PENDING.**
>
> - **G-2, Development API key metadata review (look-only): CLOSED, PASS WITH OBSERVATIONS (owner's acceptance, 13 December 2026).** **All findings are owner-observed or owner-confirmed. The screenshots were not attached to Claude's conversation; nothing was independently verified by Claude.**
>   - **Project identity (G-2.0):** `Claude-learning-hub-dev`, reference `efvgqmkjscwwmosathan`, organisation `jaykaransingh` (owner-confirmed), branch `main`; the Production reference `mxnwudtbfzytphxkcsvv` was not seen. The orange "PRODUCTION" badge beside `main` is Supabase's label for a project's default branch, not the Production project (O-1 record and Supabase documentation; interpretation, not checked by Claude in the dashboard).
>   - **Inspection:** Project Settings → API Keys (publishable and secret keys; legacy keys). Start 22:41 IST (owner-reported); end time not recorded; date not stated.
>   - **Keys listed (G-2.1, G-2.3):** new publishable `default`; new secret `default`; legacy `anon` (public); legacy `service_role` (secret). No other or unfamiliar key reported.
>   - **Metadata (G-2.2):** creation dates, last-used dates and usage information: **not shown by dashboard evidence**. Enabled status: **not conclusively established**. A "Disable legacy API keys" control was visible and was not clicked.
>   - **Notice (G-2.4), as reported by the owner:** "Legacy API keys will be retired in early 2027. Migrate to publishable and secret API keys to avoid disruption."
>   - **Owner's confirmation (G-2.5):** during G-2, no key was revealed, copied, created, rolled, regenerated, disabled or deleted, and no setting was changed. No key value was requested, shared or recorded.
>   - **Observations:** OB-G2-1 creation dates, last-used dates and usage information not shown by dashboard evidence; G-2 cannot establish when keys were created or whether or when they were used. OB-G2-2 enabled status not conclusively established; the visible disable control suggests the legacy keys are active (Claude's interpretation only, not verified). OB-G2-3 both new and legacy API key types are listed; their enabled status has not been conclusively established. OB-G2-4 Supabase notice that legacy API keys will be retired in early 2027: a planning item only, relevant to O-8 and the production stages; any migration needs a separate proposal and approval. OB-G2-5 the application's key configuration is not independently established: the app reads one public key setting, `VITE_SUPABASE_ANON_KEY` (Claude's read-only repository check, 2026-12-13); whether deployments supply a legacy `anon` key or a new publishable key is not visible in the repository, and Netlify was out of scope.
>   - **Historical disclosures are not G-2 events** and remain recorded separately (step 7.4-2, S-1): the publishable `default` value was pasted into ChatGPT, **exact timing not recalled or established, not attributed to step 7.4-1**; the legacy `anon` value was visible in one screenshot shared with ChatGPT during the step 7.4-1 inspection.
>   - **Limitations:** state at the time of inspection only; earlier changes, past enabled or disabled states and past usage cannot be shown; no log search by key was performed (see G-4). **G-2 does not establish historical key usage or exposure. F-7.2-1 remains OPEN.**
>
> - **G-3, where the key values exist now: CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS (14 December 2026, on the owner's explicit closure approval).** Development only (`Claude-learning-hub-dev`, `efvgqmkjscwwmosathan`); does not extend to Production. The structured records follow.
>   - **G-3 closure record.**
>     1. **Status:** CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS. **Effective date:** 14 December 2026.
>     2. **Closure basis (all three conditions met):** (1) final consolidated assessment G-3.6 approved by the owner; (2) owner-confirmation checklist G-3.7 completed and owner-confirmed (14 December 2026); (3) the owner's separate formal risk-acceptance records for R-G3-1 and R-G3-2, effective 14 December 2026, final wording approved by the owner. No blanket acceptance.
>     3. **Overall residual risk:** Medium, limited assurance. Not downgraded.
>     4. **Meaning:** closure does **not** represent elimination of security exposure. The residual risks are accepted by the owner, not removed.
>     5. **Retained:** all observations (OB-G3-1, OB-G3-2); all limitations, exclusions and unknowns; the separate risk-acceptance records for R-G3-1 and R-G3-2; R-G3-3 accepted under S-2; all reassessment triggers and outstanding dependencies. F-7.2-1, U-2, O-7, O-8 and O-9 remain OPEN; G-4 remains optional and not started.
>     6. **Authorisations:** G-3 closure authorises no remediation, credential rotation, configuration change, A4 or D2 activity.
>   - **Stages.**
>     1. **G-3.1, repository and full git history: inspected, no exposure observed (Claude-verified).** 121 commits and 1,019 objects searched, plus untracked local files (`dist/`, `supabase/.temp/`, `dev-run/`; `node_modules/` excluded). No JWT-shaped key, `sb_publishable_` or `sb_secret_` value, `sbp_` token or Supabase password found. The Development project reference and API address appear only as identifiers (not secrets). Postgres connection strings are placeholders or test strings (see OB-G3-1). Limitations: copies outside this repository, forks, other clones, GitHub caches and encoded forms are not covered.
>     2. **G-3.2, ChatGPT: CONCLUDED WITH LIMITATIONS (owner-approved).** R-1: full Shared Links inventory inspected; Link 2 not located (owner-reported; not independently verified by Claude; inventory screenshots not received by Claude). R-2: no other ChatGPT account or workspace (owner-confirmed). R-3: Link 2's source conversation found; no Supabase credentials or key-related content (owner-confirmed). R-4: not applicable. R-5: link creation dates, recipients, discoverability and Link 2's work context unknown. **Gap 1** (cross-check of the `sb_publishable` and `eyJ` results against the Shared Links inventory): **CLOSED – NOT PERFORMED (owner decision); no findings established.**
>     3. **G-3.3, organisation laptop, local storage and employer backups: EXCLUDED.** Reason (owner): "Employer-owned and employer-managed asset. Excluded to respect organisational ownership, data privacy and IT governance boundaries." Not inspected: File Explorer searches; local folders, downloads and temporary files; Notepad and Sticky Notes; the clipboard; the browser password manager and downloads; the Recycle Bin and local project folder; employer-managed backups and network drives. Any credential copies on these systems: unknown.
>     4. **G-3.4, personal phone (Android, owner-identified) and its backups: EXCLUDED (owner decision).** Password manager, photos, files and backup status not inspected; unknown.
>     5. **G-3.5, personal email and personal cloud storage: EXCLUDED (owner decision).** No searches or inspections; unknown. **Work email and messaging apps: EXCLUDED;** unknown. **No exclusion is treated as "no exposure".**
>     6. **G-3.6, consolidated assessment: FINAL (owner-approved).**
>     7. **G-3.7, owner-confirmation checklist: COMPLETED AND OWNER-CONFIRMED (14 December 2026).** 27 items: 26 Confirm; 1 Correct (C3; exception resolved as recorded in OB-G3-2). B6 and B7 were first given conditionally, then personally reaffirmed and confirmed. Confirmation does not upgrade owner-reported evidence to independently verified evidence.
>   - **Evidence register (basis shown for each item; owner-reported evidence is not upgraded to independently verified).**
>     1. **E-1, Claude-verified:** repository and full history (121 commits, 1,019 objects, untracked files): no key value, token or Supabase password.
>     2. **E-2, Claude-verified:** the Development project reference (74 paths) and API address (2 documents) are identifiers, not credentials.
>     3. **E-3, Claude-verified:** Postgres URLs are placeholders, apart from a malformed parse-test string in `scripts/tests/test-supabase-target.sh` and OB-G3-1.
>     4. **E-4, Claude-verified context:** OB-G3-1.
>     5. **E-5, owner-reported:** ChatGPT search counts `publishable` 3, `anon key` 2, `supabase` 3, `API key` 2, `sb_publishable` 2, `eyJ` 1. Reconfirmed 14 December 2026 (B1).
>     6. **E-6, owner-observed:** Link 1 showed only an emotion-wheel image; no credential visible. **Point-in-time only** (see OB-G3-2). Reconfirmed (B4).
>     7. **E-7, owner-reported, not independently verified by Claude:** full Shared Links inventory inspected; Link 2 not located (R-1). Reconfirmed (B2).
>     8. **E-8, owner-confirmed:** no other ChatGPT account or workspace (R-2). Reconfirmed (B3).
>     9. **E-9, owner-confirmed:** Link 2's source conversation contains no Supabase credentials or key-related content (R-3). Reconfirmed (B5).
>     10. **E-10, owner-reported, not independently verified:** the secret key and `service_role` key were never revealed, copied or shared; the Development database password was never given to any AI tool (step 7.4-2). Reaffirmed 14 December 2026 (B6).
>     11. **E-11, owner-reported, not independently verified:** the five S-2 safeguards remain in place. Reaffirmed 14 December 2026 (B7).
>     12. **E-12, owner-confirmed statement of knowledge (C1):** the owner is not aware of any further credential copy found since G-3 began, including any further copy of the Development database password.
>     13. **E-13, owner-confirmed statement of knowledge (C2):** the owner is not aware of any misuse of the Development keys, or of unexpected users or traffic on Development. No technical logs were reviewed.
>     14. **E-14, owner-reported (C3, answered Correct):** since G-3 began, no shared link was created, revoked or deleted, no credential was rotated and no Supabase, Netlify or GitHub setting was changed; images were deleted from ChatGPT, as recorded in OB-G3-2.
>     15. **E-15, owner-confirmed statement of knowledge (C4), not technically verified:** Development holds no real or personal data, and its keys are not used in any deployed application. Extends O-3 (owner-reported; user accounts only, as at 12 December 2026).
>     16. **Excluded or not covered, unknown:** G-3.3, G-3.4, G-3.5, work email and messaging; forks, other clones, caches and encoded forms. **Unknown:** Link 2's sharing status; links under a different title; Link 1's current content; ChatGPT retention of deleted images. **Not done:** log review; assessment of Development's row-level security and grants.
>     17. **Fresh owner confirmations, 14 December 2026 (R-G3-2 reassessment at O-8). Owner-confirmed statements; not technical verification. No logs were reviewed and no historical activity was independently verified.**
>        - **C1, confirmed:** "As at 14 December 2026, I am not aware of any further credential copy found since G-3 began, including any further copy of the Development database password."
>        - **C2, confirmed:** "As at 14 December 2026, I am not aware of any misuse of the Development keys, or of unexpected users or traffic on Development. No technical logs were reviewed."
>        - **C4, confirmed:** "As at 14 December 2026, Development holds no real or personal data, and its keys are not used in any deployed application."
>        - **B6, confirmed:** "The secret key and `service_role` key were never revealed, copied or shared; the Development database password was never given to any AI tool."
>        - These confirmations do not upgrade E-10, E-12, E-13 or E-15 to independently verified evidence. B6 concerns the owner's own handling of the privileged keys. It does not address, and does not establish, whether the historical ChatGPT OAuth authorisation could retrieve, or did retrieve, project API keys.
>     18. **Fresh owner confirmations, 15 December 2026 (R-G3-2 renewal: reconfirmation condition, item 7.8). Owner knowledge statements; not technical verification; not independently verified. No technical logs were reviewed.** *(Recorded in the owner's wording as given on 15 December 2026.)*
>        - **C1, confirmed:** "No further credential copies are known since G-3 began, including any further Development database password copy."
>        - **C2, confirmed:** "The owner is not aware of misuse of Development keys or unexpected users/traffic. No technical logs have been reviewed."
>        - **C4, confirmed:** "Development holds no real/personal data, and its keys are not used in deployed applications."
>        - **B6:** not part of the reconfirmation condition and not reconfirmed on 15 December 2026. B6 remains a separate owner statement (item 17, 14 December 2026) and is not a substitute for C1, C2 or C4. The item 17 note on B6 and the historical ChatGPT OAuth authorisation applies unchanged.
>   - **OB-G3-1, historical local test-database password (Claude-verified).** Earlier versions of `scripts/tests/test-schema-comparison.sh` (commits `b7d6f14`, `208f5b2`) contained a fixed password for a temporary local test database on `127.0.0.1` (container `clh-sctest-$RUN_ID`); it was replaced by runtime-generated credentials in commit `101cf46`. **This is not the Supabase Development database password.** Claude has never seen that password and cannot compare them directly.
>   - **OB-G3-2: ChatGPT images deleted after G-3 began (owner-reported).** The owner deleted a few selected images previously shared with or uploaded to ChatGPT, after the validation activity. The exact date and method are unknown.
>     - It is **unknown** whether the deleted images included the S-1 screenshot showing the legacy `anon` key, or the emotion-wheel image shown through Link 1.
>     - It is **unknown** whether any conversation or shared-link content was affected. No shared link was intentionally deleted or revoked.
>     - Whether ChatGPT keeps copies is **unknown**.
>     - **No reduction in exposure is credited.** No risk rating changes.
>     - **Effect on evidence:** E-6, the Link 1 observation, is valid as at the time observed only. Link 1's current content is unknown.
>     - This is recorded as an owner action, **not** as approved remediation, a shared-link deletion, credential rotation or a configuration change.
>   - **F-G3-1 — Potential ChatGPT shared-link exposure: owner risk-acceptance record.** Project: Claude-learning-hub-dev (`efvgqmkjscwwmosathan`), Development only. **Status: CLOSED – PASS WITH OBSERVATIONS**, residual risk **Low–Medium**, on the owner's formal risk acceptance. **Formal acceptance date:** 14 December 2026; the owner approved the corrected record and confirmed the acceptance.
>     1. **Finding.** During G-3.2 (14 December 2026), the owner reported two conversation titles as potentially relevant to shared-link exposure: "Review Supabase Security screenshot" (Link 1) and "Create SFDC Training UI Prompt" (Link 2). **Link 1 was located** in the owner's ChatGPT Shared Links inventory **and inspected**. **Link 2 was not located** in the completed Shared Links inventory (R-1); whether a shared link to that conversation exists, or existed, is **unknown**. **Historical clarification:** The owner's initial G-3.2 report described both titles as visible shared entries. However, the completed Shared Links inventory (R-1) located only Link 1. Link 2 was not located, and its historical and current sharing status remains unknown. The owner did not open, revoke, delete or change any shared link, apart from viewing Link 1 as described in section 2. *(Later owner action, recorded separately at G-3.7: see OB-G3-2.)*
>     2. **Evidence, by basis.** Owner-reported: the conversation-search counts (E-5); the full Shared Links inventory was inspected and Link 2 was not located (R-1); no other ChatGPT account or workspace (R-2). Owner-observed: Link 1 was viewed without signing in; the whole shared page showed only an emotion-wheel image; no publishable key, legacy `anon` key, secret key, `service_role` key or Development database password was visible *(point-in-time only; see OB-G3-2)*. Owner-confirmed: the original Link 2 source conversation was found and contains no Supabase credentials or key-related content (R-3). **Not established:** the shared-link status of Link 2; finding its source conversation does not show whether a shared link to it exists or existed, or what such a link showed. **Independently verified:** none for this finding (G-3.1 was Claude-verified but does not cover ChatGPT).
>     3. **Limitations accepted by the owner.** Link 2 was not located. Its historical and current sharing status is unknown. It is not assumed to have been deleted, revoked or safe. Gap 1 was not performed, so shared links under a different title, possibly to conversations containing key values, cannot be ruled out. Link creation dates, recipients and discoverability, and Link 2's work context, are unknown (R-5). Only Link 1's shared page was inspected, not the conversation behind it. The assessment rests on owner-reported, owner-observed and owner-confirmed evidence; not every location was independently verified.
>     4. **Residual risk: Low–Medium.** Low for Link 1 on current evidence and for Link 2's source conversation; Link 2's sharing status itself remains unknown. Raised to Low–Medium because a shared link under a different title cannot be ruled out. **Assessment assumption (not an established finding):** if such a link exists, its content would most likely be limited to the public-type keys already disclosed to ChatGPT under S-1; this rests on the owner's statement (step 7.4-2) that the secret key, `service_role` key and database password were never given to ChatGPT, which is owner-reported, not independently verified, and the assumption has not been tested. Context: Development had no user accounts as at 12 December 2026 (owner-reported, O-3; other data and later changes unverified); P9 refuses D2 if any account or data row exists (verified in local rehearsal only; applies at D2 time only; no protection now).
>     5. **Relationship to other records.** S-1 unchanged; F-G3-1 does not establish a wider disclosure of the public-type keys, and if one is found later S-1 is reassessed. R-G3-2 and R-G3-3 are not covered by this acceptance. F-7.2-1 remains OPEN. *(At acceptance, G-3 was open with G-3.6 and G-3.7 pending; G-3 has since closed, see the G-3 closure record.)*
>     6. **Reassessment triggers** (any one requires F-G3-1 to be reassessed): Link 2, or any other shared link to a conversation containing key-related content, is found; any key value is found in a shared or public location; any evidence of misuse of the Development keys; unexpected Development users or traffic, including at the O-9 checks (this triggers reassessment but is not, by itself, evidence of shared-link exposure; its cause would be investigated separately); before Development holds real or personal data, or its keys are used in any deployed application; the start of the production stages. **Scheduled review:** at the O-9 pre-D2 checks.
>     7. **Going-forward commitments.** No new shared links are created for conversations about this project's credentials or security review. The S-1 commitment stands: no key values, including public-type keys, are pasted into or shown to any AI tool.
>     8. **Authorisations.** This record authorises no link revocation or deletion, credential rotation, configuration change or other remediation. Unsharing Link 1 remains a possible housekeeping step requiring separate approval.
>     9. **Owner's acceptance (confirmed 14 December 2026).** "I accept the residual risk of potential ChatGPT shared-link exposure, rated Low–Medium, for the Development environment only. This includes all documented limitations, the assessment assumption in Section 4 and the reassessment triggers in Section 6, relying on the evidence above."
>   - **R-G3-1 — Further copies of the public-type keys: owner risk-acceptance record.** Project: Claude-learning-hub-dev (`efvgqmkjscwwmosathan`). Scope: strictly the Development project; does not extend to Production. **Decision:** Option A, ACCEPT. **Residual risk:** Low–Medium. **Effective date:** 14 December 2026 (owner-confirmed).
>     1. **Risk accepted.** Further copies of the publishable `default` key and the legacy `anon` key may exist in excluded or unknown locations: the organisation laptop, the personal phone, personal email and cloud storage, work email and messaging; forks and clones of the repository; ChatGPT shared links under a different title; deleted ChatGPT images, where any retention is unknown. The known disclosure to ChatGPT remains accepted separately under S-1. **This acceptance does not establish that no additional copies exist.**
>     2. **Basis.** Claude-verified: the repository and its full history are clean (E-1 to E-4). Owner-observed: Link 1, a point-in-time observation only (E-6). Owner-confirmed statements of knowledge, not independently verified: no further copies are known (C1); no misuse or unexpected activity is known (C2); Development holds no real or personal data, and its keys are not used in any deployed application (C4). Context: these keys are public-type by design; the effective control is the planned Stage D hardening, which has not been carried out and is not authorised by this record.
>     3. **Limitations accepted.** All excluded locations are unknown. Also unknown: Link 2's sharing status, links shared under a different title, Link 1's current content, and whether deleted images are retained. Development's row-level security and grant state was not assessed in G-3. No logs were reviewed.
>     4. **Reassessment triggers.** All existing monitoring and reassessment triggers apply: those under S-1, S-2 and F-G3-1, and the G-3 triggers (G-3.6 section 8, below). **Mandatory reassessment when the legacy `anon` key is retired.** That reassessment must specifically consider the **remaining exposure of the publishable `default` key**. **Retiring the legacy `anon` key does not automatically close this risk.**
>     5. **Deferred.** The read-only check for unexpected users at O-9 is deferred. It is not part of this acceptance and needs separate approval.
>     6. **Authorisations.** This record authorises no credential rotation, key replacement, remediation, configuration change, hardening or other technical action.
>   - **R-G3-2 — Copies of the secret and `service_role` keys: owner risk-acceptance record.** Project: Claude-learning-hub-dev (`efvgqmkjscwwmosathan`). Scope: strictly the Development project; does not extend to Production. **Decision:** Option A, CONDITIONAL, TIME-LIMITED ACCEPTANCE. **Residual risk:** provisional Medium; there is no downgrade. **Effective date:** 14 December 2026 (owner-confirmed). The principal unresolved G-3 risk. *(Historical: this acceptance ceased at the O-8 decision on 14 December 2026; renewal with amendment pending the owner's final approval; see item 7.)* *(Updated 15 December 2026: owner approval 15 December 2026; renewal with amendment EFFECTIVE from 15 December 2026 after the owner's fresh confirmations of C1, C2 and C4 on 15 December 2026; see item 7.)*
>     1. **Risk accepted.** Copies of the secret `default` key or the legacy `service_role` key may exist in excluded or unknown locations. Both keys bypass row-level security. Integrity impact: High for Development. Confidentiality impact: low only while Development holds no real data.
>     2. **Basis.** Claude-verified: the repository only (E-1). Owner-reported and reaffirmed on 14 December 2026, not independently verified: the privileged keys were never revealed, copied or shared (B6 / E-10); this is the main basis for the low likelihood. Owner-confirmed statements of knowledge, not verified: C1, C2 and C4. Not established: all excluded locations, and any usage or access logs.
>     3. **Conditions** (all apply):
>        1. Mandatory reassessment at O-8 or O-9, whichever occurs first. If the acceptance is renewed after the first event (O-8 or O-9), a further mandatory reassessment must take place at the remaining event. Neither event automatically renews or extends the acceptance.
>        2. Reassessment before Development holds any real or personal data.
>        3. Reassessment before the Production stages begin.
>        4. Immediate reassessment if any additional credential copy, any misuse or any unexpected activity is identified.
>        5. Retiring the legacy `service_role` key does not automatically resolve the separate exposure risk for the secret `default` key.
>        6. Any credential rotation or compensating control requires its own risk assessment and the owner's explicit approval.
>     4. **Time limit.** The acceptance is valid only until the first event under conditions 1 to 4. It must then be reassessed and re-decided.
>     5. **Limitations accepted.** The likelihood rests mainly on a single owner statement that has not been independently verified (D4). All excluded locations are unknown. There is no technical evidence of key usage either way.
>     6. **Authorisations.** This record authorises no credential rotation, key change, remediation, configuration change or other technical action.
>     7. **Reassessment at O-8: RENEWED WITH AMENDMENT — OWNER APPROVAL 15 DECEMBER 2026; EFFECTIVE FROM 15 DECEMBER 2026 (C1, C2 AND C4 FRESHLY CONFIRMED BY THE OWNER ON 15 DECEMBER 2026).** *(Until 15 December 2026 this item was headed "PENDING THE OWNER'S FINAL APPROVAL; NOT YET EFFECTIVE".)*
>        1. **Acceptance timeline:** the acceptance effective 14 December 2026 ceased, under its item 4 (time limit), at its first trigger event, the owner's O-8 decision (14 December 2026). There is no renewed acceptance in the interval between that decision and the owner's final approval of the renewal. *(As recorded on 14 December 2026, before the owner's approval: the renewal was to take effect only at the actual date and time of the owner's final approval; it would not be backdated, and it would not be effective merely because the owner reconfirmed C1, C2, C4 and B6.)* **Updated 15 December 2026:** the owner's final approval of the renewal was received on 15 December 2026. Because of the reconfirmation condition (sub-item 8), the approval alone did not make the renewal effective. The owner freshly confirmed C1, C2 and C4 on 15 December 2026 (evidence register item 18). The renewal is **EFFECTIVE from 15 December 2026** (time of day not recorded). It is not backdated: no R-G3-2 acceptance was in force from the O-8 decision on 14 December 2026 until the renewal became effective on 15 December 2026.
>        2. **Decision (owner approval 15 December 2026; effective from 15 December 2026, sub-item 8):** renew the conditional, time-limited acceptance, with the amendment below (Point E, sub-item 4). *(Until 15 December 2026 this was recorded as the proposed decision.)* **Residual risk:** provisional Medium; no downgrade. **Scope:** strictly the Development project; does not extend to Production.
>        3. **Conditions:** conditions 1 to 6 above are retained unchanged. Under condition 1, **O-9 is a further mandatory reassessment**; neither event automatically renews or extends the acceptance. Immediate reassessment if any existing trigger occurs (condition 4, and the G-3, S-1, S-2 and F-G3-1 triggers). Separate reassessment before any real or personal data are introduced (condition 2) and before the Production stages begin (condition 3). Any credential rotation or compensating control requires its own risk assessment and the owner's explicit approval (condition 6).
>        4. **Additional accepted limitation, Point E (the amendment; owner's wording):** "The historical ChatGPT OAuth authorisation had organisation-wide Read/Write access to Projects and Environment and Read access to Secrets. The available evidence does not establish whether these permissions could retrieve project API keys. Historical use of the authorisation is also unverified. This uncertainty is explicitly acknowledged as a limitation of the risk assessment. It does not establish that any privileged key was accessed, disclosed or misused."
>        5. **Updated owner-statement basis:** the owner's fresh confirmations of C1, C2, C4 and B6 dated 14 December 2026 (evidence register item 17). These are owner-confirmed statements, not technical verification; no logs were reviewed and no historical activity was independently verified. B6 concerns the owner's own handling of the privileged keys. It does not address, and does not establish, whether the historical ChatGPT OAuth authorisation could retrieve, or did retrieve, project API keys. Repository basis unchanged (E-1). Technical inference: the O-8 decision (Option (a)) is restrictive but does not materially change this risk, because `service_role` bypasses RLS and keeps its table grants. **Updated 15 December 2026:** the owner-statement basis for the renewal as effective is the owner's fresh confirmations of C1, C2 and C4 dated 15 December 2026 (evidence register item 18); the 14 December 2026 confirmations remain recorded as history and were not reused as fresh confirmations. B6 remains a separate owner statement (14 December 2026) and is not a substitute for C1, C2 or C4.
>        6. **Not affected:** F-7.2-1 remains OPEN and NOT RISK-ACCEPTED. This renewal does not accept F-7.2-1's historical OAuth risk; the additional limitation is recorded as a limitation of R-G3-2 only.
>        7. **Authorisations:** none. No credential rotation, key change, remediation, configuration change or other technical action.
>        8. **Reconfirmation condition (identified 15 December 2026): SATISFIED 15 December 2026.** The O-7/O-8/R-G3-2 reassessment of 14 December 2026 (not itself a committed document) stated that a renewal would rest on C1, C2 and C4 and that these would need re-confirming at the time of renewal. The owner also instructed that previous statements do not automatically constitute fresh confirmation. The confirmations dated 14 December 2026 (evidence register item 17) were therefore not reused. The owner freshly confirmed C1, C2 and C4 on 15 December 2026 (evidence register item 18). **Status: owner approval received 15 December 2026; fresh confirmations of C1, C2 and C4 received 15 December 2026; renewal EFFECTIVE from 15 December 2026** (time of day not recorded). The confirmations are owner knowledge statements, not technical verification.
>        9. **Effectiveness, not verification.** Owner approval and owner confirmations are owner decisions and knowledge statements, not technical verification. Effectiveness does not establish that any privileged key was accessed, disclosed or misused, and does not establish that none was. Historical use of the ChatGPT OAuth authorisation remains UNVERIFIED, and the available evidence does not establish whether its permissions could retrieve project API keys (Point E). The renewal's effectiveness does not close or accept any other item: F-7.2-1 remains OPEN and NOT RISK-ACCEPTED; U-2 remains OPEN and UNVERIFIED; O-7 remains OPEN; O-8 remains OPEN pending its separate formal closure; O-9 has not been performed. **A4/D2: NOT AUTHORISED.** *(Updated 15 December 2026: O-7 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure decision; see the O-7 closure record.)* *(Updated 15 December 2026: O-8 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure confirmation; see the O-8 closure record.)*
>   - **R-G3-3 — Further copies of the Development database password: Medium, accepted under S-2** (not re-accepted under G-3). G-3 adds no new evidence. The S-2 trigger for any further copy of the Development database password applies. The five S-2 safeguards were reaffirmed on 14 December 2026 (B7; owner-reported, not independently verified).
>   - **G-3 reassessment triggers (G-3.6 section 8).** Any credential copy found in an excluded or unknown location (laptop, phone, email, cloud, messaging, forks or clones); any evidence of misuse of the secret or `service_role` key; before Development holds real or personal data, or its keys are used in a deployed application; the start of the production stages; scheduled review at the O-9 pre-D2 checks. The S-1, S-2 and F-G3-1 triggers remain in force.
>   - **Context, as classified.** No user accounts on Development as at 12 December 2026 (owner-reported, O-3; other data and later changes unverified); sign-up ON (O-4); P9 (D2 refuses if any account or data row exists) verified in local rehearsal only, applies at D2 time only and gives no protection now.
>
> - **G-4, optional F-7.2-1 history checks: CLOSED – CONCLUDED WITH LIMITATIONS (14 December 2026, owner's decision, Option A).** G-4 was authorised by the owner on 14 December 2026 as a scoped, read-only historical OAuth investigation. It was concluded with limitations after G-4.1 established that organisation Audit Logs were unavailable on the Free plan. G-4.2 was not performed.
>   - **G-4.1, Audit Logs availability: owner-observed, 14 December 2026.** Supabase → Organization Settings → Compliance → Audit Logs, organisation `jaykaransingh` (Free plan). The page opened and displayed: "Organization Audit Logs are not available on Free or Pro plans. Upgrade to Team or Enterprise to view up to 62 days of Audit Logs for your organization." No date selector, event filter, project filter or log entry was accessible. Development and Production historical events could not be inspected, and the 13 December 2026 revocation could not be verified in any audit log. No upgrade was initiated and no setting or configuration was changed (owner-confirmed). The owner's screenshot is held by the owner; it was not received by Claude and is not committed.
>   - **G-4.2, investigation of historical events: NOT PERFORMED** (no audit logs available; owner's instruction).
>   - **Not examined:** the "ChatGPT history" part of G-4's original scope. No alternative route (Audit Log Drains, a plan upgrade or any other method) was used.
>   - **Limitations:** organisation Audit Logs are unavailable on the Free plan. Even on Team or Enterprise the stated window is up to 62 days; the original authorisation date is unknown, and whether an upgrade would show events from before it is unknown.
>   - **Effect on F-7.2-1:** **F-7.2-1 remains OPEN; historical usage unverified**, for Development and Production. G-4 produced no evidence that activity did or did not occur, and no conclusion of "no activity" is drawn from the absence of logs. **Closing G-4 is not closure or acceptance of F-7.2-1.** F-7.2-1 is carried into the A4 readiness report as an OPEN security finding.
>   - **Step 7.4 and O-7 remain OPEN**, pending the owner's separate decisions.
>   - G-4 authorised no remediation, credential rotation, plan upgrade, SQL, configuration change or further investigation, and none was performed.
>
> - **Step 7.4-1, Development API keys inventory: PASS WITH OBSERVATIONS (2026-12-13).** Owner's read-only inspection of Project Settings → API Keys for `Claude-learning-hub-dev` (`efvgqmkjscwwmosathan`, verified by the owner), with owner-provided screenshots. **Privileged key values (secret `default` and legacy `service_role`) were hidden. The legacy `anon` key value, a public-type key, was visible in one screenshot shared with ChatGPT (see S-1).** Claude's assessment is based on the owner's description; the screenshots were not attached to Claude's conversation.
> - Keys listed (names and types only; no values recorded): new publishable `default`; new secret `default`; legacy `anon` (public); legacy `service_role` (secret). Owner's confirmation regarding inspection actions: no key was created, regenerated, disabled, deleted or rotated during the read-only API key inspection; no configuration was changed. The previously reported key disclosures are recorded separately under S-1 and step 7.4-2. Not yet established: created, last-used and enabled/disabled status (G-2).
> - Observations: OB-7.4-1 two high-sensitivity keys exist (secret `default`, legacy `service_role`); OB-7.4-2 new and legacy key systems both present; OB-7.4-3 the inventory cannot show where keys were copied or used.
> - **Step 7.4-2, owner's credential exposure statement (13 December 2026), recorded as given:** publishable `default` value pasted into ChatGPT (**exact timing not recalled or established**, owner's clarification, 2026-12-13; not attributed to step 7.4-1); legacy `anon` value visible in one screenshot shared with ChatGPT; secret `default` and legacy `service_role` never revealed, copied or shared; Development database password never reset, never shared, stored in a plain-text document on the employer-managed office laptop (see S-2); ChatGPT given Supabase credentials: yes (the two public-type keys only); ChatGPT Supabase connector never used for Supabase operations (owner's recollection); first ChatGPT–Supabase connection about December 2026; no other AI tool (including Claude, Gemini or Multi-AI) connected or given credentials; nobody else has had access; office laptop is the only device used for Supabase.
> - **Repository check (Claude, read-only, 2026-12-13):** no full key-shaped value, access token or real database password in any commit; connection strings in the code are test placeholders; `backups/` empty; the local `dist/` build contains no key.
>
> **S-1 statement. Disclosure of the Development publishable key and legacy `anon` key to ChatGPT. Owner's risk-acceptance statement.**
> **Project:** Claude-learning-hub-dev (`efvgqmkjscwwmosathan`). **Owner:** project owner. **Formal acceptance date:** 13 December 2026.
> **Status:** CLOSED, PASS WITH OBSERVATIONS, on the owner's risk acceptance.
>
> **1. Nature and scope of the disclosure (owner's statement, 13 December 2026)**
> - The value of the **new publishable API key (`default`)** was pasted into a ChatGPT conversation during the Stage D review. *Clarification (owner, 2026-12-13): the exact timing of this paste is not recalled or established; it is not attributed to the step 7.4-1 inspection.*
> - The value of the **legacy `anon` key** was visible in **one screenshot shared with ChatGPT** during the step 7.4-1 API keys inspection. In the step 7.4-1 evidence, **privileged key values were hidden**; the legacy `anon` key is a public-type key and was not.
> - Both values now sit in the owner's ChatGPT conversation history, held by a third-party service. **Their retention and handling there are outside the owner's control and are not verified.**
> - **Not disclosed (owner's statement):** the new secret key (`default`), the legacy `service_role` key and the Development database password were never revealed, copied or shared, and were never given to any AI tool. No other AI tool was given any Supabase credential.
> - **Applies to Development only.** No Production credential is covered by this statement.
> - The disclosure departed from the project rule that keys are not placed in chat, screenshots or AI prompts (blueprint S5).
>
> **2. Why these are public-type credentials**
> - Supabase Publishable and legacy `anon` keys are designed for use in client-side applications and are not equivalent to privileged secret or service-role credentials.
> - These keys identify the Supabase project and can be used to make API requests. The key alone does not provide privileged administrative access.
> - Anonymous database access is governed by the applicable database grants, Row Level Security (RLS) policies and other permissions.
> - Authentication endpoints may also be accessible according to the project's Auth configuration. Where a user authenticates, subsequent requests can operate under that user's authentication context and permissions.
> - These public-type keys do not inherently bypass RLS or provide service-role privileges. However, the actual extent of anonymous access depends on the project's configured policies and permissions.
> - The new secret key, legacy `service_role` key and Development database password were not disclosed, according to the owner's statement.
> - The project URL and reference are already public (E-27). Disclosure of the public-type keys therefore does not, by itself, establish privileged access or misuse.
>
> **3. Remaining risks for Development (potential exposure; not confirmed)**
> - **R-S1-1 (potentially broader access before D2):** Development has not yet received the Phase 2 hardening. Its privilege grants were inventoried on 2026-12-12 (A3, D1b, run by the owner; checked by the owner's independent reviewer with checker v2; B3 FAIL observation retained) and matched the local pre-hardening reference; in the **local** rehearsal, D2 narrows those grants. **Not verified:** Development's RLS policies (Stage C G3: not verified), any change after 2026-12-12, and the effective access of anonymous or authenticated callers through the API. Broader pre-D2 access is therefore a **potential exposure, not confirmed access**. Development holds no real users or personal data (O-3: zero users, owner-confirmed).
> - **R-S1-2 (potential sign-up and authenticated-user context):** sign-up is ON with Confirm email ON (O-4). Someone holding a public-type key could attempt to create an account and trigger confirmation emails. If an account were created and confirmed, requests could operate under that user's authenticated context; the extent of what that context could reach on Development is **not verified** (see R-S1-1). Any such account would also make D2 **refuse to run** (fail-closed safeguard P9) until investigated.
> - **R-S1-3 (unwanted traffic):** requests could use quota, trigger Auth email rate limits, or add entries that complicate the O-9 log review.
> - **R-S1-4 (long life):** the legacy `anon` key does not expire by itself, and the copy held by a third party cannot be withdrawn. Both keys remain usable until rotated or disabled. **No rotation or disabling is authorised by this statement.**
> - **R-S1-5 (unknown third-party handling):** how the conversation content is retained or processed by the provider is unverified.
>
> **4. Configuration context and existing safeguards**
> - **Configuration context (not proof of effective protection):** Development's current database grants and RLS policies (grants inventoried on 2026-12-12; RLS policies and effective access not verified); Auth configuration: Confirm email ON, manual linking and anonymous sign-ins OFF (O-4, owner's decision).
> - **Safeguards with recorded evidence:** D2's fail-closed refusal if any account exists (P9) and its other pre-flight checks (rehearsed locally; they apply at D2 time only); the live website and every Netlify context use **Production**, not Development (N-1, N-3, owner-reported); no access tokens and no connected or currently authorised apps (7.1, 7.2); **the owner's Supabase account MFA, enabled on 13 December 2026, subject to the observations recorded in O-7 step 7.3** (no account MFA before that date; both authenticators on the same phone; MFA enforcement on GitHub sign-in unconfirmed, U-2).
>
> **5. Planned monitoring (future control; not evidence about past activity)**
> - **Planned, at the O-9 pre-D2 checks:** the Development user count (N-4a) and the API Gateway and Auth logs (N-4d) with the proven pathname filters (`rest/v1`, `auth/v1/signup`, `auth/v1/token`, `auth/v1/recover`, `auth/v1/user`, Status not equal to 200). Any unexplained user or traffic stops D2 for review.
> - **These checks will cover only their own time window and are not evidence that no historical misuse occurred.** Likewise, **the O-5 log review (13 December 2026) covered a single 24-hour window and does not establish that no earlier activity occurred**; its accepted limitations are retained.
> - After D2, the Phase 2 hardening is intended to narrow anonymous and authenticated access; D3/D4 are planned to test and verify it on Development.
> - **Optional (owner's choice, not required):** delete the relevant ChatGPT messages or conversation. This reduces ongoing exposure but cannot guarantee removal from the provider's systems.
> - **Going forward:** no key values, public-type keys included, are pasted into or shown to any AI tool (including Claude and ChatGPT); all key values in screenshots shared for review are hidden.
>
> **6. Reassessment triggers**
> - Any unexpected user, or unexplained `rest/v1`, sign-up, token, recovery or user-lookup traffic, on Development.
> - Any evidence that the ChatGPT conversation content was exposed or shared beyond the owner.
> - Any evidence that the revoked ChatGPT authorisation (F-7.2-1) was used.
> - Any finding that a privileged credential (secret key, `service_role` key or database password) was also disclosed.
> - Any verification showing that Development's effective anonymous or authenticated access is broader than expected.
> - Before Development holds real or personal data, or before its keys are used in any deployed application.
> - The start of the production stages.
> - **Scheduled review:** at the O-9 pre-D2 checks.
>
> **7. Owner's acceptance**
> I accept the residual risk of the publishable and legacy `anon` keys having been disclosed to ChatGPT, for the Development environment, including the potential (unverified) exposure described above, relying on the safeguards and planned monitoring above.
>
> **8. Limitations and authorisations**
> - This statement does not establish that either key was misused, nor that no misuse occurred.
> - It **authorises no key rotation, regeneration, disabling or deletion, and no Supabase, Netlify or GitHub configuration change.** Any such action needs a separate risk assessment and explicit approval.
> - **F-7.2-1 remains OPEN.**
> - *Claude's assessment: preliminary view "accept with the existing monitoring", consistent with this decision.*
>
> **S-2 record. Development database password stored in plain text on an employer-managed laptop.**
> **Status:** **CLOSED – PASS WITH OBSERVATIONS** (owner's closure confirmation dated 14 December 2026).
> - **Basis for closure:** (a) the owner's Option A residual-risk acceptance dated 13 December 2026, retained unchanged; (b) the owner's report that the five safeguards listed below were completed; (c) the owner's confirmation, dated 14 December 2026, that the closure condition is fulfilled: the consolidated documentation update (commit `098e9dd`, validated and accepted by the owner; the S-2 record was not changed by commit `89b7e58`) and the available evidence review, namely the owner's review of the recorded, owner-reported evidence.
> - **The safeguards remain owner-reported and have not been independently verified.** Closure reflects the owner's risk acceptance and confirmation, not independent evidence that the safeguards were completed; no evidence of their completion is held.
> - Observations OB-S2-1 to OB-S2-4, the residual risk, the review triggers (including the trigger added on 14 December 2026) and the scheduled reassessment at O-9 remain in force. The password has not been changed.
>
> *History, retained (superseded on 14 December 2026 by the owner's closure confirmation):* **Status (13 December 2026):** **OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING.** S-2 is **not closed**.
> - The owner's Option A residual-risk acceptance was provided on **13 December 2026**.
> - The safeguards are **owner-reported and not independently verified**.
> - The outstanding **consolidated documentation update and evidence-review condition remains pending**; this record does not fulfil it.
> - **Closure as PASS WITH OBSERVATIONS will be confirmed only after that condition is fulfilled and the owner separately confirms it.**
> **Basis for the recorded acceptance (and for any later closure):** (a) the owner's Option A residual-risk acceptance (13 December 2026); and (b) the owner's report that the safeguards listed below were completed. **The safeguards have not been independently verified:** Claude has not verified them, no other review of them is recorded, and no evidence of their completion is held.
> - **Finding (owner's statement, 13 December 2026):** the Development database password for `Claude-learning-hub-dev` (`efvgqmkjscwwmosathan`) was stored in a plain-text document in the local Documents folder of the owner's **employer-issued, employer-managed** office laptop. This deviates from setup step A2 (password manager) and risk-register entry R-03 ("no local secrets" on managed devices). As far as the owner could establish, the document was not synchronised or backed up and was never emailed, printed or copied; the password was never shared, never reset and never given to any AI tool.
> - **Assessment:** risk rated Medium (low likelihood; meaningful impact; copies outside the owner's control cannot be verified or removed). **Claude recommended Option B (change the password); the owner chose Option A (retain it).**
> - **Residual risk accepted by the owner:** the employer-managed environment may have monitoring, backup, recovery, folder-redirection or administrative-access mechanisms that the owner cannot verify. **Historical copies of the password may therefore exist in employer-managed systems, outside the owner's control.** Deleting the document reduces ongoing exposure but cannot guarantee removal of every historical copy. The owner accepts this residual uncertainty for the Development environment.
> - **Safeguards completed (owner-reported; not independently verified):** the existing password is stored in a password manager on the owner's personal phone; the stored entry was verified by visual comparison before the original was removed; the original document was deleted; the Recycle Bin was emptied; no other plain-text copies are retained. Not stated: the date and time of the safeguards, and whether the password was typed by hand rather than copied through the laptop's clipboard.
> - **Observations retained:** **OB-S2-1** historical copies of the password may exist in employer-managed systems, outside the owner's control; **OB-S2-2** the date and time at which the safeguards were completed were not stated; **OB-S2-3** the method used to transfer the password into the phone's password manager (typed by hand, or copied through the laptop's clipboard) was not stated; **OB-S2-4** Claude recommended Option B (change the password) and the owner chose Option A (retain it).
> - **Not changed:** the existing password was retained. No password reset or change, key rotation, or configuration change was performed.
> - **Ongoing commitments:** no Supabase secrets stored on the office laptop; the password is not shared with any AI tool (including Claude and ChatGPT), by email, or with unauthorised individuals.
> - **Review triggers (any one requires reassessment of the Option A acceptance):** any evidence of exposure or unauthorised access; return, replacement or reimaging of the laptop, or leaving the employer; unexpected Development changes found by D2's pre-flight checks or the O-9 checks; any evidence that the revoked ChatGPT authorisation (F-7.2-1) was used; the start of the production stages; **added 14 December 2026 (owner's decision):** discovery of any further copy of the Development database password, including in a backup, synchronised folder, old file or other storage location. **Scheduled reassessment:** at the O-9 pre-D2 checks, where the owner re-confirms or revises the Option A acceptance and its observations OB-S2-1 to OB-S2-4.
> - **Limitations:** this record does not establish that the password was exposed or misused, and authorises no password change, credential rotation or configuration change. F-7.2-1 remains OPEN.
>
> **Step 7.4 outcome (14 December 2026): CLOSED – PASS WITH OBSERVATIONS, on the owner's explicit decision (Option A of the step 7.4 decision paper). This supersedes the step 7.4 status notes that follow, which are kept as history.**
>   1. **Basis:** the owner's credential and key-usage statement was given on 13 December 2026, including the extended scope on ChatGPT (step 7.4-2); the Development API key inventory (7.4-1) is PASS WITH OBSERVATIONS; S-1, S-2 and G-2 are CLOSED, PASS WITH OBSERVATIONS; G-3 is CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS; G-4 is CLOSED – CONCLUDED WITH LIMITATIONS. Step 7.4 had no approved closure criteria of its own; the owner decided its closure by choosing Option A. Step 7.4 corresponds to the O-7 PASS-criterion element "the statement given".
>   2. **Meaning:** step 7.4's documented scope has been completed to the extent obtainable within the approved boundaries. Closure does **not** establish historical key usage, the absence of exposure, or that historical OAuth activity did not occur.
>   3. **Evidence basis:** mostly owner-reported, owner-observed or owner-confirmed, and not upgraded by this closure; the repository checks are Claude-verified.
>   4. **Observations and limitations retained:** all observations, limitations, exclusions and unknowns of 7.4-1, 7.4-2, S-1, S-2, G-2, G-3 and G-4, including: historical OAuth usage and the original authorisation date cannot be established within the approved boundaries; key creation, last-used and enabled status not established; G-3.3 to G-3.5, work email and messaging excluded, unknown; Gap 1 not performed; G-4's "ChatGPT history" part not examined. The F-G3-1, R-G3-1 and R-G3-2 records and their conditions, R-G3-3 under S-2, and all reassessment triggers remain in force.
>   5. **Carried forward as OPEN:** F-7.2-1 (OPEN; **NOT RISK-ACCEPTED**; historical usage **UNVERIFIED** for Development and Production) and U-2 (OPEN; **UNVERIFIED**). See the F-7.2-1 status and the U-2 entry.
>   6. **Not affected:** O-7 remains OPEN until its separate closure conditions are explicitly confirmed: (a) the O-7 PASS criterion ("No unexplained token or integration; MFA status recorded; the statement given") is assessed as a whole; (b) the O-7 review condition "keys shared means review before A4" is explicitly confirmed as satisfied or not; (c) the owner's separate explicit closure decision. *(Updated 15 December 2026: O-7 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure decision; see the O-7 closure record.)* O-8 is not decided and the R-G3-2 reassessment is pending: both remain separate owner decisions. *(Historical, as at the step 7.4 closure; superseded on 14 December 2026: the owner decided O-8 Option (a) and the R-G3-2 reassessment is in progress; see the O-8 decision record and R-G3-2 item 7.)* O-9 has not been performed.
>   7. **Step 7.4 closure does not constitute risk acceptance, does not close F-7.2-1, does not establish that historical OAuth activity did not occur, and does not authorise A4 or D2.**
>   8. **Carrying forward is not acceptance:** Carrying F-7.2-1 into the A4 readiness report as an OPEN security finding is a reporting requirement (Step 5) and is distinct from formal risk acceptance, which has not been given. Whether A4 may be approved while F-7.2-1 is OPEN and not risk-accepted is not settled by the existing documents and remains the owner's separate decision.
>   9. **Authorisations:** none. No remediation, credential rotation, configuration change, plan upgrade, SQL, A4 or D2 activity is authorised, and none was performed.
>
> **Step 7.4 current status (2026-12-14, updated for G-4): remains OPEN, IN PROGRESS.** G-3 CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS; G-4 CLOSED – CONCLUDED WITH LIMITATIONS (organisation Audit Logs unavailable on the Free plan; G-4.2 not performed; see the G-4 record). F-7.2-1 OPEN (historical usage unverified); U-2 OPEN; O-7 OPEN. This update records G-4's closure only: it makes no step 7.4 closure assessment and does not change step 7.4's closure criteria, which remain for the owner's separate decision. The notes that follow are kept as history.
>
> **Step 7.4 current status (2026-12-14): remains OPEN, IN PROGRESS.** G-3 CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS (14 December 2026; see the G-3 record). G-4 OPEN (optional, not started). F-7.2-1 OPEN; U-2 OPEN; O-7 OPEN. This update records G-3's closure only: it makes no step 7.4 closure assessment and does not change step 7.4's closure criteria. The 2026-12-13 note that follows is kept as history.
>
> **Step 7.4 remains PENDING on G-3 and G-4** (updated 2026-12-13: G-2 CLOSED, PASS WITH OBSERVATIONS; see the G-2 result above). Original checklist scope (historical; G-2 is now closed): G-2 (key created/last-used/enabled status, look-only), G-3 (where the public-type keys exist now, owner's confirmation), G-4 (optional F-7.2-1 history checks: Audit Logs, ChatGPT history; separate approval). U-2 OPEN. **F-7.2-1 OPEN.**
>
> **Step 7.3 outcome (2026-12-13): CLOSED, PASS WITH OBSERVATIONS.**
>
> - **7.3-A, Development project MFA settings: PASS WITH OBSERVATIONS.** Owner-provided screenshots of Authentication → Multi-Factor Authentication for `Claude-learning-hub-dev` (`…/dashboard/project/efvgqmkjscwwmosathan/auth/mfa`), dated 13 December 2026, 17:37 IST (+05:30); the image shows the time only, and the date and time zone are the owner's confirmation. Inspected by Claude; shared with ChatGPT. The orange "PRODUCTION" badge beside `main` is the default-branch label (O-1), not the Production project.
> - As displayed: TOTP (App Authenticator) **Enabled**; maximum per-user MFA factors **10**; Phone **Disabled**; Phone OTP length 6; "SMS MFA is only available on the Pro Plan and above"; "Limit duration of AAL1 sessions" **ON** ("A user's session will be terminated unless they verify one of their factors within 15 minutes of initial sign-in"). All "Save changes" buttons inactive; no setting changed.
> - MFA factors are **available**; MFA is **not mandatory**. **Administrator MFA is not enforced** (no `aal2` check in the application or the Phase 2 rules; enrolment not required; no administrator exists on Development). Accepted by design for Stage D under decision D-13 (admin MFA before the public launch, Phase 3f).
>
> - **7.3-B, owner's Supabase account MFA: PASS WITH OBSERVATIONS.** Owner-provided Account Security screenshot at `supabase.com/dashboard/account/security` (account level; no project opened), inspected by Claude. As displayed: Multi-factor authentication lists **"Claude Learning - Authenticator" (added 13 Dec 2026, 18:13:37 +0530)** and **"Claude Learning - Backup Authenticator" (added 13 Dec 2026, 18:17:35 +0530)**; Sign-in methods list GitHub (account `jaykaransingh9388ai`; email redacted by the owner), Email address (redacted by the owner), Password "Configured", and ChatGPT "Link your ChatGPT account to sign in with ChatGPT" with a **Connect** button: **ChatGPT sign-in is currently not connected, as evidenced on 13 December 2026.** This current-state observation does not establish the absence of historical ChatGPT authorisation; **F-7.2-1 remains OPEN**. The page address carried the referral tag `utm_source=chatgpt.com`, which records how the page was opened, not an account connection. The factor type is not displayed; "authenticator app" is the owner's statement.
> - Owner's confirmation: account MFA was **not enabled before 13 December 2026**; both entries were added by the owner on 13 December 2026 (an account security change made by the owner, not part of a look-only inspection); password sign-in configured; GitHub sign-in already connected before this activity.
> - **Both authenticator entries are on the same phone. This is not an independently available device-level backup.**
> - **Factor registration versus enforcement:** registration of two authenticator factors on the account is evidenced. Enforcement of MFA across **all** authentication routes is **not** evidenced: whether sign-in through **GitHub OAuth** requires the Supabase authenticator is **unconfirmed and remains OPEN** (U-2). Password sign-in with the authenticator was not separately tested either.
>
> **Observations:**
> - **OB-7.3-1 (historical, retained):** the owner's Supabase account had **no MFA before 13 December 2026**; MFA was added on 13 December 2026 (18:13 and 18:17 IST). The period without account MFA overlaps the period during which the ChatGPT authorisation existed (F-7.2-1, historical activity unverified).
> - **OB-7.3-2:** primary and backup authenticators are on the same phone; loss or reset of that phone affects both (lockout risk).
> - **OB-7.3-3:** GitHub sign-in is connected to the Supabase account, so the GitHub account is an access route to Supabase; MFA enforcement on that route is unconfirmed (U-2, OPEN).
> - **OB-7.3-4:** ChatGPT sign-in is currently not connected, as evidenced on 13 December 2026 ("Connect" offered). This does not establish the absence of historical ChatGPT authorisation; F-7.2-1 remains OPEN.
> - **G-7.3-1:** administrator MFA not enforced; accepted by design for Stage D (D-13).
> - **G-7.3-2:** the effect of "Limit duration of AAL1 sessions" on users with no factor is not confirmed by the screen wording.
>
> **Unverified:**
> - **U-1:** the date and time zone of the 7.3-A screenshots rest on the owner's confirmation.
> - **U-2 (OPEN):** whether sign-in through GitHub OAuth also requires the Supabase authenticator has not been tested; MFA enforcement across all authentication routes is therefore unconfirmed.
> - **U-3:** GitHub two-step verification was last recorded on 2026-12-12 (E-25, owner's report) and has not been re-checked.
> - **U-4:** the AAL1 limit's behaviour for users without a factor (G-7.3-2).
> - **U-5:** account security before 13 December 2026 cannot be improved retrospectively (OB-7.3-1; F-7.2-1).
> - **Added 14 December 2026 (step 7.4 closure):** **U-2 remains OPEN and UNVERIFIED**; carried forward into the A4 readiness report with U-1 to U-5. The O-9 re-confirmation of account MFA and GitHub two-step verification does not test U-2. No check of U-2 is authorised.
> - **Added 14 December 2026 (owner's confirmation):** **U-2: OPEN, UNVERIFIED**, carried forward into the A4 readiness report. No GitHub two-step verification check, additional MFA investigation or live authentication test is authorised. The planned O-9 re-confirmation is unchanged and needs its own approval.
>
> **Possible follow-ups (proposals only; none authorised):** (a) an authenticator or security key on a second device, and offline storage of any recovery codes Supabase offers; (b) a look-only check that GitHub two-step verification is on; (c) admin MFA enrolment at Stage E3 and an `aal2` requirement before launch (D-13), each by separately reviewed proposal; (d) a documentation-only check of the AAL1 limit before Stage E.
>
> **Step 7.2 outcome (2026-12-13): CLOSED, PASS WITH OBSERVATIONS.**
>
> **7.2a, organisation Integrations: PASS, limited to the visible inventory.**
> - **Owner-provided evidence:** Integrations screenshot dated 13 December 2026, from the owner's read-only inspection of `/dashboard/org/axrcerhbbkknodoelefk/integrations` (organisation level; no project opened). As reported by the owner: GitHub: no repository connection displayed; the page shows "Add a connection to link a repository to a project". Vercel: no installed integration displayed; the page shows "Install Vercel integration". Nothing was installed, connected, configured or modified.
> - **Independent review:** the owner reports that ChatGPT visually reviewed the screenshot.
> - **Claude's assessment:** based on the owner's description. The screenshot was not attached to Claude's conversation, and Claude did not inspect it.
>
> **7.2b, OAuth Apps (current state): PASS.** Owner-provided screenshot dated 13 December 2026, visually reviewed by ChatGPT. The screenshot confirms that no published or currently authorised OAuth applications are listed. Historical activity under the previously revoked ChatGPT authorization remains unverified.
>
> **Navigation evidence:**
> - **Organisation menu:** the owner's screenshots of 13-12-2026, 17:01–17:02, supplied in a Word document and inspected by Claude, show organisation `jaykaransingh` (FREE) at `/dashboard/org/axrcerhbbkknodoelefk`, with the menu Projects, Team, Integrations (tooltip "Go to Organization Integrations"), Usage, Billing, Organization Settings.
> - **Organization Settings:** the owner's earlier screenshots, inspected by Claude, show Connections containing OAuth Apps only, and Compliance listing Audit Logs, Audit Log Drains and Legal Documents.
>
> **Scope and limitations:**
> - **L-1:** F-7.2-1's historical activity is unresolved.
> - **L-2:** only the integration types the page lists (GitHub, Vercel) were checked.
> - **L-3:** project-level settings were not inspected; neither project was opened.
> - **L-4:** each result shows the current state only; O-9 repeats it.
> - **L-5:** the step 7.2a assessment rests on the owner's description; Claude did not receive the Integrations screenshot.
>
> **Observations (facts only, no conclusions drawn):**
> - **OB-1:** organisation Usage page: "Log Query 162.9 / 100 GB, displayed in orange." Recorded as an observation only; any Usage investigation must be separately proposed and approved.
> - **OB-2:** "Monthly active users 3 / 50,000", an organisation-wide figure covering both projects. Recorded only.
> - **OB-3:** dashboard banner announcing scheduled maintenance on 15 Dec, 19:45 to 20:45 (time zone not shown).
> - **OB-4:** Organization Settings: Supabase Assistant opt-in level "Disabled".
>
> **F-7.2-1 status (2026-12-13): OPEN security finding, not closed.**
> - Organisation-wide ChatGPT OAuth permissions were identified: all current and future projects; Read and Write on Projects, Database Management, Edge Functions and Environment; Read on Organizations, Analytics, Secrets and Storage; SQL execution as `postgres`; database password reset.
> - Revocation confirmed on 13 December 2026.
> - Original authorisation date unknown.
> - Historical usage unverified; potential historical activity remains unresolved.
> - The current-state OAuth Apps result (step 7.2b, PASS) does not close this finding.
> - Carried into step 7.4 (the owner's statement on whether ChatGPT was ever given credentials or used for Supabase operations) and into the A4 readiness report.
> - Any further look-only investigation (for example Audit Logs, subject to plan limits) or remediation (for example key or database-password rotation) needs a separate proposal and approval.
> - **Added 2026-12-14 (G-4):** G-4 CLOSED – CONCLUDED WITH LIMITATIONS. Organisation Audit Logs are unavailable on the Free plan (G-4.1, owner-observed, 14 December 2026); G-4.2 was not performed. **F-7.2-1 remains OPEN; historical usage unverified** (Development and Production). Closing G-4 is not closure or acceptance of F-7.2-1. Carried into the A4 readiness report as an OPEN security finding.
> - **Added 14 December 2026 (step 7.4 closure):** step 7.4 CLOSED – PASS WITH OBSERVATIONS (owner's decision, Option A). **F-7.2-1 remains OPEN and is NOT RISK-ACCEPTED; historical usage remains UNVERIFIED** for Development and Production. Step 7.4 closure does not close F-7.2-1 and does not establish that historical OAuth activity did not occur. Carrying F-7.2-1 into the A4 readiness report as an OPEN security finding is a reporting requirement (Step 5) and is distinct from formal risk acceptance, which has not been given. Whether A4 may be approved while F-7.2-1 is OPEN and not risk-accepted is not settled by the existing documents and remains the owner's separate decision.
> - **Added 14 December 2026 (owner's confirmation):** **F-7.2-1: OPEN; NOT RISK-ACCEPTED; historical usage UNVERIFIED** for Development and Production. No inference is drawn that no historical activity occurred, and no formal risk acceptance is given. Carried forward into the A4 readiness report. Whether its permissions could retrieve project API keys is recorded as an additional limitation of the R-G3-2 renewal (item 7, pending the owner's final approval; *updated 15 December 2026:* renewal effective from 15 December 2026), not as acceptance of F-7.2-1. The renewal's effectiveness does not change F-7.2-1, which remains OPEN and NOT RISK-ACCEPTED.
>
> **Step 7.2 security finding F-7.2-1 (recorded 2026-12-13; documentation approved by the owner). Step 7.2 remains OPEN.** *(Superseded 2026-12-13 for step 7.2: CLOSED, PASS WITH OBSERVATIONS. F-7.2-1 itself remains OPEN.)*
>
> | | Status | Detail |
> |---|---|---|
> | Status | **OPEN** | Not closed by the current-state result (step 7.2b PASS); potential historical activity unresolved |
> | Authorisation existed | **Confirmed** | A ChatGPT OAuth authorisation on the Supabase organisation `jaykaransingh`: organisation-wide access to all current and future projects (including Production and Development); Read and Write on Projects, Database Management, Edge Functions and Environment; Read on Organizations, Analytics, Secrets and Storage; permission to execute SQL as `postgres` and to reset the database password |
> | Revocation | **Confirmed** | Revoked by the owner on 2026-12-13 as a preventive measure. **Current wording:** Owner-provided screenshot dated 13 December 2026, visually reviewed by ChatGPT. The screenshot confirms that no published or currently authorised OAuth applications are listed. Historical activity under the previously revoked ChatGPT authorization remains unverified. *(Superseded wording, corrected at the owner's direction on 2026-12-13: "Independently verified through a Supabase Authorized Apps screenshot (by the owner's independent review; Claude has not seen it).")* Claude performed no revocation and has no Supabase access |
> | Original authorisation date | **Unknown** | Not shown; not estimated |
> | Historical use or activity | **Unverified** | No evidence either way on whether it was used, ran SQL, changed settings, read secrets or reset the database password |
> | Application dependency | **None found** (Claude, read-only repository review, 2026-12-13) | No code, configuration, environment variable, workflow or package uses the connection. The website uses only `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` with email-and-password sign-in; Netlify builds with those two settings; the repository has no automated workflows. Revocation does not affect the website, sign-in, Netlify or Development's operation |
>
> **Why it matters:** the Stage D evidence assumes only the owner, through the dashboard, could change Development. While the authorisation existed, a third-party application could also do so, on Production too. D2's own pre-flight assertions (marker, zero users, expected objects) limit but do not remove the risk of an unnoticed change.
>
> **Follow-ups (each subject to separate owner approval; none authorised now):**
> - Step 7.2a: assess organisation Integrations (still OPEN). *(Done 2026-12-13: PASS.)*
> - Step 7.4: the owner's confirmation on ChatGPT's use (see below).
> - Possible later proposal, not made now: rotation of Development keys or database password, depending on step 7.4. Production is outside this plan's scope; any Production review or rotation is the owner's separate decision.
>
> **N-6 limitation (N-6 not reopened):** the 2026-12-12 membership check covered people, not connected applications, so it could not detect this authorisation. Its result stands; the gap is covered by step 7.2 and by the O-9 connected-application review.
>
> **Step 7.1 outcome (2026-12-13): CLOSED, PASS**, on the owner's direct inspection and confirmation (not independently verified by Claude). Supabase Account → Access Tokens, reviewed 2026-12-13 at about 16:00 IST: **no personal access tokens found.** No token was generated, revoked, deleted or modified. **O-7 as a whole remains OPEN**; step 7.2 (connected applications, organisation integrations, OAuth apps) issued 2026-12-13.
>
> **Status (2026-12-13): IN PROGRESS.** Guided one sub-step at a time: 7.1 access tokens (issued 2026-12-13); 7.2 integrations / OAuth apps; 7.3 account MFA; 7.4 the owner's key-usage statement. Look-only: no token, integration or security setting is generated, revoked, deleted or changed; no token value or secret is requested or recorded. An unfamiliar token or integration is recorded for investigation, not assumed malicious and not removed.

| | |
|---|---|
| **Known** | Supabase organisation: 1 member (the owner). GitHub: 0 collaborators; 2FA and secret scanning on |
| **Unresolved** | Who holds the Development keys; Supabase access tokens and integrations; Supabase account MFA |
| **Why it matters** | With the project ID public, only the keys limit who can call Development |
| **Owner's instructions** | Look-only:<br>• Supabase → Account → Access Tokens (names and dates only, **never the token**);<br>• Organization → Integrations;<br>• the account's MFA status.<br>Then a statement on where the Development keys have been used or pasted.<br>**Step 7.4 scope extended (2026-12-13):** the statement must also say whether ChatGPT was ever given Supabase credentials (keys, database password, connection strings) or used to perform Supabase operations (SQL, settings, password reset). Subject to the owner's confirmation |
| **PASS** | No unexplained token or integration; MFA status recorded; the statement given |
| **FAIL or review** | An unknown token or integration, or keys shared, means review before A4 |
| **PENDING** | Not checked |

### O-8: the `service_role` decision

See the Step 4 analysis below. **Owner's decision:** (a) accept, or (b) request a separate grant proposal.

> **O-8 closure (15 December 2026): CLOSED – PASS WITH OBSERVATIONS, on the owner's explicit closure confirmation (O8-3), effective 15 December 2026. This supersedes the O-8 status statements below ("O-8 remains OPEN …"), which are kept as history. The O-8 decision record below remains in force.**
>   1. **Decision criterion** (register, O-8): "(a) accept that `service_role` cannot call Phase 2 functions directly, after confirming that no Stage E step needs it". Option (a) was approved by the owner on 14 December 2026. **Precondition, owner-confirmed on 15 December 2026 (O8-1):** the owner accepts the Step 4 repository analysis as satisfying the precondition: based on the reviewed repository and the planned Stage E steps, no planned Stage E activity requires direct `service_role` EXECUTE access to the 22 Phase 2 functions. This is acceptance of the documented repository analysis, not a claim of hosted-environment testing.
>   2. **Closure conditions** (decision record, item 7): (a) the owner's final approval of the R-G3-2 reassessment at O-8: met (approval 15 December 2026; renewal with amendment effective from 15 December 2026); (b) the decision recorded in committed documentation: met (commit `514cc22`, with later updates in `31d090a` and `5311fb2`, on the feature branch `claude/beautiful-hypatia-d5zt76`); (c) the owner's separate explicit closure confirmation: given (O8-3), effective 15 December 2026.
>   3. **Restrictive design remains accepted (O8-2):** no additional EXECUTE grants on the 22 Phase 2 functions; no D2 SQL changes (selected file `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`, SHA-256 `369e3e2c375cbdc9674336a220e023aa3e942a41162b274309b5ad79140baac5`, unchanged); any future server-side RPC requirement must undergo a separate technical review and receive an explicit grant proposal and the owner's approval.
>   4. **Observations retained (O8-2):** (1) the expected post-D2 position (direct RPC refused; triggers and table access unaffected) is technical inference from PostgreSQL privilege rules, not tested on a hosted project; (2) the `service_role` EXECUTE gap is not covered by any D2 check (P5, Q5, Q11); (3) the local rehearsal is not representative of Development for this path (locally, 20 of 22 calls would be allowed); (4) any future server-key feature would need explicit grants after a separate technical review; (5) O-8 does not reduce the R-G3-2 risk, because `service_role` keeps its table access and bypasses RLS; (6) the documentation is committed on the feature branch only, not merged to `main`.
>   5. **Meaning:** documentation-only closure of a design decision. It changes no technical control, grant, credential or configuration; it does not test the post-D2 position; it does not reduce the R-G3-2 risk.
>   6. **Not affected:** F-7.2-1 OPEN and NOT RISK-ACCEPTED, historical OAuth usage UNVERIFIED; U-2 OPEN and UNVERIFIED; R-G3-2 effective, with mandatory reassessment at O-9; O-9 not performed; A4/D2 NOT AUTHORISED; O-7 CLOSED – PASS WITH OBSERVATIONS (unchanged).
>   7. **Authorisations:** none. No SQL, Supabase access, grant change, D2 change, credential or configuration change, A4, O-9 or D2 activity is authorised.
>
> **O-8 decision (14 December 2026): Option (a) APPROVED by the owner. O-8 remains OPEN pending its separate closure confirmation.** *(Updated 15 December 2026: O-8 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure confirmation; see the O-8 closure record.)*
> 1. **Decision:** accept the restrictive `service_role` design. No additional direct EXECUTE grants for `service_role` on the 22 Phase 2 functions. No modification to the approved D2 SQL (selected file `stage-d-opt1yes-opt2yes-efvgqmkjscwwmosathan.sql`, SHA-256 `369e3e2c375cbdc9674336a220e023aa3e942a41162b274309b5ad79140baac5`, unchanged).
> 2. **Basis:** the Step 4 analysis below; `STAGE_D_A3_RESULTS_REPORT.md` §6 and §6a. **Repository-verified:** `src/` does not reference `service_role`; the repository has no Edge Function, server function or automated workflow; Phase 2 suite tests A21 to A23 expect `service_role` to be denied.
> 3. **Expected post-D2 position on Development (technical inference from PostgreSQL privilege rules; not a hosted test):**
>    - **Direct RPC:** `service_role` holds no direct EXECUTE on the 22 Phase 2 functions, so calls such as `/rest/v1/rpc/<function>` made with the server key are refused (locally, 20 of 22 would be allowed; the local rehearsal is not representative of this path);
>    - **Trigger behaviour:** unaffected; EXECUTE on a trigger function is checked when the trigger is created, not when it fires;
>    - **Table access:** unaffected; `service_role` keeps its table grants through the REST API and bypasses RLS as usual.
> 4. **Future requirement:** any future direct `service_role` RPC requirement must undergo a separate technical review and an explicit grant proposal, approved by the owner.
> 5. **Limitations:** the gap is not covered by any D2 check (P5, Q5, Q11); the post-D2 position is inferred, not tested on a hosted project.
> 6. **R-G3-2:** this decision is the first trigger event under R-G3-2 condition 1. See R-G3-2 item 7.
> 7. **Remaining for O-8 closure:** (a) the owner's final approval of the R-G3-2 reassessment at O-8 (item 7) *(updated 15 December 2026: owner approval 15 December 2026; renewal with amendment EFFECTIVE from 15 December 2026 after the owner's fresh confirmations of C1, C2 and C4 on 15 December 2026; R-G3-2 item 7.8)*; (b) this decision recorded in committed documentation; (c) the owner's separate explicit O-8 closure confirmation. *(Updated 15 December 2026: all three conditions met; see the O-8 closure record.)*
> 8. **Not affected:** O-7 remains OPEN. F-7.2-1 remains OPEN and NOT RISK-ACCEPTED. U-2 remains OPEN and UNVERIFIED. O-9 has not been performed. **A4/D2: NOT AUTHORISED.** *(Updated 15 December 2026: O-7 CLOSED – PASS WITH OBSERVATIONS on the owner's explicit closure decision; see the O-7 closure record.)*
> 9. **Authorisations:** none. No SQL, grant change, D2 change, configuration change, A4, O-9 or D2 activity is authorised.

### O-9: pre-D2 repeats

| | |
|---|---|
| **When** | Immediately before D2. **Not now.** It only makes sense once A4 approval is being sought for a specific session |
| **What** | N-1 (Netlify variables), N-2 (deploys), N-3 (live bundle), N-4a (users), N-4d (logs), as in the isolation record. Also (added 2026-12-13): the owner re-confirms the O-6 Option C commitment; the O-5 observations are carried forward and N-4d is repeated with the proven pathname filter (`rest/v1`, `auth/v1/signup`, `auth/v1/token`, `auth/v1/recover`, `auth/v1/user`, Status not equal to 200). **Added 2026-12-13 (F-7.2-1): connected-application review** — organisation Integrations, Authorized Apps and Account → Access Tokens show no third-party application or token other than any explicitly reviewed and accepted. **Added 2026-12-13 (step 7.2):** the review covers the organisation Integrations page (`/org/…/integrations`) as well as OAuth Apps and Account → Access Tokens; the D2 session is not to be scheduled inside a notified Supabase maintenance window (for example 15 Dec, 19:45 to 20:45, as displayed). **Added 2026-12-13 (step 7.3):** re-confirm that the owner's Supabase account MFA is still enrolled and that GitHub two-step verification is on. **Added 2026-12-13 (step 7.4):** scheduled review of the S-1 and S-2 owner risk acceptances and their reassessment triggers. **Added 2026-12-14 (G-3):** scheduled review of F-G3-1, R-G3-1 and the G-3 reassessment triggers; O-9 is also a mandatory reassessment point for the conditional, time-limited R-G3-2 acceptance. Per the R-G3-2 record (effective 14 December 2026): mandatory reassessment at O-8 or O-9, whichever occurs first; if the acceptance is renewed after the first event, a further mandatory reassessment must take place at the remaining event; neither event automatically renews or extends the acceptance. The R-G3-2 acceptance must also be reassessed before Development holds any real or personal data, before the Production stages begin, and immediately if any additional credential copy, any misuse or any unexpected activity is identified. The read-only check for unexpected users under R-G3-1 remains deferred and requires separate approval. O-9 has not been performed. **Updated 14 December 2026 (O-8 decision):** the 14 December 2026 R-G3-2 acceptance referred to above ceased at the O-8 decision; no R-G3-2 acceptance is currently in force. If the renewal with amendment is approved, O-9 is its further mandatory reassessment (R-G3-2 item 7). **Updated 15 December 2026:** the renewal with amendment is effective from 15 December 2026 (owner approval and fresh owner confirmations of C1, C2 and C4, both 15 December 2026); O-9 is its further mandatory reassessment. O-9 has not been performed. |
| **PASS** | The same results as on 2026-12-12 |
| **FAIL** | Any change pointing at Development, or any user or app traffic; or any unexpected connected application or token (stop D2 for review) |

## Step 4: O-8 analysis (Stage E review)

**Observed** (`supabase/DEV_ENVIRONMENT_PLAN.md` Stage E; `supabase/PHASE2_REVIEW.md` V6–V20; the Phase 2 test suite build):

| Planned activity | Role used | Direct `service_role` RPC on a Phase 2 function? |
|---|---|---|
| E1 Auth settings; E2 local site against Development | Dashboard; anon key | No |
| E3 sign-up, then `select public.bootstrap_admin(…)` in the SQL Editor | Auth service; `postgres` | No (`postgres` owns the functions) |
| E4 verification query | `postgres` | No |
| V6–V9, V11–V15, V20 | anon or authenticated tokens; `postgres` | No |
| **V10** server key: `rpc/bootstrap_admin`, `POST admin_allowlist` | `service_role` | Yes, but it **expects permission denied**. That is the same in both environments (D2 revokes `bootstrap_admin` from `service_role` explicitly) |
| **V16** server key: Auth Admin API soft delete | Auth service (not a `service_role` RPC) | No. It fires the `auth.users` trigger, and trigger firing does not check EXECUTE |
| V17 dashboard delete; V18 test suite in the SQL Editor | Dashboard; `postgres` | No. The suite's `service_role` tests A21 and A22 expect denial on `bootstrap_admin` and `revoke_admin` |
| Website (`src/`) | anon or authenticated | No. `service_role` is not referenced |

**Finding:** no planned Stage D or Stage E activity requires `service_role` to execute a Phase 2 function directly. Every planned `service_role` function call expects denial, in both environments.

**Practical implications of the gap**
- After D2, a script or tool using the server key to call `/rest/v1/rpc/<Phase 2 function>` on Development gets "permission denied". Locally, 20 of 22 would work. Nothing planned does this.
- Unaffected:
  - sign-up and user updates (triggers);
  - the website;
  - the dashboard;
  - the SQL Editor;
  - the `service_role` key's table access through the REST API: table grants are not covered by this gap, and RLS is bypassed as usual.
- **Residual risk:**
  - local and Development behaviour differ for `service_role` RPC, so a future server-side feature (for example an Edge Function using the server key) would need explicit grants;
  - the local rehearsal does not represent Development for that path.

**Recommendation**
- Option (a): **accept the gap** for A4. It is restrictive, matches the stated principle that the server key cannot manage the admin, and no planned step needs it.
- Record that any future server-key RPC use needs a separately reviewed grant proposal.
- No grant or SQL change is proposed.

## Step 5: final A4 readiness report (to be prepared after O-7 and O-8 are resolved)

Added 2026-12-13. The report will be a new, separately identified document; it does not overwrite this plan or any earlier evidence. It must contain:
- the closure register for O-1 to O-9 (O-9 shown as outstanding pre-execution checks);
- the evidence register, distinguishing **owner-reported** evidence from evidence **independently checked** (by the independent reviewer or by Claude);
- the A3 observations and limitations: checker B3 FAIL and the `implicit` annotation; the unavailable original D1a execution screenshot;
- **the Stage C G1–G3 evidence limitations**, carried forward explicitly (source `STAGE_C_FINAL_AUDIT.md` §8; `STAGE_C_RISK_REGISTER.md` F7):
  - G1: the C3 snapshot CSV;
  - G2: the full C3 checker output;
  - G3: the C1 → C3 schema comparison output;
  - all three were reviewed by the independent reviewer but are not available to Claude and not archived. **They are not recreated and no C3 query is rerun.** The independent safety net remains D2's own pre-flight assertions of the expected state;
- the O-5 observations accepted by the owner, and the O-6 commitment;
- step 7.2 outcome, evidence attribution (owner-provided screenshots; ChatGPT's visual review as reported by the owner; Claude's assessment and what Claude did and did not inspect) and limitations L-1 to L-5;
- observations OB-1 to OB-4, recorded as observations only;
- step 7.3 outcome: observations OB-7.3-1 to OB-7.3-4, G-7.3-1 and G-7.3-2, unverified items U-1 to U-5 (U-2 OPEN and UNVERIFIED), and the historical absence of account MFA before 13 December 2026;
- step 7.4: the key inventory, the owner's credential statement, the S-1 and S-2 owner risk acceptances (S-1 CLOSED PASS WITH OBSERVATIONS; S-2 CLOSED – PASS WITH OBSERVATIONS (owner's closure confirmation dated 14 December 2026; previously OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING); S-2 safeguards owner-reported, not independently verified; including possible historical copies of the database password in employer-managed systems, and the potential, unverified pre-D2 exposure), the G-2 key metadata result (CLOSED, PASS WITH OBSERVATIONS; owner-observed; creation, last-used and enabled status not shown or not conclusively established; legacy keys retire in early 2027; historical usage and exposure not established) the G-3 result (CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS, 14 December 2026: exclusions G-3.3 to G-3.5 and their unknowns, OB-G3-1, OB-G3-2, F-G3-1, the R-G3-1 acceptance and the conditional, time-limited R-G3-2 acceptance with its reassessment conditions; not an elimination of exposure) and the G-4 result (CLOSED – CONCLUDED WITH LIMITATIONS, 14 December 2026: organisation Audit Logs unavailable on the Free plan; G-4.2 not performed; F-7.2-1 historical usage unverified) and the step 7.4 closure (CLOSED – PASS WITH OBSERVATIONS, 14 December 2026, owner's decision, Option A; not a risk acceptance);
- the commit `67fbf8a` evidence limitation (complete diff not independently inspected in ChatGPT);
- F-7.2-1 (OPEN security finding, NOT RISK-ACCEPTED; the ChatGPT OAuth authorisation): confirmed scope and revocation, unknown authorisation date, unverified historical use, the step 7.4 confirmation, and the N-6 limitation; the G-4 limitation (organisation Audit Logs unavailable on the Free plan, so historical use, on Development and Production, could not be investigated); its inclusion as an OPEN finding is not a risk acceptance, and whether A4 may be approved while it remains OPEN and not risk-accepted is the owner's separate decision;
- the O-7 closure (CLOSED – PASS WITH OBSERVATIONS, 15 December 2026, owner's explicit closure decision): the PASS criterion and the keys-shared review condition as confirmed by the owner (D-1, D-2), with all its observations and limitations; the closure does not establish that no exposure occurred;
- the `service_role` design decision (O-8: owner's decision Option (a), 14 December 2026; O-8 CLOSED – PASS WITH OBSERVATIONS, 15 December 2026, with its six observations; Stage E precondition owner-confirmed on the Step 4 repository analysis, not hosted-tested; restrictive; no additional EXECUTE grants; no modification to the approved D2 SQL; any future direct `service_role` RPC requirement needs a separate technical review and explicit approval; post-D2 position inferred, not hosted-tested);
- the R-G3-2 reassessment at O-8 (cessation of the 14 December 2026 acceptance at the O-8 decision; the renewal with amendment (owner approval 15 December 2026; effective from 15 December 2026, time of day not recorded, after the owner's fresh confirmations of C1, C2 and C4 on 15 December 2026); the fresh owner confirmations of C1, C2, C4 and B6 (14 December 2026) and of C1, C2 and C4 (15 December 2026), as owner knowledge statements, not technical verification; the additional limitation on the historical OAuth permissions) and the further mandatory reassessment at O-9;
- the security and operational risk assessment and the outstanding technical risks;
- the pre-D2 verification checklist (O-9);
- D2 file identification with its SHA-256 re-verified at the time of the report;
- remaining dependencies and the evidence and approval requirements;
- a recommendation, READY FOR A4 APPROVAL or NOT READY, and an explicit A4 approval request. **The report does not approve A4.**
