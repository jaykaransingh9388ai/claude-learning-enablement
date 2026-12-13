# Stage D: A4 readiness plan (O-3 to O-9)

> **CURRENT STATUS, 2026-12-13 (documentation reconciled). This supersedes the 2026-12-12 notes below for current status; those notes and the Step 1 snapshot are kept as history.**
> - **CLOSED:** O-1 (resolved), O-2, O-3 (PASS), O-4 (PASS), O-5 (PASS WITH OBSERVATIONS), O-6 (PASS, owner's Option C commitment).
> - **OPEN:** O-7 (in progress: 7.1 CLOSED PASS; 7.2 CLOSED PASS WITH OBSERVATIONS; 7.3 CLOSED PASS WITH OBSERVATIONS; F-7.2-1 OPEN (historical usage unverified); 7.4 IN PROGRESS: 7.4-1 PASS WITH OBSERVATIONS, S-1 CLOSED PASS WITH OBSERVATIONS on the owner's risk acceptance, S-2 CLOSED – PASS WITH OBSERVATIONS (owner's closure confirmation dated 14 December 2026; Option A acceptance 13 December 2026; safeguards owner-reported, not independently verified; previously OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING), G-2 CLOSED PASS WITH OBSERVATIONS (owner-observed, not independently verified), G-3 and G-4 open),
> - **Commit `67fbf8a` (`IMPLEMENTATION_STATUS.md` wording correction):** accepted by the owner as PASS WITH DOCUMENTED EVIDENCE LIMITATION. The complete diff attachment could not be independently inspected in ChatGPT. O-8 (owner's decision pending), O-9 (pre-D2 repeats; performed only immediately before a proposed D2 session).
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

### O-9: pre-D2 repeats

| | |
|---|---|
| **When** | Immediately before D2. **Not now.** It only makes sense once A4 approval is being sought for a specific session |
| **What** | N-1 (Netlify variables), N-2 (deploys), N-3 (live bundle), N-4a (users), N-4d (logs), as in the isolation record. Also (added 2026-12-13): the owner re-confirms the O-6 Option C commitment; the O-5 observations are carried forward and N-4d is repeated with the proven pathname filter (`rest/v1`, `auth/v1/signup`, `auth/v1/token`, `auth/v1/recover`, `auth/v1/user`, Status not equal to 200). **Added 2026-12-13 (F-7.2-1): connected-application review** — organisation Integrations, Authorized Apps and Account → Access Tokens show no third-party application or token other than any explicitly reviewed and accepted. **Added 2026-12-13 (step 7.2):** the review covers the organisation Integrations page (`/org/…/integrations`) as well as OAuth Apps and Account → Access Tokens; the D2 session is not to be scheduled inside a notified Supabase maintenance window (for example 15 Dec, 19:45 to 20:45, as displayed). **Added 2026-12-13 (step 7.3):** re-confirm that the owner's Supabase account MFA is still enrolled and that GitHub two-step verification is on. **Added 2026-12-13 (step 7.4):** scheduled review of the S-1 and S-2 owner risk acceptances and their reassessment triggers |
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
- step 7.3 outcome: observations OB-7.3-1 to OB-7.3-4, G-7.3-1 and G-7.3-2, unverified items U-1 to U-5, and the historical absence of account MFA before 13 December 2026;
- step 7.4: the key inventory, the owner's credential statement, the S-1 and S-2 owner risk acceptances (S-1 CLOSED PASS WITH OBSERVATIONS; S-2 CLOSED – PASS WITH OBSERVATIONS (owner's closure confirmation dated 14 December 2026; previously OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING); S-2 safeguards owner-reported, not independently verified; including possible historical copies of the database password in employer-managed systems, and the potential, unverified pre-D2 exposure), the G-2 key metadata result (CLOSED, PASS WITH OBSERVATIONS; owner-observed; creation, last-used and enabled status not shown or not conclusively established; legacy keys retire in early 2027; historical usage and exposure not established) and the remaining items G-3 and G-4;
- the commit `67fbf8a` evidence limitation (complete diff not independently inspected in ChatGPT);
- F-7.2-1 (OPEN security finding; the ChatGPT OAuth authorisation): confirmed scope and revocation, unknown authorisation date, unverified historical use, the step 7.4 confirmation, and the N-6 limitation;
- the `service_role` design decision (O-8);
- the security and operational risk assessment and the outstanding technical risks;
- the pre-D2 verification checklist (O-9);
- D2 file identification with its SHA-256 re-verified at the time of the report;
- remaining dependencies and the evidence and approval requirements;
- a recommendation, READY FOR A4 APPROVAL or NOT READY, and an explicit A4 approval request. **The report does not approve A4.**
