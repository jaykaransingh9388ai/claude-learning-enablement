# Stage D: Development isolation checks N-1 to N-6: record form

> **Status: in progress.** N-1, N-2 and N-3 recorded and passed (2026-12-12). N-4 to N-6: pending.
> - Every check is **look only**, as defined in `STAGE_D_A3_EXECUTION_PACKAGE.md` §4a (revision 2): no Edit, Save, Redeploy or toggle in Netlify or Supabase. No SQL is run. D1a, D1b and D2 are **not** part of this activity.
> - **Do not record any key or password.** API host names (`<ref>.supabase.co`) are enough.
> - The results are reviewed before A3 execution is approved. All six must pass before A4.

**Date and time (UTC):** ______  **Checked by:** ______

| # | Check (package §4a) | What to record | Result | Pass? |
|---|---|---|---|---|
| N-1 | Netlify, site `claude-learning-enablement-2wnf` → Site configuration → Environment variables → `VITE_SUPABASE_URL`, every deploy context | The host for each context: Production ______ · Deploy Previews ______ · Branch deploys ______ · Local development ______ (or "not set") | Production `mxnwudtbfzytphxkcsvv.supabase.co` · Deploy Previews `mxnwudtbfzytphxkcsvv.supabase.co` · Branch deploys `mxnwudtbfzytphxkcsvv.supabase.co` · Local development `mxnwudtbfzytphxkcsvv.supabase.co`. No Development address seen (owner's observation, 2026-12-12) | **Yes**, all four contexts |
| N-2 | Netlify → Deploys | Any Deploy Preview or Branch deploy, its branch, and which context it uses | One Production deployment, branch `main`, status Live. No Deploy Preview or Branch deploy entries; the list was checked to the bottom (owner's observation, 2026-12-12) | **Yes**, based on the current deployment list |
| N-3 | `view-source:` of the live site, then its `/assets/index-….js` file; search for `supabase.co` | The project host(s) found | Bundle `/assets/index-DWfdnVOf.js`. Project host found: `https://mxnwudtbfzytphxkcsvv.supabase.co`. `efvgqmkjscwwmosathan.supabase.co` not found. One more match is the generic placeholder `YOUR_PROJECT_ID.supabase.co` (owner's observation, 2026-12-12) | **Yes**, based on the source inspected |
| N-4 | Supabase **Development** (`/project/efvgqmkjscwwmosathan`): Authentication → Users; Sign In / Providers; URL Configuration; Logs → API Gateway and Auth (last 24 h) | User count ______ · "Allow new users to sign up" on/off ______ · Site URL ______ · Log observations ______ | | Pass if 0 users and no browser or app requests in the logs |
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
