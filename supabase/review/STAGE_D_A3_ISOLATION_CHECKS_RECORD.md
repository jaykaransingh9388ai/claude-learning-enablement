# Stage D: Development isolation checks N-1 to N-6: record form

> **Status: in progress.** N-2 recorded (2026-12-12). N-1: result not yet received for the record. N-3 to N-6: pending.
> - Every check is **look only**, as defined in `STAGE_D_A3_EXECUTION_PACKAGE.md` §4a (revision 2): no Edit, Save, Redeploy or toggle in Netlify or Supabase. No SQL is run. D1a, D1b and D2 are **not** part of this activity.
> - **Do not record any key or password.** API host names (`<ref>.supabase.co`) are enough.
> - The results are reviewed before A3 execution is approved. All six must pass before A4.

**Date and time (UTC):** ______  **Checked by:** ______

| # | Check (package §4a) | What to record | Result | Pass? |
|---|---|---|---|---|
| N-1 | Netlify, site `claude-learning-enablement-2wnf` → Site configuration → Environment variables → `VITE_SUPABASE_URL`, every deploy context | The host for each context: Production ______ · Deploy Previews ______ · Branch deploys ______ · Local development ______ (or "not set") | | Pass if no value contains `efvgqmkjscwwmosathan` |
| N-2 | Netlify → Deploys | Any Deploy Preview or Branch deploy, its branch, and which context it uses | One Production deployment, branch `main`, status Live. No Deploy Preview or Branch deploy entries; the list was checked to the bottom (owner's observation, 2026-12-12) | **Yes**, based on the current deployment list |
| N-3 | `view-source:` of the live site, then its `/assets/index-….js` file; search for `supabase.co` | The project host(s) found | | Pass if only `mxnwudtbfzytphxkcsvv.supabase.co`, and `efvgqmkjscwwmosathan` is absent |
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

### N-1: Netlify environment variables

- **Not yet recorded:** no N-1 result has been received for this record.
- Please send the host name recorded for each context (Production, Deploy Previews, Branch deploys, Local development, or "not set"). It will be recorded as given. No keys.
