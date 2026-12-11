# Development environment plan: `claude-learning-hub-dev`

**Status: prepared for review only.** Nothing here has been run against any Supabase project or
Netlify site. Each step marked **[MANUAL]** is done by you, and each marked **[APPROVAL]** needs your
explicit approval before it is done.

> **Corrected fact.** The Supabase project **`mxnwudtbfzytphxkcsvv` is PRODUCTION.** It serves the
> live Netlify production site `claude-learning-enablement-2wnf.netlify.app`. It is on the Free plan,
> which has **no scheduled backups** and no point-in-time recovery. From now on, every "development
> project" step in `PHASE2_REVIEW.md` means the **new** project `claude-learning-hub-dev` and never
> `mxnwudtbfzytphxkcsvv`.

Files for this plan (all on branch `claude/beautiful-hypatia-d5zt76`):

| File | What it is | Changes anything? |
|---|---|---|
| `scripts/supabase-backup.sh` | Logical backup of one project, run on your own computer | No (read-only `pg_dump`) |
| `supabase/reports/environment_snapshot.sql` | Structure, grants and row counts of a project; no personal data | No (single `SELECT`) |
| `supabase/dev/00_mark_development_project.sql` | Creates an empty marker schema in the dev project only | Yes, dev only, once |
| `supabase/dev/01_assert_development_project.sql` | Guard pasted before any dev script; stops if the marker is missing | No |
| `supabase/reports/phase2_preflight_report.sql`, `phase2_backfill_preview.sql`, `phase2_postmigration_verification.sql` | Phase 2 reports (from earlier stages) | No |

---

## 1. Review of commit `8e11f17` against the previously reviewed version `e69e8d7`

There are 4 files: 398 lines added, 2 removed. Nothing else changed. In particular, the initial schema,
the test suite, the rollback script, the pre-flight report and all frontend code are unchanged.

| File | Change | Effect |
|---|---|---|
| `supabase/migrations/202612110001_phase2_security_hardening.sql` | **+5 lines** after the allowlist and audit-log grants: a comment and `revoke all on sequence public.admin_role_events_id_seq from anon, authenticated, service_role;` | Removes Supabase's default `USAGE, SELECT, UPDATE` on the audit log's identity sequence from all API roles. Audit rows are inserted only by owner-run `SECURITY DEFINER` functions, so nothing needs these grants. Data is not affected. Re-applying it is harmless. The rollback still removes the sequence, because it is dropped together with `admin_role_events` |
| `supabase/PHASE2_REVIEW.md` | +29 / −2 lines | §3: the sequence note, plus the before and after privilege explanation (TRUNCATE, TRIGGER, REFERENCES, direct writes). §7: step 2 mentions the pre-flight and back-fill preview files; new step **4a** for the verification query; step 8 uses it on production. §9: a new local-results row. §11: new row 16a |
| `supabase/reports/phase2_backfill_preview.sql` | **New**, 25 lines, read-only | One row per empty profile name: length before and after trim, and the migration's action. It never shows names |
| `supabase/reports/phase2_postmigration_verification.sql` | **New**, 339 lines, read-only | 22 checks (PASS / FAIL / INFO) plus an overall verdict. It covers the exact table, column, sequence and function privileges; `service_role` limits; RLS; the exact 22 policies; 14 triggers; single-admin indexes; admin state; back-fill; and counts |

The full diff is on the branch:

```bash
git diff e69e8d7 8e11f17
```

---

## 2. Create the development project `claude-learning-hub-dev`

| # | Step | Type |
|---|---|---|
| C1 | Supabase dashboard → your organization → **New project**. Name: `claude-learning-hub-dev`. Region: **the same as production** (Project Settings → General of `mxnwudtbfzytphxkcsvv` shows it; reading it changes nothing). Plan: Free. | [MANUAL] [APPROVAL] |
| C2 | Database password: generate a **new** strong password and store it in your password manager as "claude-learning-hub-dev DB". Never reuse the production password, and never paste it into chat. | [MANUAL] |
| C3 | If the creation form offers security options such as "Enable Data API" or "automatically expose new tables", keep the Data API **on** (the app uses it), and **write down** what you chose. Phase 2 revokes privileges explicitly, and the verification query detects any difference. | [MANUAL] |
| C4 | When it is ready, note the new **project reference** from the dashboard URL (`/project/<ref>`). Check that it is **not** `mxnwudtbfzytphxkcsvv`, and label it "DEV" in your password manager. | [MANUAL] |
| C5 | Settings → Infrastructure: note the **Postgres version** of dev and of production. If they differ, record it as risk R5. | [MANUAL] |
| C6 | **Before anyone signs up**, run `supabase/dev/00_mark_development_project.sql` in the dev SQL Editor. It refuses to run if the project already has users. Expected result: `development marker present`. | [MANUAL] [APPROVAL] |
| C7 | Authentication → Sign In / Providers: **Email** enabled and **Confirm email** on. Mirror production's settings: read them in production without saving anything, and record them as in §4.2. | [MANUAL] |
| C8 | Authentication → URL Configuration: **Site URL** `http://localhost:5173`. **Redirect URLs**: `http://localhost:5173/**`. Add a dev Netlify URL later, only if one is approved (§3.3). | [MANUAL] |
| C9 | Email: the built-in mail service is heavily rate-limited, and may only deliver to your organization's team members (check the notice in Authentication → Emails). For the V-steps, either space them out or configure custom SMTP **for dev only**. | [MANUAL] |
| C10 | Project Settings → API (or API Keys): copy the dev **Project URL** and **publishable or anon key** into a local, git-ignored `.env.development.local` (§3.2). Do not copy the secret or `service_role` key anywhere except your password manager. | [MANUAL] |
| C11 | Free plan limits: at most **2 active free projects** per organization (production + dev). Free projects **pause after about a week without activity**; restore a paused dev project from the dashboard. | note |

---

## 3. Separating Development and Production

### 3.1 Inventory

| Item | Where it lives | Production | Development | Secret? |
|---|---|---|---|---|
| `VITE_SUPABASE_URL` | Netlify env (build time), local `.env*` | `https://mxnwudtbfzytphxkcsvv.supabase.co` | `https://<dev-ref>.supabase.co` | No (public, bundled) |
| `VITE_SUPABASE_ANON_KEY` | Netlify env (build time), local `.env*` | prod anon or publishable key | dev anon or publishable key | No (public, but project-specific) |
| `NODE_VERSION` | `netlify.toml` | 22 | 22 | No (same for both) |
| `service_role` or secret API key | Password manager **only** | prod | dev | **Yes**. Never in Netlify, never `VITE_` |
| Database password and connection strings | Password manager **only** | prod | dev | **Yes** |
| JWT secret / signing keys | Supabase (per project) | prod | dev | **Yes**. Never copied between projects |
| Supabase personal access token (CLI) | Your machine, if used | account-wide | account-wide | **Yes**. It reaches **both** projects (risk R3) |
| Supabase CLI link (`supabase/.temp/project-ref`) | Local, now git-ignored | — | link only to dev | No, but decides where `db push` goes |
| Auth Site URL and Redirect URLs | Supabase Auth settings | `https://claude-learning-enablement-2wnf.netlify.app` (+ `/**`) | `http://localhost:5173` (+ `/**`) | No |
| Auth email templates, SMTP, rate limits, confirm-email setting | Supabase Auth settings | as configured | mirror prod (except SMTP sender) | SMTP password is secret |
| Admin email (`admin_email()` in SQL) | Migration | `jaykaransingh9388@gmail.com` | same, but a **separate** account in each project | No |

The frontend reads only `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` (`src/lib/supabase.js`). Vite
bakes them into the bundle **when the site is built**, so changing them in Netlify affects the site
only after a new build.

### 3.2 Local development (no deployment needed; recommended first)

- `.env.development.local` (already ignored by `.env.*`) holds **dev** values only. `npm run dev` uses it.
- Keep **no** production values in any local `.env` file.
- Before each session: open the site, then DevTools → Network, and check that requests go to `<dev-ref>.supabase.co`.

### 3.3 Netlify options (each one is a deployment: **[APPROVAL]**; nothing is changed now)

| Option | How | Pros | Cons |
|---|---|---|---|
| **A (recommended later)**: separate Netlify site `claude-learning-hub-dev` | New site from the same repo, building the feature branch; its own two `VITE_` variables with dev values | Full isolation: the prod site's variables are never touched | One more site to manage; its URL is public |
| B: same site, context-scoped variables | Production context = prod values; Deploy previews and Branch deploys = dev values | One site | One mis-scoped variable points previews at prod or prod at dev; editing the prod site's variables is itself a change |
| C: local only | §3.2 | No deployment at all | Email links must go to `localhost` |

For now: **Option C**. Decide between A and B before Phase 2 reaches production.

---

## 4. Backup and recovery (production, read-only)

Taking a backup only **reads** production. It still connects to it, so it needs your approval, and you
run it yourself from your own computer. It is the only backup on the Free plan.

### 4.1 PostgreSQL schema, data and Auth users: `scripts/supabase-backup.sh`

1. [MANUAL] Install the Supabase CLI and start Docker. Alternatively, have a `pg_dump` whose major version is at least the server's, and set `USE_PG_DUMP=1`.
2. [MANUAL] Dashboard → **Connect** → **Session pooler** connection string (port 5432). The direct `db.<ref>.supabase.co` host may be IPv6-only. Don't use port 6543.
3. [MANUAL] [APPROVAL] Run the backup from the repository folder:
   ```bash
   scripts/supabase-backup.sh production
   ```
   Paste the connection string at the hidden prompt, then type the project reference to confirm. The script refuses to continue if the reference isn't in the connection string.
4. It writes `backups/production-<UTC time>/`:
   - `roles.sql`: custom roles;
   - `schema.sql`: tables, functions, triggers, **RLS policies and GRANTs**;
   - `data.sql`: every row, **including `auth.users` and `auth.identities`**, with password hashes;
   - `SHA256SUMS` and `MANIFEST.txt`.

   It checks that `auth.users`, `auth.identities` and `public.profiles` are in the data file, and that `schema.sql` contains policies and grants. **Any `FAIL` means the backup can't be relied on.**
5. [MANUAL] [APPROVAL] In the production SQL Editor (read-only), run `supabase/reports/environment_snapshot.sql`. Export it as CSV and store it with the backup. Its `counts_*` rows are the reference for any restore check.
6. [MANUAL] Store the folder **encrypted**, for example in an encrypted disk image or a password-manager attachment. It contains personal data. Never commit it (`backups/` is git-ignored), and never upload it to chat.

### 4.2 Auth configuration (not in any database dump)

[MANUAL] Record these from the production dashboard by reading only. Screenshots or notes are fine,
kept with the backup:
- Site URL and Redirect URLs;
- enabled providers;
- confirm-email and secure-email-change settings;
- email templates (copy the text);
- SMTP settings (the password is in your password manager, not in the notes);
- rate limits, JWT expiry and session settings.

They are needed to rebuild a project after a restore. They aren't changed by Phase 2.

### 4.3 Storage files

The app doesn't use Supabase Storage: there are no `storage` calls in `src/`, and `avatar_url` is
only a text column. Confirm this with the snapshot's `storage_buckets` and `counts_storage.objects`
rows.
- If buckets and objects are `none` / `0`, there is nothing to back up.
- Otherwise, the dump has only **metadata** (`storage.objects` rows), not the files. Download the files with the dashboard (Storage → bucket → download), or with an S3-compatible tool using Storage's S3 credentials, which are a secret. Back up the bucket settings and Storage policies from the dashboard too (Storage policies are in `schema.sql` only if they're in the dumped schemas).

### 4.4 Permissions

| What | Captured by |
|---|---|
| Table, column, function and sequence GRANTs; RLS enabled; policies | `schema.sql`, plus snapshot rows 14–18 |
| Custom roles | `roles.sql` (Supabase-managed roles such as `anon`, `authenticated` and `service_role` are recreated by every project) |
| Admin role assignments (`user_roles`; after Phase 2, also `admin_allowlist` and `admin_role_events`) | `data.sql` |
| API keys, JWT secret | **Not** backed up. A restored project has new keys (see R-C) |

### 4.5 Verify the backup without touching any Supabase project (recommended)

[MANUAL] On your own computer, run `supabase init` in an empty temporary folder, then `supabase start`
(a local Supabase in Docker). Restore into it:

```bash
psql --single-transaction --variable ON_ERROR_STOP=1 --file roles.sql --file schema.sql --command 'SET session_replication_role = replica' --file data.sql --dbname "postgresql://postgres:postgres@127.0.0.1:54322/postgres"
```

Then run `environment_snapshot.sql` against it, and compare its `counts_*` rows with the production
snapshot from §4.1 step 5.
- Errors about objects that already exist in the local stack may need the Supabase guide "Backup and restore using the CLI". Record them, because they'll happen in a real restore too.
- **Don't restore production data into `claude-learning-hub-dev`.** Dev must hold test accounts only.

### 4.6 Recovery procedures

| Scenario | Recovery |
|---|---|
| R-A: a migration fails during apply | It runs in one transaction, so nothing changed. Confirm with the snapshot (`phase2_applied = false`, counts unchanged). Stop and report. |
| R-B: Phase 2 applied, but a functional problem | `supabase/rollback/…_down.sql` (**separate approval**). Then compare the snapshot with the one taken before. The rollback doesn't touch Auth data. |
| R-C: data lost or corrupted in production (Free plan: no platform restore) | (1) Create a new project; with the 2-project limit, dev may have to be paused or deleted first. (2) Restore the §4.1 files with the §4.5 command, pointed at the new project's session-pooler string. (3) Re-apply the Auth settings from §4.2 and any Storage files from §4.3. (4) Compare snapshots. (5) **[APPROVAL]** Change the Netlify production `VITE_` variables and redeploy. Consequences: new project URL and keys. Users keep their passwords (hashes are restored), but all sessions end, and pending email links stop working. Data written after the backup is lost. |
| R-D: one table damaged | Restore that table's `COPY` block from `data.sql` into a scratch table, compare, then repair. Plan this separately; never improvise on production. |
| Prevention | Take a fresh backup (§4.1) **immediately before** any production change. Consider the Pro plan for daily backups, and the point-in-time-recovery add-on, before go-live. |

---

## 5. Can Phase 2 be applied to a fresh development project?

**Yes, provided the initial schema is applied first, in this order:**
1. `202612100001_initial_schema.sql`
2. `202612110001_phase2_security_hardening.sql`

**It doesn't depend on any existing data.** With zero users, the steps that act on existing data do
nothing: admin carry-over and demotion, display-name back-fill, long-name notices and legacy-row
notices. Pre-flight report key `01_schema_state` should show the initial schema present and Phase 2
absent.

**It does depend on schema and on Supabase built-ins:**
- `public.user_roles` and `public.lessons` from the initial schema. Section 0 aborts with "Apply 202612100001_initial_schema.sql before this migration." if they are missing.
- The `auth` schema: `auth.users` (`id`, `email`, `email_confirmed_at`, `deleted_at`, `raw_user_meta_data`) and `auth.uid()`.
- The roles `anon`, `authenticated` and `service_role`.
- The `postgres` role being allowed to create triggers on `auth.users`. The initial schema already relies on this for `on_auth_user_created`.
- `gen_random_uuid()` and `md5()`, which are core PostgreSQL. `pgcrypto` comes from `create extension if not exists` in the initial schema.

**What has been proven so far:** only on local PostgreSQL 16 with a Supabase emulation (97 checks,
fresh-project scenario included). **That doesn't prove Supabase compatibility.** It will be proven, or
disproven, only by checklist §6 on the real dev project:
- the suite running as the real `postgres` role, with the real `auth` schema and real API roles;
- the verification query;
- the V1–V20 tests through the real Auth and REST APIs.

**A fresh dev project proves the migration against the repository's schema, not against production's
actual schema.** Production may have drifted. There's a hint: the live frontend on `main` reads
`profiles.full_name`, a column the repository's schema doesn't have. So before Phase 2 goes anywhere
near production:
- compare the `public_columns_fingerprint`, `policies`, `triggers_on_auth_users` and grants rows of the two snapshots;
- or `diff` production's `schema.sql` against a dev `schema.sql` taken right after the initial schema.

---

## 6. Development-only migration execution checklist

**Rules for every step:**
- Work in `claude-learning-hub-dev` only. Before each SQL Editor run, check that the dashboard URL shows the **dev reference**.
- Every script that changes anything is pasted as: `begin;`, then `01_assert_development_project.sql`, then the script, then `commit;`.
- **Stop at the first unexpected error, FAIL or difference**, and report it before continuing.
- Nothing in this checklist touches `mxnwudtbfzytphxkcsvv`, Netlify, `main` or admin roles in production.

### 6.1 Pre-migration (dev)

| # | Step | Expected | Type |
|---|---|---|---|
| D1 | §2 completed; marker created (C6) | `development marker present` | [MANUAL] [APPROVAL] |
| D2 | Snapshot on dev (`environment_snapshot.sql`). This also tests the query on an empty project before it is ever run on production. | `is_development_marker_present = true`; `phase2_applied = false`; `public_tables` = none; all `counts_*` 0 or "table not present" | [MANUAL] |
| D3 | Apply the initial schema: `begin;` + guard + `202612100001_initial_schema.sql` + `commit;` | Success | [MANUAL] [APPROVAL] |
| D4 | Snapshot again; save as "dev after initial schema" | 8 public tables; 1 trigger on `auth.users` (`on_auth_user_created`); browser grants = Supabase defaults | [MANUAL] |
| D5 | Compare with production's snapshot (§4.1 step 5): `public_columns`, `policies`, `triggers_on_auth_users`, `public_functions`, grants, extensions, server version | Differences are listed and explained. **Any production drift is decided on before Phase 2 is approved for production** | [MANUAL]; I can review the CSVs, which contain no personal data |
| D6 | `phase2_preflight_report.sql` on dev | Zero users and progress; P4 shows the excess default grants; no admin | [MANUAL] |
| D7 | `phase2_postmigration_verification.sql` **before** Phase 2 | `OVERALL = FAIL`, listing the excess grants. This confirms the query sees the real Supabase defaults | [MANUAL] |

### 6.2 Apply Phase 2 (dev)

| # | Step | Expected | Type |
|---|---|---|---|
| D8 | `begin;` + guard + the whole `202612110001_phase2_security_hardening.sql` (commit `8e11f17` or later approved) + `commit;` | Success, with `Phase 2:` notices: 0 filled, 0 demoted, no admin carried over | [MANUAL] [APPROVAL] |
| D9 | If it errors | Nothing changed (one transaction). Confirm `phase2_applied = false` in the snapshot. **Stop and report.** | [MANUAL] |

### 6.3 Post-migration and security validation (dev)

| # | Step | Expected | Type |
|---|---|---|---|
| D10 | `phase2_postmigration_verification.sql` | `OVERALL = PASS`. In particular: check 2 shows no TRUNCATE, TRIGGER or REFERENCES; check 3 no direct learner-record writes; check 5 no sequence grants; checks 6 and 9 the `service_role` limits | [MANUAL] |
| D11 | Test suite: `phase2_security_tests.sql` in the SQL Editor. It runs in one transaction and rolls back. Prefix the guard block. | `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)`: 97 PASS, 0 SKIP on an empty project. If it can't insert its temporary test user into `auth.users` as `postgres`, record that as a Supabase difference and stop. | [MANUAL] [APPROVAL] |
| D12 | Snapshot after the suite | Identical to the D10-time snapshot, which proves the suite's rollback left nothing behind | [MANUAL] |
| D13 | Run the frontend locally against dev (§3.2); V2–V5: sign up as `jaykaransingh9388@gmail.com` in **dev**, verify, then `bootstrap_admin(<dev uuid>)` | Admin only after bootstrap. This is the only admin change, and it is in dev only. | [MANUAL] [APPROVAL] |
| D14 | Verification query again | `OVERALL = PASS`; check 16 shows the dev admin as allowlisted and mirrored | [MANUAL] |
| D15 | V6–V20 from `PHASE2_REVIEW.md` §10.3, with dev keys in your own terminal (never in chat) | Each one as specified; record PASS or FAIL | [MANUAL] |

### 6.4 Rollback validation (dev rehearsal)

| # | Step | Expected | Type |
|---|---|---|---|
| D16 | Snapshot; save as "before rollback" | — | [MANUAL] |
| D17 | Rollback script (it has its own `begin`/`commit`, so insert the guard block right after its `begin;`) | Its report and self-check pass; commit | [MANUAL] [APPROVAL] |
| D18 | Snapshot | Structure rows equal "dev after initial schema" (D4). Users and profiles kept; Phase 2 tables gone | [MANUAL] |
| D19 | Re-apply Phase 2 (as D8), then D10 and D11 | `PASS` again; the admin must be bootstrapped again (the allowlist was dropped) | [MANUAL] [APPROVAL] |

### 6.5 Recovery validation

| # | Step | Expected | Type |
|---|---|---|---|
| D20 | Production backup (§4.1), taken before any production change | All script checks OK; checksums stored | [MANUAL] [APPROVAL] |
| D21 | Restore rehearsal into a **local** Supabase stack (§4.5), not into dev | `counts_*` equal the production snapshot; any restore errors recorded | [MANUAL] |
| D22 | Auth settings and Storage inventory recorded (§4.2, §4.3) | Complete | [MANUAL] |

**Exit criteria for development:** D10, D11, D14, V1–V20 and D16–D19 all pass; D5's differences are
explained; D20–D22 are done. Only then is a production plan prepared, as a separate approval.

---

## 7. Manual steps summary

Everything is done by you. I prepare files and review results you paste: snapshots, verification
output, notices, and never keys or personal data.
- **Create and configure dev:** C1–C10.
- **Production backup and read-only snapshot:** §4.1–4.3.
- **All SQL Editor runs:** D1–D19.
- **Local frontend and API tests:** D13, D15.
- **Restore rehearsal:** D21.
- **Later decisions:** the Netlify option (§3.3), the production schema drift (D5), and production Phase 2.

## 8. Risks and assumptions

| # | Risk or assumption | Mitigation |
|---|---|---|
| R1 | The project assumed to be dev was production (now corrected) | Marker schema plus a guard in every dev script; check the reference in the URL before each run |
| R2 | Free plan: no backups or point-in-time recovery for production | Manual backup (§4.1) before any production change; consider Pro before go-live |
| R3 | A CLI personal access token or link reaches **both** projects | Prefer the SQL Editor; if you use the CLI, run `supabase link` to dev only, check `supabase/.temp/project-ref`, and use `supabase db push --dry-run` first |
| R4 | Production schema differs from the repository (hint: `main` reads `profiles.full_name`) | D5 snapshot or schema diff before any production plan |
| R5 | Dev may run a newer Postgres than production | Record versions (C5); retest if they differ |
| R6 | Supabase defaults for new projects can change (exposed schemas, default grants, API key format) | D2, D6 and D7 record the real defaults; the verification query checks the result exactly |
| R7 | The built-in email service has low limits and may deliver only to team members | Space out the tests, or set up custom SMTP for dev (C9) |
| R8 | Production personal data in dev | Never restore production data into dev; the rehearsal goes into a local stack |
| R9 | Free dev project pauses after inactivity; 2-project limit | Restore it from the dashboard; for R-C you may have to pause dev |
| R10 | Local test results ≠ Supabase | §6 is the real proof; it is not claimed until done |
| R11 | `environment_snapshot.sql`, the marker and the guard are **syntax-checked only** (PostgreSQL parser); they haven't been run anywhere, under this stage's no-SQL rule | First real run is D1/D2 on the empty dev project, where a failure is harmless, before the snapshot is ever run on production |
| R12 | The backup script has been exercised only with a stand-in CLI (its guards and file checks), not against Supabase | First run on dev (after D3) as a practice run, then on production |
| R13 | Restoring a backup gives a project with new keys; sessions end | Expected; the R-C steps include the Netlify change, which needs approval |
