# Stage D: Development isolation checks N-1 to N-6: record form

> **Status: blank. To be filled in by the project owner.**
> - Every check is **look only**, as defined in `STAGE_D_A3_EXECUTION_PACKAGE.md` §4a (revision 2): no Edit, Save, Redeploy or toggle in Netlify or Supabase. No SQL is run. D1a, D1b and D2 are **not** part of this activity.
> - **Do not record any key or password.** API host names (`<ref>.supabase.co`) are enough.
> - The results are reviewed before A3 execution is approved. All six must pass before A4.

**Date and time (UTC):** ______  **Checked by:** ______

| # | Check (package §4a) | What to record | Result | Pass? |
|---|---|---|---|---|
| N-1 | Netlify, site `claude-learning-enablement-2wnf` → Site configuration → Environment variables → `VITE_SUPABASE_URL`, every deploy context | The host for each context: Production ______ · Deploy Previews ______ · Branch deploys ______ · Local development ______ (or "not set") | | Pass if no value contains `efvgqmkjscwwmosathan` |
| N-2 | Netlify → Deploys | Any Deploy Preview or Branch deploy, its branch, and which context it uses | | Pass if none uses a context pointing to Development |
| N-3 | `view-source:` of the live site, then its `/assets/index-….js` file; search for `supabase.co` | The project host(s) found | | Pass if only `mxnwudtbfzytphxkcsvv.supabase.co`, and `efvgqmkjscwwmosathan` is absent |
| N-4 | Supabase **Development** (`/project/efvgqmkjscwwmosathan`): Authentication → Users; Sign In / Providers; URL Configuration; Logs → API Gateway and Auth (last 24 h) | User count ______ · "Allow new users to sign up" on/off ______ · Site URL ______ · Log observations ______ | | Pass if 0 users and no browser or app requests in the logs |
| N-5 | Your clone: `grep -l efvgqmkjscwwmosathan .env* 2>/dev/null` | The output (file names only) | | Pass if empty, or if you confirm no `npm run dev` from D2 until D4 is reviewed |
| N-6 | Supabase organisation members, and anyone holding the Development URL or keys | The names or roles, or "only me" | | Pass if only you, during D2–D4 |

**Stop conditions** (package §6):
- N-1 or N-3 shows Development: **stop before A4**. An isolation method needs separate approval.
- N-4 shows any user, or app or browser requests: **stop before A4**, and report.

**Observations / anything unexpected:**

______
