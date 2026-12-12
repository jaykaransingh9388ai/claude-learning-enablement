# Stage D: outstanding-items register (A3 acceptance and A4 prerequisites)

> **2026-12-12. Documentation only.**
> - **A3: CLOSED.** Executed on 2026-12-12 and **formally accepted by the owner as PASS WITH DOCUMENTED OBSERVATION** (`STAGE_D_A3_RESULTS_REPORT.md`, revision 2.6, §9). O-1 and O-2 are closed. The D1a screenshot limitation and the B3 FAIL remain disclosed.
> - **A4/D2:** **NOT AUTHORISED.** Every A4 item below must be closed, and A4 then needs its own separate explicit approval.
> - Closing an item records evidence or a decision. It changes nothing in Supabase, Netlify, GitHub or Production. Any item whose closure would need a change or an SQL run needs its own separately reviewed proposal and approval.

## Items

| # | Item | Current state | Evidence or decision required to close | Blocks |
|---|---|---|---|---|
| O-1 | **A3: the excluded screenshot** | **RESOLVED (2026-12-12) on the owner's clarification:** it showed the Development project `Claude-learning-hub-dev` (`efvgqmkjscwwmosathan`), with the orange PRODUCTION badge beside the branch `main`. It was not the Production project `mxnwudtbfzytphxkcsvv` | Closed. The screenshot is **not** D1a execution evidence; the original D1a execution screenshot remains unavailable | — |
| O-2 | **A3: acceptance** | **CLOSED (2026-12-12).** The owner formally accepted A3 as PASS WITH DOCUMENTED OBSERVATION, on Revision 2.5. The statement is recorded verbatim in the results report §9 (revision 2.6). It acknowledges that the original D1a execution screenshot is unavailable, so D1a's location and result rely on the owner's confirmation. It is limited strictly to A3 | Closed. B3 FAIL, the O-1 resolution and the D1a limitation are retained | — (A3 closed). **Does not authorise A4/D2** |
| O-3 | **N-4a: user count** | "No users in your project" conflicts with "Total: 10 users (estimated)" (E-5). The stop-before-A4 condition "count cannot be confirmed" is in effect | One of:<br>(a) a separately approved read-only exact count;<br>(b) the owner accepts the empty-state message, relying on D2 part 10 (P9 refuses if any account exists) as the fail-closed backstop;<br>(c) the owner explains the estimate (for example, test users created and later deleted).<br>Repeat immediately before D2 | A4 |
| O-4 | **N-4b: sign-up setting** | "Allow new users to sign up": On; Confirm email: On (E-7). The Development project ID is public (E-27) | The owner's decision:<br>• accept as is (a sign-up before D2 makes D2 refuse; one during D2–D4 makes the rollback refuse); or<br>• a separately approved change turning sign-ups off for D2–D4 | A4 |
| O-5 | **N-4d: logs, last 24 hours** | API Gateway: about 24 of 121 entries seen, and "Load older" was still offered. Auth: 5 of 7 seen. Searches `rest/v1`, `signup` and `token`: no results, but the search is not confirmed to match request paths. Caller not shown. Display time zone not shown | View the remaining entries: the log download button, or the Status filter for anything other than 200. Search `health` to confirm that the search matches paths. The owner accepts or rejects the caller and time-zone limitations. Repeat immediately before D2 | A4 |
| O-6 | **N-5: environment files (the owner's computer)** | Repository scope: provisional pass (E-18 to E-22). Computer scope: not evidenced | The owner states one of:<br>• there is no local clone;<br>• `grep -l efvgqmkjscwwmosathan .env*` printed nothing;<br>• no `npm run dev` will be run from D2 until D4 is reviewed (the package's alternative pass) | A4 |
| O-7 | **N-6: access and key holders** | Membership: only the owner (E-23, E-24). GitHub 2FA and secret scanning reported on (E-25, E-26). Development project ID public (E-27). Key holders: not evidenced | Look-only checks:<br>• Supabase Account → Access Tokens (list only);<br>• Organization → Integrations or OAuth apps;<br>• Supabase account MFA status.<br>Then the owner's statement on where the Development keys have been used or pasted | A4 |
| O-8 | **`service_role` function permissions** | After D2, Development: EXECUTE on 0 of 22 functions; local rehearsal: 20 of 22. Untested by D2's checks (P5, Q5 cover PUBLIC, anon and authenticated; Q11 covers admin objects only). Trigger firing is unaffected; direct RPC as `service_role` is affected (results report §6, §6a) | The owner's design decision:<br>(a) accept that `service_role` cannot call Phase 2 functions directly, after confirming that no Stage E step needs it; or<br>(b) a separately reviewed proposal for explicit grants on named functions.<br>No grant or D2 change without approval | A4 |
| O-9 | **Pre-D2 repeats** | N-1 to N-4 evidence dated 2026-12-12 | Repeat N-1 to N-4, at least N-4a and N-4d, immediately before D2 | D2 execution |

## Unchanged

- The B3 FAIL and its documented observation.
- Checker v2, the reference TSV, and the D1a, D1b and D2 SQL.
- The D1b CSV `cd4634df…ea14`.
- The original D1a Development screenshot is recorded as **unavailable**; no replacement has been created.
- No SQL was run, and no hosted environment was changed.
