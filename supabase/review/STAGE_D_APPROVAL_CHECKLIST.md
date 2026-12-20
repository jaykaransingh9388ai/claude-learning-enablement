# Stage D approval checklist

> **Version 3, 2026-12-12 (v1: commit `76f5623`).** v2.1 added line 4a and made line 5 point to
> `STAGE_D_LOCAL_REHEARSAL.md`. v3: line 4a decided (YES, implemented). v4: line 1 now reviews the v4 package (Q11 column privileges and grant options, `STAGE_D_V4_CHANGELOG.md`).
> **CURRENT STATUS, 14 December 2026; updated 15 December 2026 (A4 readiness: R-G3-2 renewed with amendment, effective from 15 December 2026; O-7 and O-8 CLOSED – PASS WITH OBSERVATIONS). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **O-8: owner's decision Option (a) APPROVED (14 December 2026)** — restrictive `service_role` design; no additional direct EXECUTE grants on the 22 Phase 2 functions; no modification to the approved D2 SQL; any future direct `service_role` RPC requirement needs a separate technical review and explicit approval. Post-D2 position inferred, not hosted-tested. **O-8: CLOSED – PASS WITH OBSERVATIONS (15 December 2026, owner's explicit closure confirmation).** All three closure conditions met (R-G3-2 renewal effective; decision recorded in committed documentation; owner's explicit closure confirmation). Stage E precondition owner-confirmed on the Step 4 repository analysis, not hosted-environment testing. Observations retained: (1) the expected post-D2 position (direct RPC refused; triggers and table access unaffected) is technical inference from PostgreSQL privilege rules, not tested on a hosted project; (2) the `service_role` EXECUTE gap is not covered by any D2 check (P5, Q5, Q11); (3) the local rehearsal is not representative of Development for this path (locally, 20 of 22 calls would be allowed); (4) any future server-key feature would need explicit grants after a separate technical review; (5) O-8 does not reduce the R-G3-2 risk, because `service_role` keeps its table access and bypasses RLS; (6) the documentation is committed on the feature branch only, not merged to `main`. *(Until 15 December 2026: O-8 remained OPEN pending its separate formal closure (committed documentation and the owner's separate closure confirmation).)* *(As recorded on 14 December 2026, O-8 also awaited the owner's final approval of the R-G3-2 reassessment.)* **Updated 15 December 2026:** the owner's approval of the R-G3-2 renewal was received on 15 December 2026; the R-G3-2 renewal with amendment is EFFECTIVE from 15 December 2026; no further owner approval of the R-G3-2 renewal is pending. The R-G3-2 approval itself did not close O-8.
> - **R-G3-2: Previous conditional acceptance ceased at the O-8 decision on 14 December 2026. Renewed with amendment: owner approval 15 December 2026; fresh owner confirmations of C1, C2 and C4 15 December 2026; EFFECTIVE from 15 December 2026 (provisional Medium; Development only; mandatory reassessment at O-9).** *(As recorded on 14 December 2026: renewal with amendment pending the owner's final approval; no renewed acceptance until that approval.)* **Updated 15 December 2026:** owner approval received 15 December 2026; fresh owner confirmations of C1, C2 and C4 received 15 December 2026 (owner knowledge statements; the 14 December 2026 confirmations were not reused); the renewal is **EFFECTIVE from 15 December 2026** (time of day not recorded), not backdated. Approved terms: provisional Medium, no downgrade; Development only; all six conditions retained; mandatory reassessment at O-9; added limitation (Point E) on whether the historical ChatGPT OAuth permissions could retrieve project API keys; historical OAuth usage UNVERIFIED; any credential rotation or compensating control needs its own risk assessment and approval. Fresh owner confirmations of C1, C2, C4 and B6 (14 December 2026) recorded as owner-confirmed statements, not technical verification; they do not by themselves make the renewal effective. B6 remains a separate owner statement, not a substitute for C1, C2 or C4. Owner approval and owner confirmations are owner decisions and knowledge statements, not technical verification. Effectiveness does not establish that any privileged key was accessed, disclosed or misused, and does not establish that none was.
> - **F-7.2-1: OPEN, NOT RISK-ACCEPTED; historical usage UNVERIFIED** (Development and Production); carried forward into the A4 readiness report. No formal risk acceptance.
> - **U-2: OPEN, UNVERIFIED**; carried forward. No GitHub two-step verification check, MFA investigation or live authentication test authorised.
> - **O-7: CLOSED – PASS WITH OBSERVATIONS** (15 December 2026, owner's explicit closure decision; PASS criterion and keys-shared review condition confirmed by the owner, D-1 and D-2; F-7.2-1 OPEN and NOT RISK-ACCEPTED, historical OAuth usage UNVERIFIED; U-2 OPEN and UNVERIFIED; both carried forward; the closure does not establish that no exposure occurred). *(Until 15 December 2026: O-7 remained OPEN pending its separate closure decision.)* **O-9 not performed.** Step 7.4 CLOSED – PASS WITH OBSERVATIONS (unchanged). **CLOSED:** O-1 to O-8 (O-7 and O-8 with observations). **OPEN:** O-9 (not performed).
> - **A4/D2: NOT AUTHORISED.** No SQL, grant change, D2 change, key rotation, regeneration, disabling or deletion, password change, plan upgrade, shared-link deletion or revocation, remediation, configuration change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 14 December 2026 (A4 readiness: step 7.4 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **Step 7.4 (owner's key-usage and credential statement): CLOSED – PASS WITH OBSERVATIONS** (owner's decision, 14 December 2026, Option A). Its documented scope is completed to the extent obtainable within the approved boundaries. All observations, limitations, exclusions, risk-acceptance records and reassessment triggers are retained.
> - **Step 7.4 closure does not constitute risk acceptance, does not close F-7.2-1, does not establish that historical OAuth activity did not occur, and does not authorise A4 or D2.**
> - **F-7.2-1: OPEN, NOT RISK-ACCEPTED; historical usage UNVERIFIED** (Development and Production). Carrying F-7.2-1 into the A4 readiness report as an OPEN security finding is a reporting requirement (Step 5) and is distinct from formal risk acceptance, which has not been given. Whether A4 may be approved while F-7.2-1 is OPEN and not risk-accepted is not settled by the existing documents and remains the owner's separate decision.
> - **U-2: OPEN, UNVERIFIED**, carried forward.
> - **O-7 remains OPEN until its separate closure conditions are explicitly confirmed: (a) the O-7 PASS criterion ("No unexplained token or integration; MFA status recorded; the statement given") is assessed as a whole; (b) the O-7 review condition "keys shared means review before A4" is explicitly confirmed as satisfied or not; (c) the owner's separate explicit closure decision.** **O-8 not decided; R-G3-2 reassessment pending:** separate owner decisions. **O-9 not performed.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. G-2, G-3, G-4, S-1 and S-2 unchanged. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, plan upgrade, shared-link deletion or revocation, remediation, configuration change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-14 (A4 readiness: G-4 closed with limitations). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **G-4 (optional F-7.2-1 history checks): CLOSED – CONCLUDED WITH LIMITATIONS** (owner's decision, 14 December 2026). G-4.1 (owner-observed, 14 December 2026): organisation Audit Logs are not available on the Free plan; no log entries, dates or filters were accessible. G-4.2 was not performed. No upgrade, Audit Log Drains or other route was used.
> - **F-7.2-1: OPEN; historical usage unverified** (Development and Production). Closing G-4 is not closure or acceptance of F-7.2-1. Carried into the A4 readiness report as an OPEN security finding.
> - **G-3: CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS** (unchanged). **S-1, S-2, G-2: CLOSED, PASS WITH OBSERVATIONS** (unchanged).
> - **Step 7.4 remains OPEN, IN PROGRESS**, pending the owner's separate decision on its closure criteria. **O-7 remains OPEN. U-2: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. O-8 not decided; O-9 not performed. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, plan upgrade, shared-link deletion or revocation, remediation, configuration change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-14 (A4 readiness: G-3 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **G-3 (where the key values exist now): CLOSED — WITH OBSERVATIONS AND ACCEPTED RESIDUAL RISKS** (owner's explicit closure approval, effective 14 December 2026). Overall residual risk Medium, limited assurance, not downgraded; **closure does not represent elimination of security exposure.** Basis: G-3.6 final; G-3.7 completed and owner-confirmed (14 December 2026); separate owner risk-acceptance records for R-G3-1 and R-G3-2.
> - **R-G3-1 (public-type keys): ACCEPTED, Low–Medium,** Development only; mandatory reassessment when the legacy `anon` key is retired (remaining exposure of the publishable `default` key). **R-G3-2 (secret and `service_role` keys): CONDITIONALLY ACCEPTED, TIME-LIMITED, provisional Medium (no downgrade),** Development only; mandatory reassessment at O-8 or O-9, whichever occurs first (and at the remaining event if renewed), before Development holds real or personal data, before the Production stages, and immediately on any additional credential copy, misuse or unexpected activity. **R-G3-3 (database password): accepted under S-2. F-G3-1: CLOSED – PASS WITH OBSERVATIONS, Low–Medium.**
> - **Retained:** OB-G3-1 and OB-G3-2; exclusions G-3.3 (laptop and employer backups), G-3.4 (phone), G-3.5 (personal email and cloud), work email and messaging, all unknown; all limitations, unknowns and reassessment triggers. Owner-reported evidence is not upgraded to independently verified evidence.
> - **S-1, S-2, G-2: CLOSED, PASS WITH OBSERVATIONS** (unchanged).
> - **Step 7.4 remains OPEN, IN PROGRESS:** G-3 closed; G-4 OPEN (optional, not started). No step 7.4 closure assessment has been made, and its closure criteria are unchanged. **O-7 remains OPEN. F-7.2-1: OPEN. U-2: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. O-8 not decided; O-9 not performed. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, shared-link deletion or revocation, remediation, configuration change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-14 (A4 readiness: S-2 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **S-2 (database password in plain text on an employer-managed laptop): CLOSED – PASS WITH OBSERVATIONS** (owner's closure confirmation dated 14 December 2026). Basis: the owner's Option A acceptance (13 December 2026, retained); five safeguards owner-reported, **not independently verified**; closure condition confirmed fulfilled by the owner. Observations OB-S2-1 to OB-S2-4, the residual risk, the review triggers (one added: discovery of any further copy of the Development database password) and the O-9 reassessment remain in force. Password not changed. *Previously:* OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING.
> - **S-1: CLOSED, PASS WITH OBSERVATIONS** (unchanged). **G-2: CLOSED, PASS WITH OBSERVATIONS** (unchanged).
> - **Step 7.4 remains PENDING:** G-3 (OPEN), G-4 (OPEN, optional, not started). **O-7 remains OPEN. F-7.2-1: OPEN. U-2: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.4, G-2 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **G-2 (Development API key metadata, look-only): CLOSED, PASS WITH OBSERVATIONS**, on the owner's acceptance. Owner-observed or owner-confirmed; not independently verified by Claude. Four keys listed; creation dates, last-used dates and usage not shown by dashboard evidence; enabled status not conclusively established; Supabase notice that legacy API keys will be retired in early 2027; no key-management action or setting change during G-2.
> - **Clarification:** the exact timing of the publishable-key paste into ChatGPT is not recalled or established and is not attributed to step 7.4-1. The legacy `anon` screenshot disclosure during step 7.4-1 remains recorded separately.
> - **S-1: CLOSED, PASS WITH OBSERVATIONS** (unchanged). **S-2: OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING** (unchanged).
> - **Step 7.4 remains PENDING:** G-3, G-4 (OPEN, not started). **O-7 remains OPEN. F-7.2-1: OPEN** (G-2 does not establish historical key usage or exposure). **U-2: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.4 in progress; S-1 closed; S-2 owner risk acceptance recorded, closure pending). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **Step 7.4-1 (Development API keys): PASS WITH OBSERVATIONS.** Four keys listed: new publishable `default`, new secret `default`, legacy `anon`, legacy `service_role`. Privileged values hidden; the legacy `anon` value was visible in one screenshot shared with ChatGPT.
> - **Owner's credential statement received (13 December 2026).**
> - **S-1 (publishable and `anon` keys disclosed to ChatGPT): CLOSED, PASS WITH OBSERVATIONS**, on the owner's formal risk acceptance dated 13 December 2026. Public-type credentials; potential, unverified pre-D2 exposure; O-9 is a planned future control and the O-5 review does not establish that no earlier activity occurred.
> - **S-2 (database password in plain text on an employer-managed laptop): OWNER RISK ACCEPTANCE RECORDED – CLOSURE PENDING.** The owner's Option A residual-risk acceptance was provided on 13 December 2026 (Claude recommended Option B); the consolidated documentation update and evidence-review condition remains pending; closure as PASS WITH OBSERVATIONS will be confirmed only after that condition is fulfilled and the owner separately confirms it. Safeguards completed (owner-reported; **not independently verified**); password retained; **historical copies may exist in employer-managed systems**; safeguard date/time and transfer method not stated. Review triggers apply; scheduled reassessment at O-9.
> - **Step 7.4 remains PENDING:** G-2, G-3, G-4. **O-7 remains OPEN. F-7.2-1: OPEN. U-2: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, regeneration, disabling or deletion, password change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.3 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **O-7 step 7.3: CLOSED, PASS WITH OBSERVATIONS.**
>   - 7.3-A Development MFA settings (13 December 2026, 17:37 IST; date and time zone owner-confirmed): TOTP Enabled, Phone Disabled, maximum 10 factors, AAL1 session limit ON. **Administrator MFA not enforced**, accepted by design (D-13).
>   - 7.3-B owner's Supabase account: two authenticator entries added by the owner on 13 December 2026 (18:13:37 and 18:17:35 +0530, as displayed); **account MFA was not enabled before 13 December 2026** (historical observation, retained); **both entries are on the same phone, not an independently available device-level backup**; password configured; GitHub sign-in connected (pre-existing); ChatGPT sign-in currently not connected, as evidenced on 13 December 2026 (this does not establish the absence of historical ChatGPT authorisation).
>   - **Factor registration is evidenced; MFA enforcement across all authentication routes is not.** GitHub OAuth MFA verification is unconfirmed and remains OPEN (U-2).
> - Unverified: U-1 to U-5; **U-2 (GitHub OAuth MFA verification) remains OPEN**.
> - **Commit `67fbf8a` (`IMPLEMENTATION_STATUS.md` wording correction):** accepted by the owner as PASS WITH DOCUMENTED EVIDENCE LIMITATION. The complete diff attachment could not be independently inspected in ChatGPT.
> - **O-7 remains OPEN:** step 7.4 (key usage and access holders, including ChatGPT) not started. **F-7.2-1: OPEN.**
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9.
> - **Retained:** B3 FAIL and the `implicit` observation; the D1a screenshot limitation; the Stage C G1–G3 limitations; the O-5 observations; the O-6 commitment; F-7.2-1; the step 7.2 observations.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, password change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.2 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **O-7 step 7.2: CLOSED, PASS WITH OBSERVATIONS.**
>   - 7.2a organisation Integrations: PASS (GitHub not connected; Vercel not installed; visible inventory only).
>   - 7.2b OAuth Apps, current state: PASS.
>   - Evidence: owner-provided screenshots dated 13 December 2026. The owner reports that ChatGPT visually reviewed them. Claude's 7.2a assessment is based on the owner's description: Claude did not receive the Integrations screenshot.
> - **F-7.2-1: OPEN security finding, not closed.** Organisation-wide ChatGPT OAuth permissions identified; revocation confirmed on 13 December 2026; original date unknown; historical usage unverified; potential historical activity unresolved.
> - **Observations:** OB-1 "Log Query 162.9 / 100 GB, displayed in orange"; OB-2 MAU 3 / 50,000, organisation-wide; OB-3 maintenance on 15 Dec, 19:45 to 20:45, as displayed; OB-4 Assistant opt-in Disabled. Any Usage investigation needs separate approval.
> - **O-7 remains OPEN:** 7.3 (MFA) and 7.4 (key usage, including ChatGPT) not started.
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9.
> - **Retained:** B3 FAIL and the `implicit` observation; the D1a screenshot limitation; the Stage C G1–G3 limitations; the O-5 observations; the O-6 commitment; F-7.2-1.
> - **A4/D2: NOT AUTHORISED.** No SQL, key rotation, password change, Production activity or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.2 security finding F-7.2-1). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **F-7.2-1, confirmed:** a ChatGPT OAuth authorisation on the Supabase organisation `jaykaransingh` had organisation-wide access (all current and future projects): Read and Write on Projects, Database Management, Edge Functions and Environment; Read on Organizations, Analytics, Secrets and Storage; SQL execution as `postgres`; database password reset.
> - **Confirmed:** revoked by the owner on 2026-12-13; independently verified through a Supabase Authorized Apps screenshot (owner's independent review; not seen by Claude).
> - **Unknown:** the original authorisation date. **Unverified:** any historical use or activity.
> - No application dependency found (Claude, read-only repository review); website, sign-in, Netlify and Development operation unaffected.
> - **O-7 remains OPEN:** step 7.1 CLOSED PASS; step 7.2 OPEN (7.2a organisation Integrations still to be assessed); 7.3 not started; 7.4 not started, now also covering whether ChatGPT was ever given credentials or used for Supabase operations.
> - **O-9:** connected-application review added as a pre-D2 requirement. **N-6:** membership-check limitation recorded; N-6 not reopened.
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9. All earlier observations and limitations retained.
> - **A4/D2: NOT AUTHORISED.** No key rotation, password change, SQL or hosted change is authorised.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-7 step 7.1 closed). This supersedes the notes below for current status; those notes are kept as history. Only this topmost note is current.**
> - **O-7 step 7.1 (personal access tokens): CLOSED, PASS**, on the owner's direct inspection and confirmation (not independently verified by Claude): no personal access tokens found (2026-12-13, about 16:00 IST); nothing generated, revoked, deleted or modified.
> - **O-7 remains OPEN:** step 7.2 (connected applications, integrations, OAuth apps) issued; steps 7.3 (MFA) and 7.4 (key-usage statement) to follow.
> - **CLOSED:** O-1 to O-6. **OPEN:** O-7, O-8, O-9.
> - **Retained:** B3 FAIL and the `implicit` observation; the D1a screenshot limitation; the O-5 observations; the O-6 commitment; the Stage C G1–G3 limitations (for the A4 report).
> - **A4/D2: NOT AUTHORISED.** No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: documentation reconciled after O-6). This supersedes the notes below for current status; those notes are kept as history.**
> - **Only this topmost note is current.** Each older note below was the current status on its date and keeps its original heading; read them as history.
> - **CLOSED:** O-1, O-2, O-3 (PASS), O-4 (PASS), O-5 (PASS WITH OBSERVATIONS), O-6 (PASS, Option C commitment).
> - **OPEN:** O-7 (in progress: step 7.1, access tokens, look-only), O-8 (owner's decision), O-9 (immediately before a proposed D2 session).
> - **Retained:** B3 FAIL and the `implicit` observation; the D1a screenshot limitation; the O-5 observations; the Stage C G1–G3 evidence limitations, to be carried explicitly into the A4 readiness report (plan Step 5). G1–G3 are not recreated and no C3 query is rerun.
> - **A4/D2: NOT AUTHORISED.** No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-6 closed). This supersedes the notes below for current status; those notes are kept as history.**
> - **O-6 (N-5): CLOSED, PASS**, on the owner's explicit acceptance of Option C (an owner commitment, not a verification): "I confirm that I will not run `npm run dev` or start any local copy of the Claude Learning Hub application from the commencement of D2 until D4 has been completed and reviewed. If anyone assists me with this project, I will ensure that the same restriction is followed." Re-confirmed at the O-9 pre-D2 checks.
> - **Closed:** O-1 to O-6. **Open:** O-7, O-8, O-9.
> - **Retained:** B3 FAIL and the `implicit` observation; the D1a screenshot limitation; the O-5 observations; the Stage C G1–G3 evidence limitations (to be carried into the A4 readiness report).
> - **A4/D2: NOT AUTHORISED.** No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-5 closed). This supersedes the notes below for current status; those notes are kept as history.**
> - **O-5 (N-4d): CLOSED, PASS WITH OBSERVATIONS**, on the owner's explicit acceptance (not independently verified by Claude):
>   - step 5.3: pathname `rest/v1`, `auth/v1/recover` and `auth/v1/user`: no results;
>   - earlier the same day: Status not equal to 200, `auth/v1/signup` and `auth/v1/token`: no results; `auth/v1/health`: 200 responses (filter proven).
>
>   Accepted observations: caller not shown, time zone not reported, incomplete historical review, Auth log coverage, point-in-time check. O-9 repeats N-4d before D2.
> - **Closed:** O-1, O-2, O-3, O-4, O-5. **Open:** O-6, O-7, O-8, O-9.
> - **Retained:** B3 FAIL and the D1a screenshot limitation.
> - **A4/D2: NOT AUTHORISED.** The owner's acceptance does not authorise D2, SQL execution, Supabase configuration changes, Production activity, deployment or rollback.
>
> **CURRENT STATUS, 2026-12-13 (A4 readiness: O-5 evidence updated). This supersedes the notes below for current status; those notes are kept as history.**
> - **O-5 (N-4d): still OPEN.** The owner reported these observations, which Claude has not verified independently:
>   - Auth log: 11 entries, all HTTP 200 `GET /admin/custom-providers`;
>   - API Gateway, Status not equal to 200: no results;
>   - pathname `auth/v1/health`: 16 entries, all 200, which proves the pathname filter works;
>   - pathname `auth/v1/signup` and pathname `auth/v1/token`: no results.
>
>   No FAIL condition has been seen. **Outstanding:**
>   - step 5.3: pathname `rest/v1` must return no results;
>   - the owner's explicit acceptance of the limitations.
>
>   Expected outcome: PASS WITH OBSERVATIONS. The 2026-12-12 log review remains a historical observation, not a validation.
> - **Unchanged:**
>   - A3 CLOSED;
>   - O-3 and O-4 CLOSED, PASS;
>   - O-6, O-7, O-8 and O-9 open;
>   - B3 FAIL and the D1a screenshot limitation retained.
> - **A4/D2: NOT AUTHORISED.** No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-12 (A4 readiness: O-3 and O-4 closed). This supersedes the notes below for current status; those notes are kept as history.**
> - **A3: CLOSED** (PASS WITH DOCUMENTED OBSERVATION; results report revision 2.6). B3 FAIL and the D1a screenshot limitation are retained.
> - **O-3 (N-4a): CLOSED, PASS**, on the owner's confirmation and acceptance (not independently verified by Claude):
>   - no user rows on the Users page or in Table Editor `auth.users` (0 records);
>   - "Total: 10 users (estimated)" accepted as an estimate.
>
>   The D2 P9 fail-closed safeguard is retained.
> - **O-4 (N-4b): CLOSED, PASS**, on the owner's decision, Option A: sign-up ON, Confirm email ON, manual linking OFF, anonymous sign-ins OFF, relying on the fail-closed safeguards. **No setting changed.**
> - **Open:** O-5 (logs, in progress), O-6, O-7, O-8 and O-9 (`STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`).
> - **A4/D2: NOT AUTHORISED.** No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-12 (A3 formally accepted; results report revision 2.6). This supersedes the notes below for current status; those notes are kept as history.**
> - **A3: CLOSED.** Executed on 12 December 2026, and **formally accepted by the owner as PASS WITH DOCUMENTED OBSERVATION** on Revision 2.5. The owner's statement is recorded verbatim in the results report §9. O-2 is closed.
> - **Retained:**
>   - checker v2: B1, B2, B4, B5 and B6 PASS; **B3 FAIL**, with the `implicit` observation;
>   - the O-1 resolution (the screenshot showed Development, not Production);
>   - the **disclosed limitation**: the original D1a execution screenshot is unavailable, and D1a's execution location and result rely on the owner's confirmation.
> - **A4/D2: NOT AUTHORISED.** The acceptance is limited strictly to A3. Prerequisites O-3 to O-9 are open (`STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`):
>   - N-4a, N-4b and N-4d;
>   - N-5 (computer scope);
>   - N-6;
>   - the `service_role` decision;
>   - the pre-D2 repeats.
>
>   A4 then needs its own separate explicit approval.
> - No SQL run, no hosted change.
>
> **CURRENT STATUS, 2026-12-12 (A3 results report, revision 2.5). This supersedes the notes below for current status; those notes are kept as history.**
> - **A3 execution completed on 12 December 2026:** D1a, then D1b, on Development `efvgqmkjscwwmosathan`, run by the owner.
> - **A3 result:** PASS WITH DOCUMENTED OBSERVATION, **pending the owner's explicit acceptance** (O-2).
>   - Checker v2: B1, B2, B4, B5 and B6 PASS; **B3 FAIL retained**, with its documented observation (the `implicit` note).
>   - Local SHA-256 outputs: verified.
>   - D1b CSV `cd4634df…ea14`: 486 rows; independently checked; `clh_env` rows present.
> - **The original D1a execution screenshot is unavailable** (a disclosed limitation). D1a's location and result rest on the owner's statement.
> - **O-1 (the screenshot identity clarification): RESOLVED** on the owner's clarification. It showed the Development project `Claude-learning-hub-dev` with the default-branch "PRODUCTION" badge, not the Production project. It is **not** D1a execution evidence.
> - **A4/D2: NOT AUTHORISED.** Prerequisites O-3 to O-9: `STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`.
> - No SQL run, no hosted change.
>
> **Status note, 2026-12-12 (A3 results report, revision 2.4).**
> - **Offline `clh_env` check completed:** the existing D1b CSV (`cd4634df…ea14`) contains `schema,clh_env,postgres,CREATE` and `schema,clh_env,postgres,USAGE`. This **supports D1b having run against the marked Development project**. It does **not** independently establish where D1a was executed.
> - **The original D1a Development screenshot remains unavailable** (an evidence limitation).
> - **Still open (report §2a):** what the excluded "Production environment" screenshot shows.
> - No SQL re-run; no replacement evidence. The B3 FAIL and its observation are unchanged. Checker v2, the reference TSV and the SQL are unchanged.
> - **A3: PENDING your explicit acceptance. A4/D2: not authorised.**
>
> **Status note, 2026-12-12 (A3 results report, revision 2.3).**
> - **Local SHA-256 outputs** for D1a and D1b: **verified**. They match `c5094d72…4852` and `943d36cb…f800`.
> - **D1a original Development execution screenshot: unavailable.** A screenshot showing a Production environment is **excluded** and not treated as Development evidence. D1a's pass and D1b's Development identity rest on your statement; this is recorded as an evidence limitation (report §2a).
> - **Open points (report §2a):**
>   1. What the excluded screenshot shows: the `Claude-learning-hub-dev` default-branch "PRODUCTION" badge, or the Production project `mxnwudtbfzytphxkcsvv`. The second would be reported and reviewed separately before A3 acceptance.
>   2. An offline check of the existing CSV for `clh_env` rows (the Development marker schema), with no SQL.
> - **No SQL re-run; no replacement evidence generated.** The B3 FAIL and the documented observation are retained. Checker v2, the reference TSV and the SQL are unchanged.
> - **A3: PENDING your explicit acceptance. A4/D2: not authorised.**
>
> **Status note, 2026-12-12 (A3 results report, revision 2.2).**
> - **Evidence attribution corrected (report §2 to §4):**
>   - the owner supplied the D1b CSV (`cd4634df…ea14`, 486 data rows) and verified it;
>   - the independent reviewer inspected the CSV directly, ran checker v2 offline against the reference TSV, and checked P-1 to P-4;
>   - the report author (Claude) did not handle the CSV.
> - **Result unchanged:** B1, B2, B4, B5 and B6 PASS; **B3 FAIL retained**.
> - **Still pending:**
>   1. the D1a screenshot (project address and execution time);
>   2. the local SHA-256 outputs for D1a and D1b.
> - **A3 acceptance and A4 approval remain separate decisions.** Nothing executed or changed.
>
> **Status note, 2026-12-12 (A3 results report, revision 2 corrections).**
> - Report §5: `service_role` access is equivalent **before D2 only** (explicit locally, through PUBLIC on Development). After D2: 0 of 22 functions on Development, against 20 of 22 locally. The §6 finding stands.
> - Report §6a trigger count reconciled:
>   - 9 unique trigger functions: 2 first created by the initial migration, 7 first created by D2;
>   - 14 trigger definitions after D2: 4 from the initial migration, 10 from D2.
> - **Still pending:** the D1a screenshot and the local hash outputs.
> - **B3 FAIL is retained.** Checker v2, the reference TSV and the SQL are unchanged.
> - Nothing executed or changed. **A4 not approved.**
>
> **Status note, 2026-12-12 (A3 results report, revision 2).**
> - **D1b evidence independently verified:** CSV SHA-256 `cd4634df57716eb88d1f8fce869b61cf6465fc77f6e1380cf317120ea6dfea14`, 486 data rows. The checker v2 result was independently reviewed; P-1 to P-4 were independently confirmed.
> - **Still pending:** the D1a screenshot and the local hash outputs.
> - **Checker v2: B3 FAIL is retained.** Checker v2 and the reference TSV are unchanged.
> - **Outcome:** PASS WITH DOCUMENTED OBSERVATION. SUBJECT TO USER ACCEPTANCE.
> - **`service_role` gap documented** (report §6 and §6a):
>   - Q5 and P5 cover PUBLIC, anon and authenticated only, and Q11 covers only the admin objects;
>   - after D2, `service_role` would hold EXECUTE on 0 of 22 functions on Development, versus 20 of 22 locally;
>   - trigger firing is unaffected; direct RPC as `service_role` is affected.
>
>   This is a **separate A4 design decision**. No grant and no D2 change without a separately reviewed proposal and explicit approval.
> - **A3 acceptance is not A4 readiness** (report §7a). A4 also needs N-4, N-5 and N-6 closed, the `service_role` decision made, N-1 to N-4 repeated before D2, and a separate explicit approval.
> - Nothing executed or changed.
>
> **Status note, 2026-12-12 (A3 results report).**
> - The owner reports that D1a and D1b were executed on Development. `STAGE_D_A3_RESULTS_REPORT.md` records the outcome as **PASS WITH DOCUMENTED OBSERVATION: SUBJECT TO USER ACCEPTANCE**:
>   - checker v2: B1, B2, B4, B5 and B6 PASS; **B3 FAIL (preserved)**;
>   - cause: the checker compares the whole note, and two PUBLIC EXECUTE rows (`handle_new_user()`, `set_updated_at()`) carry D1b's `implicit` label (their privilege list is NULL on Development);
>   - the effective PUBLIC EXECUTE is equivalent, and predictions P-1 to P-4 were verified by the owner.
> - **Provisional** until the reviewer receives: the CSV and its hash, the verbatim checker output, the D1a evidence, the hash outputs and the row-count reconciliation.
> - **A4 review point:** after D2, `service_role` would hold no EXECUTE on the Phase 2 functions on Development, unlike the local rehearsal (report §6).
> - No SQL re-run; no permission or hosted setting changed. **A4 not approved.**
>
> **Status note, 2026-12-12 (A3 approved by the owner; A3 only).**
> - The owner approved **A3 only**: D1a, then D1b, on Development `efvgqmkjscwwmosathan`, strictly per the A3 execution package (revision 2) and `STAGE_D_A3_READINESS_REPORT.md`.
> - **Who executes:** the owner, in the Supabase SQL Editor (package §5). The reviewer has no Supabase access and holds no credentials.
> - **Pre-execution hash check (reviewer):** the commit-pinned download links were fetched and hashed. D1a: `c5094d728d1ed4ea44094f7702c1049ae5f9637444f5718c4f166dcf4dd34852`. D1b: `943d36cb2b75c88d48dad33e0af2819f886890977ef96e9bd025528ae491f800`. Both match. The first and last lines are as in package §5. The owner still checks the hashes of the copies on their own computer (package §4.3).
> - **Not authorised:** A4 (D2), any other SQL, and any change to Production, Netlify, GitHub, deployment or configuration.
> - Next: the owner's A3 evidence, then the offline checker v2 review, then the A3 results report, for the owner's review before any further action.
>
> **Status note, 2026-12-12 (N-1 to N-6 consolidated; A3 readiness prepared).**
> - **Pass:** N-1, N-2, N-3 and N-4c.
> - **Pending:**
>   - N-4a: "No users in your project" conflicts with "Total: 10 users (estimated)". The stop-before-A4 condition "count cannot be confirmed" is in effect;
>   - N-4b: sign-up on, a review point;
>   - N-4d: about 97 API Gateway and 2 Auth entries not seen; caller not shown (limitation);
>   - N-6: membership evidenced (only you); the Development key holders are not evidenced.
> - **N-5:** provisional pass, repository scope only (only `.env.example` has ever been tracked; no keys in the history). Your own computer is still pending.
> - **Fail: none.** Evidence register E-1 to E-27, and the full assessment: `STAGE_D_A3_ISOLATION_CHECKS_RECORD.md`.
> - **A3 readiness:** `STAGE_D_A3_READINESS_REPORT.md`. Hashes re-verified. A3 is **ready to be presented for your approval**; the open N items block A4, not A3 (package §4a).
> - **Not authorised:** D1a, D1b, D2 and any change to Supabase, Netlify, GitHub settings or Production. A3 and A4 each need your separate explicit approval.
>
> **Status note, 2026-12-12 (isolation checks in progress).**
> - **N-2 passed:** one Production deployment from `main`, Live; no Deploy Preview or Branch deploys. Recorded in `STAGE_D_A3_ISOLATION_CHECKS_RECORD.md`.
> - **N-3 passed:** the live bundle `/assets/index-DWfdnVOf.js` contains `mxnwudtbfzytphxkcsvv.supabase.co` (Production); the Development host was not found.
> - **N-1 passed:** all four Netlify contexts (Production, Deploy Previews, Branch deploys, Local development) set `VITE_SUPABASE_URL` to the Production host; no Development address.
> - **Netlify is not a route to Development** (N-1 to N-3 agree).
> - **N-4 started, not passed:** four separate sub-checks: N-4a user count, N-4b sign-up setting, N-4c Site URL, N-4d API Gateway and Auth logs (24 h). Results are recorded only from your evidence. Initial impression: the Users table appears empty; the exact zero is not yet confirmed.
>   - N-4c observed: Site URL `http://localhost:3000`, no Redirect URLs (the default; no review point). This is an observation, not a final pass.
>   - N-4d: one API Gateway screenshot assessed. Range "Last hour": 9 results, 8 visible, all dashboard admin/health calls with status 200; no app, sign-up or sign-in request. Auth logs ("Last hour"): 4 INFO "request completed" entries, matching the dashboard calls; no sign-up or sign-in event. This supports isolation for that hour but is **incomplete**: the 24-hour range for both collections and the 9th API Gateway result are still needed. Pending independent review.
>   - Still open: N-4a (exact user count), N-4b (sign-up setting).
>   - **Correction (owner's request):** the "dashboard" label on the administrative and health log entries is an inference. The evidence shows only path, method, status and time, not the caller. These entries are now recorded as **unattributed: a review point, not a stop**, until the entry details or the owner's confirmation attribute them. Stop conditions unchanged.
>   - Remaining gaps GN-1 to GN-8: exact user count; sign-up and Confirm email values; time of the N-4c observation; 24-hour range for both logs; full pagination; searches `rest/v1`, `signup`, `token`; callers of the administrative entries; display time zone.
>   - **N-4 overall: not passed; pending independent review.** No stop condition seen so far.
>   - The correction was accepted by you and the independent reviewer. Six controls are now in force:
>     - no attribution to your dashboard without evidence;
>     - unknown callers stay "caller not shown";
>     - HTTP 200 is not proof that a request was expected or authorised;
>     - each sub-check is assessed independently;
>     - unavailable evidence is recorded as a limitation;
>     - stop conditions are not weakened.
>   - GN-7 can close as a recorded limitation if Supabase does not show the caller.
>   - You are collecting the evidence for GN-1 to GN-8. A consolidated assessment (evidence, findings, gaps, stop conditions, and Pass, Fail or Pending) follows once it is received. Review of the controls accepted; no new issues. The assessment will include an **Evidence Register** (E-1 onwards; draft E-1 to E-4 started), and statements will be labelled Observed, Interpretation or Recommendation.
> - **N-5 and N-6:** pending.
> - A3 execution still needs your separate approval after these are reviewed. Nothing executed or changed.
>
> **Status note, 2026-12-12 (A3 package accepted; gate order).**
> - A3 package revision 2, checker v2 and its self-test have been independently reviewed and accepted. Both clarifications are resolved.
> - **Current activity:** you carry out the read-only isolation checks N-1 to N-6 (package §4a) and record them in `STAGE_D_A3_ISOLATION_CHECKS_RECORD.md`; then they are reviewed.
> - **Then, each with its own separate explicit approval:**
>   1. A3 execution (D1a, then D1b; read-only);
>   2. an independent review of the A3 results;
>   3. A4 (D2).
> - **Not authorised now:** D1a, D1b and D2; any change to Supabase, Netlify, application configuration or deployment.
> - **Frozen:** D1a/D1b SQL and their hashes (`c5094d72…4852`, `943d36cb…f800`), the A2 evidence, the Stage C records (G1–G3 disclosed limitation) and the Run 1–4 evidence.
>
> **Status note, 2026-12-12 (A3 package revision 2).**
> - The A3 package was approved in principle subject to two clarifications, and both are resolved in revision 2:
>   - the B1 export-format exception is explicit and narrowed (checker v2, new self-test);
>   - Development isolation checks N-1 to N-6 (read-only) were added. They are required before A4.
> - Nothing executed. A4 needs its own explicit approval.
>
> **Status note, 2026-12-12 (A2 closed; A3 package prepared).**
> - A2 approved by you after independent review and closed; its evidence is unchanged.
> - A3 (D1a guard-only check, D1b read-only ACL inventory) is prepared for review in `STAGE_D_A3_EXECUTION_PACKAGE.md`. Nothing has been run; A3 runs only after your separate go-ahead. A4 (D2) needs its own explicit approval.
>
> **Status note, 2026-12-12 (A2 local build verification done).**
> - A1 approved by you. A2 ran offline: all six files (D1a, D2, D3a, D3b, D4a, rollback) and the checker matched their expected hashes; the transaction checks passed; D2 and rollback end in COMMIT; reference `efvgqmkjscwwmosathan`. See `STAGE_D_A2_BUILD_VERIFICATION_REPORT.md`.
> - Awaiting your review. A3 not started; A4 (D2) needs its own explicit approval.
>
> **Status note, 2026-12-12 (A1 evidence point resolved).**
> - Line 4 row updated: G1–G3 are an accepted, disclosed evidence limitation (§9.11b); G4 recorded (§9.11a). The earlier notes below that call line 4 "open" are kept unchanged as history.
> - `check-txn-structure.py` is in commit `b779d50`, not in the code commit `a93a5403d404`: see `STAGE_D_T1_A1_RESOLUTION.md`.
> - No SQL, generated file, hash or Run 1–4 evidence changed. Nothing hosted is authorised.
>
> **Status note, 2026-12-12 (T-1 prepared).**
> - A0 decided: DEC-1, DEC-2, DEC-3 and D4 = YES; D2 and rollback hashes confirmed by you against the v4.4 register.
> - T-1 implemented offline (code commit `a93a5403d404`): `stage-d-tests` and `stage-d-verify`. It awaits **A1** review: `STAGE_D_T1_CHANGELOG.md`.
> - The v4.4 SQL, generated files, hashes and Run 1–4 evidence are unchanged. Nothing hosted is authorised; A4 (D2) needs its own approval.
>
> **Status note, 2026-12-12 (hosted proposal prepared).**
> - Line 4: G4 is recorded (9.11a); G1–G3 are an accepted, disclosed evidence limitation (9.11b).
> - Lines 7–12 are now detailed, with gates A0–A7, in `STAGE_D_HOSTED_DEV_PROPOSAL.md`, which awaits your review (A0).
> - Nothing hosted is authorised.
>
> **Status note, 2026-12-12 (Run 4 reviewed).** Lines 1, 5a and 6a are done:
> - v4.4 is accepted as **PASSED — Local Rehearsal**, subject to final evidence reconciliation (`STAGE_D_REHEARSAL_RUN4_REPORT.md`, commit `bbada8d`);
> - **next priority: line 4 (Stage C G1–G4)**, which waits for your C3 files;
> - after G1–G4 are reconciled, a separate proposal for hosted Development execution (lines 7–12) will be prepared;
> - no execution of any kind is authorised now.
>
> **Status note, 2026-12-12 (v4.4 prepared).**
> - **Decided:** D-OPT-1 = YES and D-OPT-2 = YES (lines 2 and 3); P-1, P-2b and D-T3t approved.
> - **Prepared:** the v4.4 package (`STAGE_D_V4_4_CHANGELOG.md`, `STAGE_D_HASH_REGISTER_V4_4.md`).
> - **Waiting:** your review (line 1), then a separate approval for local run 4 (line 5a).
> - **Still open:** G1–G4 (line 4), which must be reconciled before line 9.
> - Run 3 covers v4.3 only.
>
> **Status note, 2026-12-12 (v4.3).** Lines 5 and 6 are done:
> - run 3 is recorded as **PASS — Local Rehearsal** (`STAGE_D_REHEARSAL_RUN3_REPORT.md`, commit `f6d9ee0`);
> - the open points before any hosted step are in `STAGE_D_CLOSURE_PACKAGE.md`: lines 2, 3 and 4, and proposals P-1, P-2b and D-T3t.
>
> - Each line is a separate approval, given in order.
> - Nothing in Stage D runs on the development project before line 9.
> - Production is never in scope.

| # | What you approve | Kind | Changes anything? | Prerequisite |
|---|---|---|---|---|
| 1 | **Independent review of the v4.4 package** (`STAGE_D_V4_4_CHANGELOG.md`; before: v4.2, reviewed): the parts in `supabase/stage-d/`; the builder; the 8 generated files; File and Parse test logs; hash register `STAGE_D_HASH_REGISTER_V4_4.md`; documents | Review | No | — |
| 2 | **Decision D-OPT-1:** role-wide, no PUBLIC EXECUTE on future functions of `postgres` (recommended). Answer *yes* or *no*; it selects `--opt1=yes|no`. **Decided 2026-12-12: YES** (`--opt1=yes`) | Decision | No | 1 |
| 3 | **Decision D-OPT-2:** pin `set_updated_at()` search_path (recommended, low value). Answer *yes* or *no*; it selects `--opt2=yes|no`. **Decided 2026-12-12: YES** (`--opt2=yes`) | Decision | No | 1 |
| 4 | **Stage C closure evidence:** archive the C3 snapshot export, the full C3 checker output and the C1 → C3 comparison output **you already have**, plus one line recording the C3 approval (`STAGE_C_FINAL_AUDIT.md` §8, G1–G4). **No query is re-run** <br>**Status, 2026-12-12: closed with a disclosed evidence limitation.** G4 is recorded verbatim (`BACKUP_RESTORE_EVIDENCE.md` §9.11a). G1 (C3 snapshot export), G2 (C3 checker full output) and G3 (C1 → C3 comparison) are not available: by your decision they are retained as outstanding gaps, accepted as an evidence limitation that is formally disclosed (§9.11b, hosted proposal §0), not recreated, and no C3 query is re-run. Stage C stays PASS WITH OBSERVATIONS. Line 4 no longer blocks line 9; any Stage D closure report must repeat this disclosure | Evidence | No | — (can be done any time before 9) |
| 4a | **Decision ACL-1 to ACL-3** (`STAGE_D_ACL_COVERAGE.md` §5). **Decided: YES.** Implemented in v3 (P1b, Q1b, Q11, notices) and extended in v4 (Q11c, Q11d, grant options); the v4 package is reviewed under line 1 before line 5 | Decision | No | 1 |
| 5 | Local rehearsal L1–L4, exactly as in `STAGE_D_LOCAL_REHEARSAL.md`: both images, all 4 builds, both default configurations, rollback and re-application. **Needs its own approval** | Local execution | No hosted change | 1, 4a |
| 6 | Independent review of the local results | Review | No | 5 |
| 5a | **Local run 4 of the v4.4 package** (all images, stacks and combinations, as line 5; `../clh-stage-d-rehearsal/run4`). **Needs its own approval** after line 1 | Local execution | No hosted change | 1 (v4.4) |
| 6a | Independent review of run 4 | Review | No | 5a |
| 7 | D0/D0r (after 6a): you build **only** the selected pair (with the decisions above: `--opt1=yes --opt2=yes`), `stage-d` and `stage-d-rollback` with the same `--opt1/--opt2`, from the approved commit. Check both hashes against the hash register, then check line 1 (commit and options) and the reference | Local build | No | 2, 3, 6a |
| 8 | D1 (optional): read-only snapshot on development. The Stage D pre-flight re-checks the exact C3 state anyway | Hosted, read-only | No | 7 |
| 9 | **D2: run the selected Stage D file on development** (one transaction: guard; exact Stage C check; Phase 2; future-object defaults; chosen options; exact Stage D check) | **Hosted write** | **Yes** | 4, 7 (8) |
| 10 | D3: hosted tests: `phase2_security_tests.sql` and the Stage D test file (each ends in ROLLBACK) | Hosted, no lasting change | No (rolled back) | 9 |
| 11 | D4: read-only post-check: snapshot, schema report and checker | Hosted, read-only | No | 10 |
| 12 | Stage D closure report | Evidence | No | 11 |
| — | Rollback, only if needed and only while the database is empty: the matching `stage-d-rollback` file, built with the **same** options. Never the old `rollback` action or the source file (F5) | Hosted write | Yes | Its own approval |

**Out of scope for Stage D** (each needs its own later stage and approval):
- creating or bootstrapping the administrator (Stage E);
- the frontend changes (none is needed for the current site; design §8);
- merging or deploying;
- Netlify;
- Production.
