# 2. Technical Architecture Document

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2. This is documentation only: no setting was read or changed on Supabase, Netlify
> or GitHub while it was written.
>
> **Contents:**
> - Part A (§1–§8): architecture and operations.
> - Part B (§9): privacy and security of learner data (request item 8).
> - Part C (§10): safeguards for independent cloud accounts (revision item 6).

## 1. Architecture at a glance

```
 Learner's browser
   │  HTTPS
   ▼
 Netlify CDN ──── serves the static React app (HTML/JS/CSS built by Vite)
   │
   │  HTTPS, with the public "anon"/publishable key + the learner's login token (JWT)
   ▼
 Supabase (managed)
   ├── Auth (GoTrue): sign-up, email verification, sign-in, password reset
   ├── PostgREST API: every table and function call, checked by Row Level Security
   ├── Postgres 17: courses, lessons, progress, quizzes, certificates, admin allowlist
   └── Storage (proposed): course images, slide PDFs, downloads
   │
   ├── SMTP provider (proposed, e.g. Resend): verification and reset emails
   └── Video platform (proposed): lesson videos, embedded in lessons
```

**[Confirmed]** There is **no application server of our own**. The browser talks directly to
Supabase. All security rules run in the database (RLS policies and `SECURITY DEFINER` functions), not
in browser code. This is the standard Supabase pattern, and it keeps cost and maintenance low.

## 2. Components

| Layer | Technology | Status | Notes |
|---|---|---|---|
| Frontend | React 19, Vite 6, React Router 7, `@supabase/supabase-js` 2.x | **In place** [Confirmed] | `package.json`; Node 22 at build time (`netlify.toml`). There is no server-side rendering |
| Hosting | Netlify static hosting with SPA redirect | **In place** [Confirmed, `netlify.toml`; a site exists per your records] | Builds from GitHub. Environment variables hold only the public URL and anon key |
| Backend API | Supabase PostgREST (auto-generated) and Postgres functions | **In place** (platform). Phase 2 functions: **Before launch** | Phase 2 adds `submit_quiz`, `complete_lesson`, `issue_certificate_if_eligible`, `verify_certificate`, the admin functions and others |
| Database | Supabase Postgres 17 | **In place**: Development (`efvgqmkjscwwmosathan`, Stage C state) and Production (`mxnwudtbfzytphxkcsvv`, initial schema) [Confirmed by project records] | Phase 2 not applied. Stage D v3 is awaiting review |
| Authentication | Supabase Auth, email and password with verification | **In place** | Custom SMTP: **Before launch**. Admin MFA: **Enhancement** (strongly recommended) |
| File storage | Supabase Storage buckets | **Before launch**, only if files are hosted (no bucket is defined in the migrations) [Confirmed] | Needs its own RLS policies and its own backup (database backups do not contain the files) |
| Email | Custom SMTP (Resend, Brevo, Amazon SES or similar) | **Before launch** | The built-in Supabase sender is heavily rate-limited and meant for testing only (README §4) |
| Video | YouTube (unlisted/public), Vimeo, Cloudflare Stream or Bunny Stream | **Before launch** (decision D-07) | Not in Supabase, because of egress cost (`08` §5) |
| Source control | GitHub repository `claude-learning-enablement`, **public** | **In place** [Confirmed] | Everything committed is public. Secrets must never be committed (`.env` is git-ignored) |
| Domain | A custom domain, or `*.netlify.app` | Custom domain: **Enhancement** for the pilot, **Before launch** for the public launch | The name depends on the trademark decision (D-01) |

## 3. Data model

**[Confirmed]** From `supabase/migrations/`:
- **Initial schema** (8 tables):
  - `profiles`: display name, optional avatar URL;
  - `user_roles`;
  - `courses`, `modules`, `lessons`: Markdown content, estimated minutes, draft/published/archived
    status;
  - `lesson_progress`;
  - `quiz_attempts`;
  - `certificates`: unique code per learner and course.
- **Phase 2** adds:
  - `admin_allowlist` and `admin_role_events`: an audit trail of admin changes;
  - `quizzes`, `quiz_questions`, `quiz_options`;
  - `quiz_answer_keys`: never readable by learners.

**Gap [Confirmed]:** lessons hold only Markdown (`content_md`). Videos, slides and downloads can be
embedded as links in the Markdown. A typed media field, with an allowlist of video hosts, would be
safer. That is a decision for Phase 3 (D-08).

## 4. Server requirements: is dedicated infrastructure needed?

**Answer: No [Recommendation].** Dedicated or self-managed servers are **N/A now**.

| Question | Assessment |
|---|---|
| Does the app need its own server? | No. It is a static site plus a managed database/API. Server-side logic runs as Postgres functions inside Supabase |
| Is a VPS or dedicated server cheaper? | Not at this scale. A VPS (about USD 5–20 per month) would also need OS patching, a database, backups, TLS, an auth service and monitoring, all done by you. That is more risk and more hours for no gain below roughly 50,000 learners |
| When would it change? | Server-side AI features (an in-app tutor calling an AI API) would need a secret API key, which must never be in the browser. That would need a serverless function (Netlify Functions or Supabase Edge Functions), still not a dedicated server. Very large video libraries also need a video platform, not a server |
| Organisation-owned servers | **N/A now.** No organisational infrastructure is used [Stated] |

## 5. Hosting, domain, storage, bandwidth, scalability

| Item | Pilot (≤50 learners) | Public launch (≤5,000) | Growth (≤50,000) | Status |
|---|---|---|---|---|
| Static hosting | Netlify Free | Netlify Free or Personal | Netlify Pro | In place (Free assumed: [Assumption], plan not seen) |
| Database/Auth | Supabase Free is possible for a closed pilot, but projects pause after inactivity and have no downloadable backups [verify] | **Supabase Pro** (daily backups, no pausing) | Pro plus a larger compute add-on | Pro: **Before launch** |
| Database size | < 50 MB | < 500 MB | 1–4 GB | Pro includes 8 GB disk [indicative] |
| File storage | < 1 GB | 1–5 GB | 5–50 GB | Pro includes 100 GB [indicative] |
| Bandwidth: site and API | < 1 GB/month | 10–50 GB/month | 100–500 GB/month | Pro includes 250 GB egress [indicative] |
| Bandwidth: video | — | **Large**: see `08` §5 | **Very large** | On a video platform: **Before launch** |
| Emails | < 200/month | 1,000–5,000/month | 10,000–60,000/month | Custom SMTP: **Before launch** |
| Region | — | Supabase region: [Assumption: not verified]. A region close to India (Mumbai) gives the best latency. Changing region means creating a new project | — | Check in the dashboard: **Before launch** |

**Scalability [Recommendation]:**
- The static frontend scales on the CDN without effort.
- The database load per learner is small: a few reads per page, and one write per lesson or quiz.
- A Micro or Small compute instance should comfortably serve hundreds of concurrent learners.
- Watch the connection count and the slowest queries in the Supabase reports. Upgrade compute when
  CPU or memory stays above about 70%.

## 6. Backup, disaster recovery, monitoring, maintenance

| Item | Status | Detail |
|---|---|---|
| Platform backups | **Before launch** (Pro plan) | Supabase Pro: daily backups kept about 7 days [indicative; verify]. Point-in-time recovery is a paid add-on: **Enhancement** |
| Independent backups | Scripts **in place** [Confirmed: `scripts/supabase-backup.sh`, `scripts/supabase-restore-verify.sh`, tested locally only]. Scheduled use: **Before launch** | Weekly logical dump to an encrypted store that you own, separate from Supabase. Run from a personal or neutral environment, **not** the organisation-owned laptop (`07`) |
| Storage file backup | **Before launch**, if Storage is used | Database backups contain only file metadata. Files must be copied separately (risk H3 in the evidence) |
| Restore test | **Before launch** | Restore one backup into a scratch project or a local stack and verify it. The verification tooling exists |
| Disaster recovery targets [Recommendation] | **Before launch** (document) | Recovery point objective (RPO, maximum data loss) ≤ 24 h. Recovery time objective (RTO, time to restore) ≤ 48 h. Acceptable for a free learning site; state them in the runbook |
| Source and content recovery | **In place** for code (GitHub). **Before launch** for content | Keep the master copy of all lesson text, quizzes and the asset register in git or a backed-up drive, not only in the database |
| Uptime monitoring | **Before launch** | A free external monitor (for example UptimeRobot) on the home page and a lightweight API health check |
| Error tracking | **Enhancement** | Browser error tracking (for example the Sentry free tier). Scrub personal data from reports |
| Dependency updates | **Before launch** (process) | GitHub Dependabot alerts on. Monthly `npm audit`; update quarterly |
| Supabase/Netlify notices | **In place** (email to account owner) [Assumption] | Read platform deprecation and security emails |
| Maintenance effort [Assumption] | — | About 2–4 hours a month for operations, plus content review time |

## 7. Security architecture

| Control | Status | Detail |
|---|---|---|
| Encryption in transit | **In place** (platform) | HTTPS on Netlify and Supabase |
| Encryption at rest | **In place** (platform) [as stated by the vendors; verify their security documents] | Managed by Supabase |
| Passwords | **In place** | Hashed by Supabase Auth, never stored by the app. Set a minimum length of 10 or more in Auth settings: **Before launch** [Pending approval] |
| Email verification | **In place** | "Confirm email" kept on (README §4) |
| Row Level Security | **In place** on the initial 8 tables. Phase 2 hardening: **Before launch** | Learners see only their own progress, attempts and certificates. Only published content is visible. Answer keys are never visible to learners |
| Least privilege | **Before launch** (Stage D) | Exact grants for `anon`/`authenticated`. No default privileges for future objects. Ownership and `service_role` checks (v3) |
| Single administrator | **Before launch** (Phase 2) | Owner-controlled allowlist by user ID. Bootstrap and revoke only through controlled SQL. Every change is logged in `admin_role_events` |
| Admin MFA | **Enhancement**, strongly recommended | TOTP MFA for the admin account on Supabase Auth, plus MFA on the Supabase, Netlify and GitHub accounts themselves (§10) |
| Secrets | **In place** (policy) | Only public values (`VITE_` variables) are in the frontend. The service-role key and database password are never in the browser, never in git, never in chat |
| Security headers | **Before launch** | Content-Security-Policy, HSTS, X-Content-Type-Options, Referrer-Policy and frame-ancestors in `netlify.toml` (Phase 7) |
| Rate limiting and abuse | **In place** (Supabase Auth defaults). CAPTCHA on sign-up: **Enhancement** | Turn on Supabase's CAPTCHA integration if bot sign-ups appear |
| Audit logs | **In place**: Supabase Auth logs and platform logs (retention depends on plan). Admin-role audit table: Phase 2 | Content-change history: **Enhancement** (keep content in git) |
| Separate environments | **In place** | Development project with a marker and guard. Builders refuse the Production reference |
| Change control | **In place** (process) | Every database change is reviewed, hashed, approved, then run by you in the SQL Editor (Stages A–D) |
| Penetration or security review | **Before launch** (self-review with the checklist). Independent test: **Enhancement** | Two-learner and one-admin test (README security checklist) |

## 8. Technical dependencies and third-party services

| Service | Purpose | Account owner | Status | Lock-in / exit |
|---|---|---|---|---|
| GitHub | Code, history, CI alerts | Your personal account [Stated] | In place | Low: git is portable |
| Netlify | Static hosting, builds | Personal [Stated] | In place | Low: any static host works (Cloudflare Pages, Vercel, GitHub Pages) |
| Supabase | Database, Auth, API, (Storage) | Personal [Stated] | In place | Medium: Postgres is portable. Auth users can be exported. RLS policies are standard Postgres |
| SMTP provider | Auth emails | — | Before launch | Low |
| Video platform | Lesson video | — | Before launch | Low to medium (re-upload videos) |
| Domain registrar and DNS | Custom domain | — | Before launch (public) | Low |
| npm packages | React, Router, supabase-js, Vite | — | In place | Low; keep the lockfile committed (it is) |
| AI tools for content (Claude, image, voice tools) | Content production only; **not** part of the running site | Personal subscriptions [Stated] | In place, as used | Content is kept in your own files |

---

# Part B. Privacy and security of learner data (request item 8)

> **Not legal advice.** Indian law references are as understood at drafting. The Digital Personal
> Data Protection Act 2023 (DPDP Act) and the DPDP Rules 2025 come into force in phases. **Confirm
> with a qualified adviser which obligations apply on your launch date** (Legal review).

## 9.1 What personal data the hub processes

| Data | Where | Why | Needed? [Recommendation] |
|---|---|---|---|
| Email address | Supabase Auth (`auth.users`) | Login, verification, password reset, certificate delivery | Yes |
| Password | Supabase Auth, **hash only** | Login | Yes (never visible to the admin) |
| Display name | `profiles.display_name` | Greeting; name on the certificate | Yes (a name of the learner's choice) |
| Avatar URL | `profiles.avatar_url` | Profile picture | **No.** Leave unused at launch (data minimisation) |
| Lesson progress, timestamps | `lesson_progress` | Progress and certificates | Yes |
| Quiz attempts, answers, scores | `quiz_attempts` | Scoring, attempt limits, certificates | Yes. Keep answers only as long as needed (§9.4) |
| Certificates | `certificates` | Proof of completion; public verification shows **only** the name, course and date | Yes |
| Login metadata: IP address, user agent, timestamps | Supabase Auth and platform logs | Security, abuse prevention | Platform default. Disclose it in the privacy notice |
| Website access logs | Netlify | Delivery, security | Platform default. Disclose it |
| Analytics and cookies | — | — | **None at launch** [Recommendation]. Supabase stores the session in browser local storage, which is strictly necessary. Disclose it |

**Not collected [Recommendation]:**
- phone number, address, date of birth, gender;
- employer, government ID;
- payment data;
- any sensitive personal data.

The age requirement is a confirmation tick ("I am 18 or older"), not a date of birth.

## 9.2 Protection measures

| Measure | Status |
|---|---|
| Learners can read and change only their own rows (RLS) | In place (initial schema); tightened by Phase 2 (Before launch) |
| Scoring and completion only through server-side functions, so learners cannot fake progress or scores | Before launch (Phase 2) |
| Admin sees learner data only through `admin_list_learners`, restricted to the one designated admin | Before launch (Phase 2) |
| No personal data in git, in screenshots in the repo, or in AI prompts (`04` §1) | In place (policy). Keep it |
| Certificate verification exposes no email address | Before launch (verify in the Phase 3–5 build) |
| Backups encrypted and stored in an account you control | Before launch |

## 9.3 Privacy notice and consent (Before launch)

A plain-language privacy notice, linked at sign-up and in the footer, stating:
1. who runs the hub: you as an individual, with a contact email;
2. what data is collected (§9.1) and why;
3. that the processors are Supabase, Netlify, the SMTP provider and the video platform (if embedded
   video sets cookies), and where they process data (outside India for most vendors);
4. how long data is kept (§9.4);
5. the learner's rights (access, correction, erasure, grievance) and how to use them;
6. that the hub is for adults (18+);
7. that it is **independent and not affiliated with Anthropic or any employer** (see `06` §3).

Consent is given at sign-up with an unticked checkbox, and the version of the notice accepted is
recorded (**Enhancement**: a `consent_version` field).

**DPDP considerations (Legal review):**
- notice and consent, in clear language;
- purpose limitation;
- reasonable security safeguards;
- breach notification to the Data Protection Board and to affected people;
- erasure when the purpose ends;
- a grievance contact;
- verifiable parental consent for anyone under 18. This is why the hub is restricted to adults;
- cross-border transfer is allowed except to countries the government restricts. Check the
  notified list.

## 9.4 Retention and deletion [Recommendation; Before launch]

| Data | Retention |
|---|---|
| Unverified accounts | Delete after 30 days |
| Active accounts | While the account exists |
| Inactive accounts | After 24 months with no sign-in: email a warning, then delete after 30 days |
| Quiz answer details (`answers`) | 12 months, then keep only the score and pass/fail |
| Certificates | Keep while the account exists, so that verification keeps working. On deletion, the certificate is revoked and no longer verifies (decision D-10) |
| Backups | Rolling: platform about 7 days; own backups 30–90 days |
| Deletion on request | Within 30 days. Deleting the Auth user cascades to profile, progress, attempts and certificates [Confirmed: `on delete cascade`]. Backups age out naturally; disclose that |

## 9.5 Access control summary

| Who | Access |
|---|---|
| Visitor | Published course data only |
| Learner | Their own data, and published content |
| Admin (one person) | Content management; learner list through the controlled function. No direct table access from the browser |
| You as the cloud account owner | Full platform access. Protected by MFA and strong unique passwords (§10) |
| Vendors | As processors, under their terms and their data processing agreements (accept them in the account settings where offered) |

## 9.6 Incident response (Before launch: one-page runbook)

1. **Detect:** monitoring alert, vendor email or learner report.
2. **Contain:**
   - rotate the affected keys and passwords;
   - revoke sessions;
   - put the site in maintenance mode if needed.
3. **Assess:** what data was affected, and how many people.
4. **Notify (Legal review):**
   - DPDP: the Data Protection Board and affected users, within the time limits in the Rules;
   - CERT-In: the 2022 directions require reporting certain incidents within 6 hours. Whether they
     apply to an individual's hobby site needs Legal review.
5. **Recover:** from backups (§6).
6. **Learn:** record the incident in the risk register.

## 9.7 Applicable Indian considerations (all: Legal review)

| Law or guidance | Relevance |
|---|---|
| DPDP Act 2023 and DPDP Rules 2025 | The main data-protection law. Check which provisions have commenced by your launch date |
| IT Act 2000 §43A and the SPDI Rules 2011 | Older regime on sensitive personal data. Being replaced as the DPDP Act commences. The hub collects no "sensitive" data under those rules |
| CERT-In directions (April 2022) | Incident reporting and log retention for certain service providers. Applicability to an individual is unclear |
| Consumer Protection (E-Commerce) Rules | Only if courses are sold. **N/A now** |
| Copyright Act 1957, Trade Marks Act 1999 | See `06` |

---

# Part C. Safeguards for independent cloud accounts and data (revision item 6)

| # | Safeguard | Status |
|---|---|---|
| S1 | Every project account (GitHub, Netlify, Supabase, SMTP, domain, AI tools) is registered with a **personal** email, never an official one [Stated] | In place (keep) |
| S2 | MFA on every account, using an authenticator app or a security key. SMS is not recommended | Before launch [Pending: please confirm] |
| S3 | Unique, long passwords kept in a personal password manager | Before launch (confirm) |
| S4 | Recovery codes stored offline, plus a recovery email you control long term | Before launch |
| S5 | Secrets (service-role key, database password, SMTP key) only in vendor dashboards and the password manager. Never in git, chat, screenshots, AI prompts or organisational tools | In place (policy) |
| S6 | Separate Development and Production projects. Production is changed only through reviewed, approved files | In place |
| S7 | Budget alerts and spend caps (Supabase's spend cap on, Netlify usage notifications) | Before launch |
| S8 | GitHub: Dependabot alerts on; secret scanning and push protection on (available for public repositories); branch protection on `main` | Before launch |
| S9 | Keep the repository free of personal data and organisational references. Review before each push, because the repository is **public** | In place (keep) |
| S10 | Personal ownership: the billing card and account holder are you, not an organisation | Before launch (confirm) |
| S11 | Continuity: written instructions so that a trusted person can keep the site running or take it down if you cannot. Never share passwords; use the vendors' team or member features | Enhancement |
| S12 | Do not store project credentials, backups or exports on the organisation-owned laptop. Use a personal device or the vendors' consoles | Before launch (see `07`) |
| S13 | Review active sessions and OAuth app grants on GitHub, Netlify and Supabase every quarter | Enhancement |
| S14 | Lessons must not ask learners to paste personal or confidential data into AI tools (`03`, `04`) | Before launch (content rule) |
