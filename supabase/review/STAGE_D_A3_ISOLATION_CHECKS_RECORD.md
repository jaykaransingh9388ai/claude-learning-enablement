# Stage D: Development isolation checks N-1 to N-6: record form

> **Status (2026-12-12, consolidated): N-1 to N-6 not passed; no Fail.** N-1, N-2, N-3 and N-4c: **Pass**. N-4a: **Pending** (the empty-state message and "Total: 10 users (estimated)" conflict; the stop-before-A4 condition "count cannot be confirmed" is in effect). N-4b: **Pending** (sign-up on: review point). N-4d: **Pending** (coverage and caller limitations). N-5: **provisional pass, repository scope**; computer scope **Pending**. N-6: **Pending** (membership evidenced; key holders not evidenced). See "Consolidated N-1 to N-6 assessment" at the end. *Earlier status line (kept): N-4 not passed; pending independent review; N-5 and N-6 pending.*
> - Every check is **look only**, as defined in `STAGE_D_A3_EXECUTION_PACKAGE.md` §4a (revision 2): no Edit, Save, Redeploy or toggle in Netlify or Supabase. No SQL is run. D1a, D1b and D2 are **not** part of this activity.
> - **Do not record any key or password.** API host names (`<ref>.supabase.co`) are enough.
> - The results are reviewed before A3 execution is approved. All six must pass before A4.

**Date and time (UTC):** ______  **Checked by:** ______

| # | Check (package §4a) | What to record | Result | Pass? |
|---|---|---|---|---|
| N-1 | Netlify, site `claude-learning-enablement-2wnf` → Site configuration → Environment variables → `VITE_SUPABASE_URL`, every deploy context | The host for each context: Production ______ · Deploy Previews ______ · Branch deploys ______ · Local development ______ (or "not set") | Production `mxnwudtbfzytphxkcsvv.supabase.co` · Deploy Previews `mxnwudtbfzytphxkcsvv.supabase.co` · Branch deploys `mxnwudtbfzytphxkcsvv.supabase.co` · Local development `mxnwudtbfzytphxkcsvv.supabase.co`. No Development address seen (owner's observation, 2026-12-12) | **Yes**, all four contexts |
| N-2 | Netlify → Deploys | Any Deploy Preview or Branch deploy, its branch, and which context it uses | One Production deployment, branch `main`, status Live. No Deploy Preview or Branch deploy entries; the list was checked to the bottom (owner's observation, 2026-12-12) | **Yes**, based on the current deployment list |
| N-3 | `view-source:` of the live site, then its `/assets/index-….js` file; search for `supabase.co` | The project host(s) found | Bundle `/assets/index-DWfdnVOf.js`. Project host found: `https://mxnwudtbfzytphxkcsvv.supabase.co`. `efvgqmkjscwwmosathan.supabase.co` not found. One more match is the generic placeholder `YOUR_PROJECT_ID.supabase.co` (owner's observation, 2026-12-12) | **Yes**, based on the source inspected |
| N-4 | Supabase **Development** (`/project/efvgqmkjscwwmosathan`): Authentication → Users; Sign In / Providers; URL Configuration; Logs → API Gateway and Auth (last 24 h) | User count ______ · "Allow new users to sign up" on/off ______ · Site URL ______ · Log observations ______ | **In progress** (started 2026-12-12); see sub-checks N-4a to N-4d below | **Not yet.** Pass rule: N-4 section below |
| N-5 | Your clone: `grep -l efvgqmkjscwwmosathan .env* 2>/dev/null` | The output (file names only) | | Pass if empty, or if you confirm no `npm run dev` from D2 until D4 is reviewed |
| N-6 | Supabase organisation members, and anyone holding the Development URL or keys | The names or roles, or "only me" | | Pass if only you, during D2–D4 |

**Stop conditions** (package §6):
- N-1 or N-3 shows Development: **stop before A4**. An isolation method needs separate approval.
- N-4 shows any user, or app or browser requests: **stop before A4**, and report.

**Observations / anything unexpected:**

______

## Recorded observations

### N-2: Netlify Deploys page: completed 2026-12-12 (owner's report, recorded as given)

- Site: `claude-learning-enablement-2wnf`.
- One Production deployment is listed. Branch: `main`. Status: Live.
- No other Deploy Preview or Branch deployment entries are visible. The deployment list was checked to the bottom.
- **Result:** only the Production deployment is visible. **Pass: yes**, based on the current deployment list.
- The owner confirms this was an observation only. No settings, deployment or application configuration were changed.

**Reviewer notes**
- **What N-2 covers.** The live site has only one deployment: the Production context, built from `main`. Which Supabase project that deployment uses is decided by the Production value of `VITE_SUPABASE_URL` (N-1) and is shown directly by N-3. N-2 alone cannot show it.
- **What it does not cover.** N-2 shows the deployments that exist now. It does not show whether Netlify would create a Branch deploy or Deploy Preview automatically for a future push or pull request. That depends on the site's "Branches and deploy contexts" setting, and any such deploy would use the matching context's `VITE_SUPABASE_URL` (N-1).
  - Optional, look-only: check that setting before A4.
  - The other way to rule it out is the N-1 values for Deploy Previews and Branch deploys: if they don't point to Development, any automatic deploy wouldn't either.
  - During D2–D4, no new pull request or branch push should trigger a Netlify deploy against Development.
- The feature branch `claude/beautiful-hypatia-d5zt76` is not merged into `main`, so the live Production deployment does not include any Stage D work.

### N-3: published website source: completed 2026-12-12 (owner's report, recorded as given)

- The published HTML references `/assets/index-DWfdnVOf.js`.
- The JavaScript bundle contains the Supabase project URL `https://mxnwudtbfzytphxkcsvv.supabase.co` (Production).
- The Development host `efvgqmkjscwwmosathan.supabase.co` was not found in the search results.
- The last search match is `YOUR_PROJECT_ID.supabase.co`, a generic configuration placeholder, not a project URL.
- **Result:** the published JavaScript references the Production Supabase project, not Development. **Pass: yes**, based on the source inspected.
- The owner confirms no application code, settings or deployment were changed.

**Reviewer notes**
- **The placeholder is expected.** It comes from the app's setup notice, `src/components/SetupNotice.jsx` line 9. That text is shown only when the variables are missing, and it is compiled into every build. It is not a project URL.
- **This is the strongest single piece of evidence** on which project the live site uses: the value actually compiled into the deployed code. It agrees with N-2 (one Production deployment) and with the records (`DEV_ENVIRONMENT_PLAN.md`, "Fixed facts").
- **Optional, look-only strengthening.** In the same bundle page, search once for the bare reference `efvgqmkjscwwmosathan`, without `.supabase.co`. This also rules out any other form of the Development address. Expected: no match.
- **The bundle name ties this result to the current deployment.** If the site is redeployed before A4, the name changes, and N-3 should be repeated just before D2.

### N-1: Netlify environment variables: completed 2026-12-12 (owner's report, recorded as given)

- Checked under Netlify → Manage → Keys and secrets → This app. This is the current Netlify name for the page the package calls "Site configuration → Environment variables".
- `VITE_SUPABASE_URL` host in each of the four deployment contexts:

| Deployment context | Host | Result |
|---|---|---|
| Production | `mxnwudtbfzytphxkcsvv.supabase.co` | Pass |
| Deploy Previews | `mxnwudtbfzytphxkcsvv.supabase.co` | Pass |
| Branch deploys | `mxnwudtbfzytphxkcsvv.supabase.co` | Pass |
| Your computer (Local development) | `mxnwudtbfzytphxkcsvv.supabase.co` | Pass |

- **Conclusion:** all four contexts show the Production Supabase project address. No Development address was observed.
- The owner confirms no environment variables or settings were changed.
- **Supporting evidence:** screenshots are held by the owner. If they are added to the repository later, the `VITE_SUPABASE_ANON_KEY` value must be hidden first.

**Reviewer notes**
- **N-1 closes the gap left open in the N-2 notes.** Any Deploy Preview or Branch deploy created later would also be built against Production, not Development. So no Netlify deploy context can send application traffic to `efvgqmkjscwwmosathan`.
- **N-1, N-2 and N-3 agree.** The setting (N-1), the deployments that exist (N-2) and the code actually published (N-3) all point to Production.
- **Observation, outside Stage D's scope (not a blocker).** Because Deploy Previews and Branch deploys also use Production, a preview of any branch, including this feature branch, would run its application code against Production. No pull request has been opened and none is planned under Stage D; merging and deployment remain out of scope. This is recorded for the later production stages.

## Netlify isolation summary (N-1 to N-3)

| Check | Result | Basis |
|---|---|---|
| N-1 | **Pass** | All four Netlify contexts: `VITE_SUPABASE_URL` = Production host |
| N-2 | **Pass** | Only one deployment exists: Production, from `main`, Live |
| N-3 | **Pass** | The published bundle `/assets/index-DWfdnVOf.js` contains the Production host; the Development host is absent |

**Conclusion:**
- The deployed application, and any Netlify deployment built under the current settings, uses Production `mxnwudtbfzytphxkcsvv`, not Development `efvgqmkjscwwmosathan`.
- Netlify is therefore not a route for application traffic to reach Development.
- N-4 (activity and users seen in the Development project itself), N-5 (your computer) and N-6 (people) remain to be checked.

## N-4: Development Supabase project: IN PROGRESS (started 2026-12-12)

> **Not passed.** Each sub-check is recorded separately, and only from your evidence (screenshots and the values you report).
> - **Look only:** no Save, toggle, Delete, Invite or "Add user". No SQL. D1a, D1b and D2 are not run.
> - Do not change any setting, even one that looks wrong: report it instead.

**Progress so far (owner's report, 2026-12-12)**
- Development project opened: name `Claude-learning-hub-dev`, reference `efvgqmkjscwwmosathan`.
- Section open: Authentication → Users.
- First impression: the user table appears empty. **The exact zero count is not yet confirmed.** N-4a stays open until it is.

### Evidence format (one block per sub-check)

Copy this block for each sub-check and fill it in:

```
Sub-check:        N-4a / N-4b / N-4c / N-4d
Date/time (UTC):  ____
Project shown:    name ____ ; address bar contains /project/efvgqmkjscwwmosathan  yes / no
Page:             ____ (e.g. Authentication → Users)
Filters/search:   none / ____ (state any filter, search text or time range in effect)
Observed value:   ____ (exact text as shown)
Screenshot file:  ____ (keep locally; see "Screenshots" below)
Changed anything: no
Result:           decided at review (pass / stop / review), not during the check
```

### The four sub-checks

| Sub-check | Where (Development project only) | What to record | Pass when | Stop or review when |
|---|---|---|---|---|
| **N-4a: Auth user count** | Authentication → Users | <br>• The page's own empty-state message or total count. <br>• That no search text or filter is applied. <br>• If the page offers a user-type filter, that it shows all users. | **Exactly 0 users** is shown explicitly, for example by an empty-state message or a total of 0, with no filter or search applied | **Stop before A4** if there is any user, or if the count cannot be confirmed (for example a loading error). Do **not** delete users; that would need a separate decision. D2 would refuse anyway (part 10: no row in `auth.users`) |
| **N-4b: "Allow new users to sign up"** | Authentication → Sign In / Providers (the user sign-up setting); also note "Confirm email" | **On** or **Off**, exactly as shown; and Confirm email on/off | Recorded. Either value is acceptable for A3 | **Review, not a stop.** If **On**, anyone holding the Development URL and its public key could create a user through the Auth API. N-1 to N-3 show the website has no such route, so the remaining exposure depends on N-6 (who holds the Development URL and keys). Turning sign-ups off for D2–D4 is possible, but it is a settings change that **needs separate approval** and is not part of N-4 |
| **N-4c: Site URL** | Authentication → URL Configuration | The Site URL, and the Redirect URLs list (or "none") | Recorded. Expected: the project's default, or a `localhost` address. Stage E1, which sets `http://localhost:5173`, has not been done | **Review** if the Site URL or a Redirect URL is the live site `claude-learning-enablement-2wnf.netlify.app`. That would contradict N-1 to N-3 and needs an explanation before A4. These settings affect where email links point; they do not send traffic by themselves |
| **N-4d: logs, last 24 hours** | Logs → API Gateway (edge) and Logs → Auth, time range "last 24 hours" | <br>• The number of entries, or "no results". <br>• For any entry, its path (for example `/auth/v1/...` or `/rest/v1/...`), method, status and user agent or origin. <br>• Keep IP addresses out of anything shared or committed. | Only activity you can attribute to your own dashboard use: for example the dashboard's admin calls when you opened Authentication → Users, or the Logs pages themselves. **No** sign-up, login, token or `/rest/v1/` requests from browsers or the app; **no** Auth events (sign-up, login, password reset) | **Stop before A4** if there is any sign-up, login or token event, any `/rest/v1/` request from a browser or an unknown origin, or any request from `claude-learning-enablement-2wnf.netlify.app`. **Review** for any entry you cannot attribute. On the Free plan, logs are kept only briefly, so the 24-hour window is the available evidence, not a full history |

### What passes N-4 as a whole

All four sub-checks are recorded with evidence, **and**:
- N-4a shows **exactly 0 users**, confirmed;
- N-4d shows **no** application or browser traffic and no Auth events;
- N-4b and N-4c are recorded, and any review point they raise is resolved or accepted by you.

**N-4 is time-sensitive.** It must be **repeated immediately before D2**, at least N-4a and N-4d, because users or traffic could appear after today's check. Proposal §2b also applies: no sign-ups or app use until D4 is reviewed.

### Screenshots

- **The repository is public.** Keep screenshots locally. Add them to the repository only if you decide to, and then only after hiding:
  - IP addresses;
  - email addresses;
  - any key or token (the anon/publishable key, the service-role key, JWTs in log entries).
- A screenshot should show the project name or the `/project/efvgqmkjscwwmosathan` address, so it can be tied to Development.

### N-4c observation (owner's report, 2026-12-12, recorded as given)

- Development project → Authentication → URL Configuration.
- **Site URL:** `http://localhost:3000`.
- **Redirect URLs:** none configured.
- Inspection was read-only. No settings were modified.

**Reviewer note**
- `http://localhost:3000` is the Supabase default for a new project. With no Redirect URLs, email links from Development can only point to `localhost:3000`, never to the live site `claude-learning-enablement-2wnf.netlify.app`.
- This matches the records: Stage E1 (set `http://localhost:5173`) has not been done, and no application has been connected to Development.
- No review point is raised under the N-4c rule.
- Recorded as an **observation**. N-4 as a whole is decided only when N-4a and N-4d evidence is in and N-4b is recorded.

### N-4d status (2026-12-12)

- The owner reports completing the read-only review of the Development project's API Gateway and Auth logs for the last 24 hours, with screenshots.
- **The screenshots did not reach the reviewer:** no attachment and no image file was received.
- So nothing about the log contents is recorded here: no request counts, no Auth events, no errors.
- N-4d stays **pending independent review** until the screenshots, or a typed description of what each log page shows, are received and assessed against the N-4d rule above.

### N-4d: assessment of the API Gateway screenshot received (2026-12-12)

> **Note (2026-12-12):** the "Dashboard" labels below are an inference; the screenshot does not show the caller. See "Attribution correction" further down, which governs.

**What the screenshot shows**
- Project `Claude-learning-hub-dev`, branch `main`. The "PRODUCTION" label is Supabase's name for a project's default branch (9.10); the project is Development.
- Logs → API Gateway collection.
- Time filter: **"Last hour"**. Footer: "Showing 9 results". 8 entries are visible:

| Time (as displayed) | Status | Method | Path | Assessment |
|---|---|---|---|---|
| 21:45:20, 21:44:18, 21:40:06, 21:38:55 | 200 | GET | `/auth/v1/admin/custom-providers` | Dashboard: Authentication settings pages |
| 21:38:55 | 200 | OPTIONS | `/auth/v1/admin/custom-providers` | Browser pre-check for the same dashboard call |
| 21:38:33, 21:34:34 | 200 | POST | `/admin/v1/network-bans/retrieve` | Dashboard: network-restrictions panel |
| 21:34:34 | 200 | GET | `/rest-admin/v1/ready` | Dashboard: API health check |

**Assessment of what is visible**
1. **API Gateway activity:** only administrative and health endpoints, which the Supabase dashboard calls while you browse the project. They match your Authentication and URL Configuration inspection at about that time.
   - `/auth/v1/admin/*` and `/admin/v1/*` need the service role, which the public website does not hold.
   - **No application request appears:** no `/rest/v1/` data request, and no `/auth/v1/signup`, `/auth/v1/token` or other sign-in call.
2. **Auth activity:** none visible in the API Gateway entries: no sign-up, sign-in or token request. **The Auth log collection itself was not shown.**
3. **Errors or unusual activity:** none visible. All 8 entries returned 200, and each can be attributed to the dashboard.
4. **Does it support the isolation assessment?** **Yes, for the hour shown.** It agrees with N-1 to N-3, which show the website uses Production. **It is not yet sufficient for N-4d**, for three reasons:
   - the range is **"Last hour"**, not the last 24 hours;
   - the **9th result** is not visible;
   - the **Auth** log collection has not been seen.

**Still needed to assess N-4d.** Changing the time filter or scrolling is part of viewing the logs; it changes no setting.
- API Gateway with the range set to **Last 24 hours** (or the longest available), including every result. Use "Load older" or scroll until no more appear, and note the total shown.
- **Auth** logs with the same range: the total, and whether any sign-up, sign-in, token or password-reset event appears.
- Optional: in API Gateway, search `rest/v1` and `signup` / `token`, and record "no results" if so.

### N-4d: assessment of the Auth log screenshot received (2026-12-12)

> **Note (2026-12-12):** the "Dashboard" labels below are an inference; the screenshot does not show the caller. See "Attribution correction" further down, which governs.

**What the screenshot shows**
- Logs → Auth collection.
- Time filter: **"Last hour"**. The chart spans Dec 12, 2026, 08:45pm to 09:45pm.
- 4 entries, all severity INFO, message `/ | request completed`:

| Time (as displayed) | Matching API Gateway entry |
|---|---|
| 21:45:20 | GET `/auth/v1/admin/custom-providers` 21:45:20 |
| 21:44:19 | GET `/auth/v1/admin/custom-providers` 21:44:18 |
| 21:40:06 | GET `/auth/v1/admin/custom-providers` 21:40:06 |
| 21:38:55 | GET `/auth/v1/admin/custom-providers` 21:38:55 |

**Assessment**
- The 4 Auth entries are the Auth server's own record of the 4 dashboard admin calls seen in API Gateway. The times match to the second, with one 1-second difference.
- **No sign-up, sign-in, token, password-reset or user-created event** appears, and there is no warning or error severity.
- So for the hour shown, the Auth log agrees with the API Gateway log: **only your own dashboard activity, no application or user authentication activity.**
- **Still needed:** both collections with the range **Last 24 hours**, and the 9th API Gateway result. Changing the time filter is part of viewing; it changes no setting.

**Screenshot handling:** the screenshots show part of your account name. It is not added to the repository (which is public); this written record stands in for it.

### N-4: attribution correction, remaining gaps and consolidated assessment (2026-12-12)

> Added at the owner's request. The two earlier assessment sections above are kept as written; where they differ from this section, **this section governs**. No new log, user-count or sign-up evidence was received with this request, so no observation is added or changed.

#### Attribution correction (N-4d)

The earlier assessments labelled the admin and health entries "Dashboard". **The evidence does not show who or what made those requests.** It shows only time, status, method and path. Restated exactly as evidenced:

| Entries (time as displayed, time zone not shown) | Evidenced | Not evidenced |
|---|---|---|
| GET `/auth/v1/admin/custom-providers` ×4 (21:45:20, 21:44:18, 21:40:06, 21:38:55); OPTIONS same path ×1 (21:38:55) | Status 200; an administrative Auth endpoint | Caller: user agent, origin or referer, key role |
| POST `/admin/v1/network-bans/retrieve` ×2 (21:38:33, 21:34:34) | Status 200; an administrative endpoint | Caller |
| GET `/rest-admin/v1/ready` ×1 (21:34:34) | Status 200; a readiness endpoint | Caller: it may be the dashboard or the platform's own health checking |
| 9th API Gateway result | "Showing 9 results" | Its time, method, path, status |
| Auth: 4 × INFO `/ \| request completed` (21:45:20, 21:44:19, 21:40:06, 21:38:55) | Severity INFO; no sign-up, sign-in, token or password-reset message | Which request each line belongs to. The match with the four `custom-providers` calls is **by time only** |

What can and cannot be said:
- **Consistent with** the owner's dashboard inspection, which happened at about that time. That is a correlation, not proof.
- **Possible callers** of administrative endpoints: the Supabase dashboard, Supabase's own platform services, or anyone holding a service-role key or a management access token for this project.
- **Not the public website:** administrative endpoints do not accept the public (anon) key, and N-1 to N-3 show the website is configured only for Production. This narrows, but does not identify, the caller.
- **Rule applied from now on:** an entry counts as "attributed" only with evidence, for example:
  - the entry's detail panel shows the user agent, origin or referer, or the key role;
  - or the owner confirms an action at that exact time.

  Otherwise it is recorded as **"unattributed administrative or health request": a review point, not a stop.** The stop conditions are unchanged: any sign-up, sign-in or token event, any `/rest/v1/` request, or any request from the live site. This makes the existing N-4d "review for any entry you cannot attribute" rule explicit. The pass criteria are not loosened.

#### Remaining gaps

| # | Sub-check | Gap | Evidence that closes it (look only; no setting changed) |
|---|---|---|---|
| GN-1 | N-4a | The exact user count is not confirmed. Only the impression "table appears empty" is recorded | Authentication → Users, no search or filter: the page's empty-state message or total, in a screenshot that shows the project name or `/project/efvgqmkjscwwmosathan` |
| GN-2 | N-4b | "Allow new users to sign up" not recorded; "Confirm email" not recorded | Authentication → Sign In / Providers: each value **On** or **Off**, exactly as shown |
| GN-3 | N-4c | Time of the observation not stated. Otherwise recorded | Optional: the time, for the record. The value itself raises no review point |
| GN-4 | N-4d | The range seen is "Last hour", not "Last 24 hours", for both collections | API Gateway and Auth with the range **Last 24 hours**: the total shown for each |
| GN-5 | N-4d | Pagination is incomplete: the 9th result of the last hour was not seen, and the 24-hour lists are not seen at all | Scroll or "Load older" until nothing more loads. Record every entry: time, method, path, status, or for Auth its severity and message |
| GN-6 | N-4d | The additional searches have not been made | API Gateway, last 24 hours: search `rest/v1`, `signup` and `token`, and record the result count for each, or "no results" |
| GN-7 | N-4d | The origin of the administrative and health entries is not evidenced | For each such entry, if the detail panel shows them: user agent, origin or referer, key role. Hide IP addresses, emails and any key or token. Or the owner states that the entry matches their own dashboard action. Otherwise the entry stays a review point that the owner accepts or rejects |
| GN-8 | N-4d | The display time zone is not shown, so entry times cannot yet be stated in UTC | Note the time zone the dashboard uses, or record the times as "dashboard display time" (as done so far) |

#### Consolidated N-4 assessment (as of this record)

| Sub-check | State | Stop condition seen? | Review point open? |
|---|---|---|---|
| N-4a user count | **Open**: not evidenced | No evidence yet | n/a |
| N-4b sign-up setting | **Open**: not evidenced | n/a (cannot stop) | Pending its value |
| N-4c Site URL / Redirect URLs | **Observation recorded:** `http://localhost:3000`, no Redirect URLs | No | No |
| N-4d logs | **Pending independent review: incomplete.** Last hour only: 9 API Gateway results (8 seen) and 4 Auth INFO entries | **None in what was seen:** no sign-up, sign-in, token or `/rest/v1/` request, nothing from the live site, no error | **Yes:** the 8 administrative or health entries are unattributed (GN-7) |

**Overall: N-4 NOT PASSED. Status: pending independent review.**
- Nothing seen so far meets a stop condition or contradicts N-1 to N-3.
- The evidence is too incomplete to decide N-4: GN-1, GN-2 and GN-4 to GN-7 are open.
- N-4 can be decided only when:
  - N-4a shows exactly 0 users;
  - N-4b is recorded;
  - N-4d covers the full 24 hours with every entry and the searches;
  - every administrative entry is attributed or accepted by the owner as a review point.
- **Time-sensitive:** N-4a and N-4d must be repeated immediately before D2.
- **Nothing was changed:** no authentication setting, SQL, database change, D1a, D1b or D2.
- **A3 execution requires the owner's separate explicit approval.**

### N-4: owner's review of the correction, controls and completion plan (2026-12-12)

**Review outcome (owner and independent reviewer).**
- The attribution correction is accepted. The record now says "caller not shown" for the administrative and health entries.
- The evidence standard is accepted.
- N-4 stays **pending**.
- The gap list GN-1 to GN-8 is accepted, with these priorities:

| Gap | Priority |
|---|---|
| GN-1 user count | High |
| GN-2 sign-up and Confirm email | High |
| GN-3 N-4c observation time | Low |
| GN-4 24-hour logs | High |
| GN-5 all log results | High |
| GN-6 API Gateway searches | High |
| GN-7 caller attribution | High |
| GN-8 display time zone | Medium |

**Controls in force for the rest of N-4** (owner's instruction)
1. No API Gateway or Auth request is attributed to the owner's dashboard unless the available evidence establishes its origin.
2. Unknown callers stay classified as **"caller not shown"**.
3. HTTP 200 is **not** read as proof that a request was expected or authorised. It shows only that the request succeeded.
4. N-4a, N-4b, N-4c and N-4d are assessed independently. A result in one does not carry over to another.
5. Evidence that is unavailable is recorded as a **limitation**, never assumed to pass.
6. No existing stop condition is weakened.

**Clarification of earlier wording.** The "Attribution correction" above says the public website cannot be the caller, because administrative endpoints do not accept the public key. That statement is reasoning from Supabase's documented design together with N-1 to N-3. It is **not** evidence of who the caller was, and the entries stay "caller not shown".

**GN-7 qualification.** The owner is not required to prove the origin of every request when Supabase does not show it.
- If an entry's details do not show the caller, record: **"Caller not shown: Supabase log details do not expose the origin (limitation)."**
- The entry stays "caller not shown". GN-7 is then closed **as a recorded limitation, not as a pass**.
- Whether such entries are acceptable for A3 is decided in the final N-4 assessment, and that decision is the owner's.

**Collection sequence** (owner; look only, no setting changed)
1. **N-4a:** Authentication → Users. Capture the complete list or the empty-state message, with the project identity visible, and record the exact count.
2. **N-4b:** capture "Allow new users to sign up" and "Confirm email" as shown. Change neither.
3. **N-4d, API Gateway:** set **Last 24 hours** and review every page, including the 9th result from the earlier view. Then search separately for `rest/v1`, `signup` and `token`.
4. **N-4d, Auth:** set **Last 24 hours** and inspect every result. Note any authentication-related events and any errors.
5. **N-4c:** keep the existing observation (`http://localhost:3000`, no Redirect URLs), and add the date and time it was observed.

Also record the dashboard's display time zone (GN-8), if shown. If it is not shown, record that as a limitation.

**Format of the consolidated N-4 assessment** (to be prepared once the evidence is received)

| Section | Content |
|---|---|
| Evidence observed | For each sub-check: exactly what was shown, with the filter or range in effect, the date and time, and the evidence reference |
| Findings | For each sub-check separately: what the evidence establishes, and what it does not |
| Unresolved gaps | Each GN item: closed by evidence, closed as a recorded limitation, or still open |
| Stop conditions | Each N-4 stop condition: triggered, not triggered, or cannot be determined |
| Final recommendation | **Pass**, **Fail** or **Pending**, for each sub-check and for N-4 overall. Pass only if every pass rule is met by evidence and every limitation or review point has the owner's explicit acceptance. Fail if any stop condition is triggered. Otherwise Pending |

**Evidence Register** (owner's request, 2026-12-12). This is a required part of the consolidated N-4 assessment. Each conclusion in that assessment cites the Evidence IDs it rests on.

The register has these columns:

| Column | Content |
|---|---|
| Evidence ID | E-1, E-2, … in the order received. An ID is never reused or renumbered. |
| Related check | N-4a, N-4b, N-4c or N-4d (one only) |
| Evidence description | What the item shows, including the page and the filter or range in effect |
| Observation date and time | As stated or shown. Dashboard display time is labelled as such until the time zone is known (GN-8) |
| Source | Screenshot, dashboard observation (owner's typed report) or log export |
| Finding | What the item establishes, restricted to direct observation |
| Status | Pass, Fail, Pending or Limitation |

**Facts, interpretations and recommendations kept apart.** In the consolidated assessment, every statement is placed under exactly one of these labels:
- **Observed:** exactly what the evidence shows, quoted or transcribed;
- **Interpretation:** what the reviewer infers from it, with the reasoning stated;
- **Recommendation:** what the reviewer proposes. It is for the owner to decide.

The register's "Finding" column holds observed facts only. Interpretations and recommendations go in the assessment text.

**Register as it stands (draft).** It is built from the evidence already recorded above. No evidence has been changed, and every Status stays Pending until the consolidated assessment.

| Evidence ID | Related check | Evidence description | Observation date and time | Source | Finding (observed) | Status |
|---|---|---|---|---|---|---|
| E-1 | N-4a | Authentication → Users, first look | 2026-12-12, time not stated | Dashboard observation | The owner reports that the user table "appears empty". The exact count is not stated | Pending |
| E-2 | N-4c | Authentication → URL Configuration | 2026-12-12, time not stated | Dashboard observation (the owner holds a screenshot) | Site URL `http://localhost:3000`. Redirect URLs: none configured | Pending |
| E-3 | N-4d | Logs → API Gateway, filter "Last hour", project `Claude-learning-hub-dev` | 2026-12-12. Entries 21:34:34 to 21:45:20, dashboard display time, time zone not shown | Screenshot (kept by the owner, not committed) | "Showing 9 results"; 8 visible, all status 200:<br>• GET `/auth/v1/admin/custom-providers` ×4;<br>• OPTIONS on the same path ×1;<br>• POST `/admin/v1/network-bans/retrieve` ×2;<br>• GET `/rest-admin/v1/ready` ×1.<br>No caller shown. The 9th result is not visible | Pending |
| E-4 | N-4d | Logs → Auth, filter "Last hour" (chart 08:45pm to 09:45pm) | 2026-12-12. Entries 21:38:55 to 21:45:20, dashboard display time | Screenshot (kept by the owner, not committed) | 4 entries, severity INFO, message `/ \| request completed`, at 21:45:20, 21:44:19, 21:40:06 and 21:38:55. No other severity shown | Pending |

New evidence for GN-1 to GN-8 will be entered as E-5 onwards.

**Boundaries (unchanged).** No SQL. No change to Supabase authentication settings, database permissions or Netlify settings. A3 is not started. A3 and every later database change need the owner's separate explicit approval.

### N-4 sub-check records (to be filled from your evidence)

| Sub-check | Date/time (UTC) | Observed | Evidence | Result |
|---|---|---|---|---|
| N-4a user count | | Initial impression only: "table appears empty"; exact count not yet confirmed | Screenshot pending | **Open** |
| N-4b sign-up setting | | | | **Open** |
| N-4c Site URL / Redirect URLs | 2026-12-12 (time not stated) | Site URL `http://localhost:3000`; Redirect URLs: none configured. Read-only inspection, nothing modified (owner's observation) | Owner's observation; screenshot held by the owner | **Observation recorded: not a final pass.** Consistent with the expected default; raises no review point (see note) |
| N-4d API Gateway and Auth logs (24 h) | 12 Dec 2026, entries 21:34:34–21:45:20 (dashboard display time) | **Partial.** API Gateway, filter **"Last hour"**: 9 results, 8 visible, all status 200, all administrative or health endpoints (`/auth/v1/admin/custom-providers`, `/admin/v1/network-bans/retrieve`, `/rest-admin/v1/ready`); **caller not evidenced** (GN-7). No `/auth/v1/signup`, `/auth/v1/token` or `/rest/v1/` request among those visible. Auth, filter "Last hour": 4 INFO entries "request completed", matching the 4 `/auth/v1/admin/custom-providers` calls by time only; no sign-up, sign-in or token event. **Not yet seen:** the 24-hour range (both collections) the 9th API Gateway entry, the searches `rest/v1`, `signup` and `token`, and the callers of the administrative entries (gaps GN-4 to GN-8) | One API Gateway screenshot received and one Auth screenshot received (kept by the owner; not committed) | **Pending independent review: incomplete** (last hour only) |

## Consolidated N-1 to N-6 assessment (2026-12-12, documentation only)

> Prepared at the owner's request after the evidence for GN-1 to GN-8, N-5 and N-6 was received.
> - Every statement below carries one label:
>   - **Observed:** exactly what the evidence shows;
>   - **Interpretation:** the reviewer's reasoning;
>   - **Recommendation:** for the owner to decide.
> - No item is marked passed on an assumption.
> - No SQL was run, and nothing in Supabase, Netlify, GitHub settings or Production was changed.
> - Screenshots are held by the owner and are not committed: some show the account name or the email address, and the repository is public.
> - Earlier sections of this record are kept unchanged; where they differ, this section governs.

### Evidence register (continued from E-1 to E-4)

Times are the dashboard display time unless stated. They match the clock of the owner's computer (see E-9); the time zone is not shown.

| Evidence ID | Related check | Evidence description | Observation date and time | Source | Finding (observed only) | Status |
|---|---|---|---|---|---|---|
| E-5 | N-4a | Authentication → Users. The address bar shows `supabase.com/dashboard/project/efvgqmkjscwwmosathan/auth/users`; project `Claude-learning-hub-dev` | 12-12-2026, clock 22:04 | Screenshot | Search box empty, with the placeholder "Search by email". Column filter "All columns"; sort "Sorted by user ID". The body reads **"No users in your project. There are currently no users who signed up to your project"**. The footer reads **"Total: 10 users (estimated)"** | Pending |
| E-6 | N-4a | The same Users page, cropped without the footer | 12-12-2026, time not shown | Screenshot | "No users in your project"; search empty; "All columns" | Pending |
| E-7 | N-4b | Authentication → Sign In / Providers → Supabase Auth → User Signups; project `Claude-learning-hub-dev` | 12-12-2026, time not shown | Screenshot | Toggles as displayed:<br>• "Allow new users to sign up": **on**;<br>• "Allow manual linking": off;<br>• "Allow anonymous sign-ins": off;<br>• "Confirm email": **on** | Pending |
| E-8 | N-4c | Authentication → URL Configuration | 12-12-2026, clock 22:08 | Screenshot | Site URL `http://localhost:3000`; "Save changes" greyed out. Redirect URLs: "No Redirect URLs" | Pass |
| E-9 | N-4d | Logs → API Gateway, "Last hour" | 12-12-2026, clock 22:09 | Screenshot | "Showing 20 results"; 8 visible, all status 200, the newest 22:09:04:<br>• POST `/admin/v1/network-bans/retrieve`;<br>• GET `/auth/v1/admin/custom-providers`;<br>• GET `/rest-admin/v1/ready`;<br>• GET `/auth/v1/health`.<br>Chart from Dec 12, 09:09pm to 10:09pm | Pending |
| E-10 | N-4d | Logs → API Gateway, "Last 24 hours" | 12-12-2026, clock 22:11 | Screenshot | Chart from Dec 11, 2026, 10:10pm to Dec 12, 2026, 09:30pm. "Showing 100 results"; 8 visible, all status 200 (the same paths as E-9). The tooltip for the Dec 12 01:30am bar shows Errors 0, Warnings 0, Ok 11 | Pending |
| E-11 | N-4d | The same view after "Load older" | 12-12-2026, clock 22:13 | Screenshot | "Showing 119 results"; 8 visible, from 00:37:26 to 00:40:57, all status 200:<br>• GET `/auth/v1/health`;<br>• GET `/admin/v1/service/versions`;<br>• POST `/admin/v1/network-bans/retrieve`;<br>• GET `/rest-admin/v1/ready` | Pending |
| E-12 | N-4d | The same view after a further "Load older" | 12-12-2026, clock 22:14 | Screenshot | "Showing 121 results". The visible entries are the same as in E-11. The "Load older" button is still displayed | Pending |
| E-13 | N-4d | API Gateway, "Last 24 hours", search `rest/v1` | 12-12-2026, clock 22:17 | Screenshot | "No results found" | Pending |
| E-14 | N-4d | API Gateway, "Last 24 hours", search `signup` | 12-12-2026, time not shown | Screenshot | "No results found" | Pending |
| E-15 | N-4d | API Gateway, "Last 24 hours", search `token` | 12-12-2026, time not shown | Screenshot | "No results found" | Pending |
| E-16 | N-4d | Logs → Auth, "Last 24 hours" (two screenshots) | 12-12-2026, time not shown | Screenshot | "Showing 6 results"; 5 visible, all INFO `/ \| request completed`, at 22:07:21, 21:45:20, 21:44:19, 21:40:06 and 21:38:55. The tooltip for the Dec 12 09:30pm bar shows Errors 0, Warnings 0, Ok 5 | Pending |
| E-17 | N-4d | Logs → Auth, "Last 24 hours", after "Load older" | 12-12-2026, time not shown | Screenshot | "Showing 7 results"; the same 5 entries visible; the tooltip is the same | Pending |
| E-18 | N-5 | GitHub repository root listing | 12-12-2026, time not shown | Screenshot | The root shows `.env.example` and `.gitignore`. No `.env` file appears in the listing | Pending |
| E-19 | N-5 | GitHub file finder on branch `claude/beautiful-hypatia-d5zt76`, query `.env` | 12-12-2026, time not shown | Screenshot | Result listed: **`.env.example`** (path `/.env.example`). No file named `.env` is listed | Pending |
| E-20 | N-5 | `.env.example` contents and filename searches | 12-12-2026, time not shown | Owner's report (dashboard observation) | `.env.example` holds placeholders `YOUR_PROJECT_ID` and `YOUR_PUBLIC_ANON_KEY`. `.env.local`, `.env.production` and `.env.development`: not found | Pending |
| E-21 | N-5 | Independent reviewer's summary of `.gitignore` and of the search results | 12-12-2026 | Third-party reviewer summary (secondary, not primary evidence) | States that the rules `.env`, `.env.*` and `!.env.example` are present. Marks `.env` and `.env.development` as "not yet independently searched" at that time | Superseded by E-20 and E-22 |
| E-22 | N-5 | Reviewer's repository inspection of the local clone, which holds the fetched branches `main` and `claude/beautiful-hypatia-d5zt76` | 2026-12-12 | Repository inspection (git commands, read-only) | Every commit was searched:<br>• `git ls-files` and `git log --all --name-only` list only `.env.example` as a tracked env-style file, now or ever;<br>• no key-shaped string (`eyJhbGciOi`, `sb_publishable_`, `sb_secret_`) appears in any commit;<br>• `.gitignore` lines 6–8 are `.env`, `.env.*`, `!.env.example`;<br>• `.env.example` line 6 is `VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co`, and line 7 is `VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY` | Pass (repository scope) |
| E-23 | N-6 | GitHub → Settings → Collaborators and teams | 12-12-2026, time not shown | Screenshot | "Public repository: this repository is public and visible to anyone". Direct access: "0 collaborators have access to this repository. Only you can contribute to this repository." | Pending |
| E-24 | N-6 | Supabase project settings, Development | 12-12-2026, time not shown | Screenshot (shows the owner's email: not committed) | Project ID `efvgqmkjscwwmosathan`; region `ap-northeast-1` (Tokyo). Project access: "Organization-wide access. All 1 organization members can access this project." One member, role Owner, marked as the viewing user | Pending |
| E-25 | N-6 | GitHub account two-factor authentication | 12-12-2026 | Owner's report; no screenshot received | Enabled | Pending |
| E-26 | N-6 | GitHub secret scanning | 12-12-2026 | Owner's report; no screenshot received | Enabled; 0 open and 0 closed alerts in the displayed alert view | Pending |
| E-27 | N-6 | Reviewer's repository inspection | 2026-12-12 | Repository inspection (read-only) | The Development project reference `efvgqmkjscwwmosathan` appears in **68 tracked files** of this public repository. The form `efvgqmkjscwwmosathan.supabase.co` appears only in review documents. No Development or Production API key appears in any commit (see E-22) | Pending |

**Correction for N-5 (owner's request).**
- The earlier search result "`.env`" was the file `.env.example`, matched by the search text `.env`. It was not a file named `.env`.
- **No file named `.env` has been identified** in the branch or in the repository's history (E-19, E-22).

### N-1 to N-6: assessment

| Check | Evidence IDs | Observed | Interpretation | Status | Outstanding limitation | Recommendation |
|---|---|---|---|---|---|---|
| **N-1** Netlify variables | Owner's observation (recorded above) | All four contexts set `VITE_SUPABASE_URL` to `mxnwudtbfzytphxkcsvv.supabase.co` | No Netlify build uses Development | **Pass** | The owner's screenshots are not committed | Repeat immediately before D2 |
| **N-2** Deployments | Owner's observation | One Production deployment, from `main`, Live | — | **Pass** | Shows the current list only | Repeat before D2 |
| **N-3** Published source | Owner's observation | The bundle `index-DWfdnVOf.js` contains the Production host; the Development host is absent | The live site uses Production | **Pass** | Tied to this bundle name | Repeat before D2 if the site is redeployed |
| **N-4a** User count | E-1, E-5, E-6 | "No users in your project", **and** "Total: 10 users (estimated)", on the same page with no search or filter | The page gives two different answers. The estimate is probably a database statistic that can lag behind deletions, but nothing shown proves this. **Exactly 0 is not confirmed** | **Pending: the stop-before-A4 condition "count cannot be confirmed" is in effect** | The dashboard does not give an exact count. An exact count needs a read-only query, which needs separate approval and is not proposed here | Owner's decision, before A4 (not needed for A3):<br>(a) approve a separate read-only exact count;<br>(b) accept the empty-state message, relying on D2 part 10 (which refuses if `auth.users` has any row) as the fail-closed backstop;<br>(c) explain the estimate from your own knowledge, for example test users created and later deleted |
| **N-4b** Sign-up settings | E-7 | Sign-up **on**; Confirm email on; manual linking off; anonymous sign-ins off | Anyone holding the Development URL (public, E-27) **and** its public key could attempt a sign-up. Confirm email limits sign-in, not account creation. A sign-up before D2 makes D2 refuse; one during D2–D4 makes the rollback refuse | **Pending: review point** | — | Owner's decision before A4: accept as is, or approve, separately, turning sign-ups off for D2–D4. No change is made now |
| **N-4c** Site URL | E-2, E-8 | Site URL `http://localhost:3000`; no Redirect URLs | The default; email links cannot point to the live site | **Pass** | — | — |
| **N-4d** Logs, last 24 hours | E-3, E-4, E-9 to E-17 | API Gateway: 121 results loaded, about 24 seen, all status 200, all paths under `/admin/v1/`, `/auth/v1/admin/`, `/auth/v1/health` or `/rest-admin/v1/ready`. Searches `rest/v1`, `signup` and `token`: no results. Auth: 7 results loaded, 5 seen, all INFO `request completed`. Chart tooltips show 0 errors and 0 warnings for the bars hovered | No stop condition appears in what was seen. The paths seen are administrative or health endpoints | **Pending** | **Coverage:** about 97 API Gateway and 2 Auth entries were not seen, and "Load older" was still offered at 121. **Caller:** not shown, a platform limitation (GN-7), so no entry is attributed to the dashboard, the application or any person. **Search:** not confirmed to match the request path. **Time zone:** not shown (GN-8; display times match the owner's clock) | View the remaining entries, for example with the log download button or by filtering Status for anything other than 200. Search `health` to confirm that the search matches paths. Accept or reject the caller limitation. Repeat immediately before D2 |
| **N-5** Environment files | E-18 to E-22 | Repository: only `.env.example`, with placeholders, has ever been tracked; `.env` and `.env.*` are git-ignored; no keys appear in the history | No Development credentials or host are configured through the repository | **Provisional pass (repository scope)**; **Pending** for the computer scope | Filename and history searches cover tracked files only. Git-ignored files on any computer are, by design, invisible to GitHub. N-5 as defined (package §4a) concerns the owner's own clone: `grep -l efvgqmkjscwwmosathan .env*` | Owner to state one of:<br>• there is no local clone;<br>• the grep printed nothing;<br>• no `npm run dev` will be run from D2 until D4 is reviewed (the package's alternative pass) |
| **N-6** Access | E-23 to E-27 | GitHub: public, 0 collaborators; 2FA on; secret scanning on, 0 alerts. Supabase: 1 organisation member (Owner) | **Membership is evidenced: only the owner.** Key holders are not evidenced. The Development URL is public (E-27), so "who holds the URL" is anyone. The pass rule therefore depends on who holds the **keys** | **Pending** | Not yet evidenced:<br>• whether the Development keys were ever copied anywhere (local files, chats, other tools);<br>• Supabase account access tokens and connected integrations;<br>• Supabase account 2FA (the GitHub 2FA covers Supabase only if you sign in to Supabase with GitHub) | Look-only checks:<br>• Supabase Account → Access Tokens (list only);<br>• Organization → Integrations or OAuth apps;<br>• the Supabase account's MFA status.<br>Then the owner's statement on where the Development keys have been used or pasted |

### Consolidated position

| | N-1 | N-2 | N-3 | N-4a | N-4b | N-4c | N-4d | N-5 | N-6 |
|---|---|---|---|---|---|---|---|---|---|
| Status | Pass | Pass | Pass | Pending (stop-before-A4 condition in effect) | Pending (review point) | Pass | Pending | Provisional pass (repository); Pending (computer) | Pending |

- **N-1 to N-6 overall: not passed.** **Fail: none.**
  - The one stop condition in effect is N-4a's "count cannot be confirmed". Under package §6 it is a **stop before A4**, not before A3.
- **Effect on A3.** Package §4a says N-1 to N-6 are recommended before A3, but "not needed for A3's safety", because D1a and D1b change nothing whatever traffic exists.
- **Effect on A4.** A4 needs all six to pass, and N-4a and N-4d repeated immediately before D2.

### Outstanding gaps and risks

| # | Gap or risk | Blocks | Severity |
|---|---|---|---|
| R-1 | N-4a: the empty-state message and the estimated total of 10 conflict | A4 | High |
| R-2 | N-4d: about 97 API Gateway and 2 Auth entries not seen; search matching not verified | A4 | High |
| R-3 | N-4d: the caller of the administrative requests is not shown (platform limitation) | A4 (owner's acceptance needed) | Medium |
| R-4 | N-4b: sign-up is on and the Development URL is public | A4 (owner's decision) | Medium. Fail-closed: D2 part 10 refuses if a user exists before D2 |
| R-5 | N-5: the owner's own computer is not evidenced | A4 | Medium |
| R-6 | N-6: who holds the Development keys is not evidenced | A4 | Medium |
| R-7 | Time sensitivity: N-1 to N-4 can change after today | A4 (repeat before D2) | Medium |
| R-8 | The display time zone is not shown | None (documentation) | Low |

