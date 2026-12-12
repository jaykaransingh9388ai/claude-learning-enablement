# 1. Detailed Project Blueprint

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2. This is documentation only.

## 1. Vision, objectives and expected outcomes

**Vision [Recommendation]**

An independent, free-to-use web academy that teaches people to use AI assistants, Claude in
particular, **safely, effectively and responsibly**. Lessons are short and practical, followed by
hands-on exercises, checked quizzes and a verifiable completion certificate.

**Objectives**

| # | Objective | Measure of success [Recommendation] |
|---|---|---|
| O1 | Teach fundamentals and good practice in prompting and AI-assisted work | At least 70% of pilot learners pass the course quiz on their first or second attempt |
| O2 | Provide hands-on, safe practice | Every lesson has at least one exercise that uses no personal or confidential data |
| O3 | Prove learning with a verifiable certificate | Each certificate code checks against the public verification page |
| O4 | Run as a secure, low-cost independent project | Security checklist passed before launch; infrastructure about USD 26–55 per month up to 500 learners (`08`) |
| O5 | Respect copyright, privacy and trademarks | Every asset in the register has a licence record; privacy notice published before launch |
| O6 | Personal learning and portfolio value for the creator | Documented architecture, security reviews and a working product |

**Expected outcomes**

| When | Outcome |
|---|---|
| Pilot | 10–50 invited learners complete one course. Their feedback shapes the rest |
| Public launch | Four courses, self-service registration, certificates |
| Long term | A maintained catalogue updated as AI tools change, run by one owner with an occasional reviewer |

## 2. Target users and roles

| Role | Who | What they can do | Status |
|---|---|---|---|
| Visitor | Anyone on the internet | See the home page, the catalogue and course previews | **[Confirmed]** In place (preview data) |
| Learner | A registered adult with a verified email | Take lessons, track progress, attempt quizzes, receive and share certificates | **[Confirmed]** Partly: registration, sign-in and dashboard exist; lessons, quizzes and certificates not built |
| Administrator | **Exactly one** person (you), designated by Supabase user ID through an owner-controlled allowlist | Manage content, see learner progress, bootstrap or revoke the admin | **[Confirmed]** Designed and tested locally in the Phase 2 migration; **not applied**; admin console is a placeholder |
| Content reviewer | A trusted second person who checks content accuracy | Reviews drafts outside the app (shared documents) | **[Recommendation]** No in-app role needed now |
| Certificate verifier | An employer or anyone shown a certificate | Enter a certificate code to confirm it is genuine | **[Confirmed]** The `verify_certificate` function exists in the Phase 2 design; the page is not built |

**Target audience [Assumption]:**
- adults (18+) in India and elsewhere;
- beginner to intermediate AI users: students, professionals and small-business owners;
- English first.

Minors are excluded at launch because of India's DPDP Act parental-consent rules (`02` §9).

## 3. Key features

| Feature | Description | Status |
|---|---|---|
| Public site and catalogue | Home, catalogue, course preview pages | In place (static preview data, `src/data/courses.js`) |
| Registration with email verification | Sign up, check-inbox screen, resend link, expired-link handling | In place |
| Sign-in and password recovery | Friendly errors; reset-link flow | In place |
| Protected learner dashboard | Signed-in learners only | In place (placeholder content) |
| Admin-only page | Visible only to the admin in the interface; data protected by database row-level security (RLS) | In place (placeholder) |
| Course → module → lesson structure | Database tables with draft/published status | Database designed (initial schema, applied in Production per records). Player: Before launch |
| Lesson player (Markdown, embedded video, slides, downloads) | Reads published lessons | Before launch |
| Progress tracking | Start/complete lesson through checked functions | Designed (Phase 2, `start_lesson` / `complete_lesson`). Before launch |
| Quizzes with server-side scoring | Answer keys hidden from learners; pass mark; attempt limits | Designed (Phase 2, `submit_quiz`). Before launch |
| Certificates with public verification | Issued automatically when eligible; code checkable | Designed (Phase 2). Before launch |
| Admin console | Content editing, publish/unpublish, learner list | Before launch (minimum: publish workflow) |
| Practical exercises | Guided tasks done in the learner's own AI tool; self-check rubric | Before launch (content), app support via lesson content |
| Notifications | Verification and reset emails through custom SMTP | Before launch (custom SMTP not configured) |
| Learner feedback per lesson | Thumbs up/down and a comment | Enhancement |
| Discussion or community | Forum or comments | N/A now (moderation burden) |
| In-app AI tutor (chat) | AI assistant inside the site | N/A now (cost, API key handling, safety review). Revisit later |
| Payments | Paid courses | N/A now |
| Organisational SSO, branding, internal deployment | — | N/A now (outside scope by your decision) |

## 4. Learner journey

1. **Discover:** the visitor opens the home page and browses the catalogue and course previews.
   **In place.**
2. **Register:** they give an email, a password and a display name. They accept the terms and the
   privacy notice (**Before launch**), and confirm they are 18 or over (**Before launch**). A
   verification email follows. **In place**, but it uses the built-in sender until custom SMTP is
   configured.
3. **Verify and sign in:** the email link leads to `/auth/callback`, then to the dashboard.
   **In place.**
4. **Learn:** choose a course, then module, then lesson. Read, watch and do the exercise. The lesson
   is marked complete. **Before launch.**
5. **Assess:** take the quiz. It is scored on the server, and the learner sees the score and which
   answers were right. Retry up to the limit. **Before launch.**
6. **Certify:** when every required lesson is complete and the course quiz is passed, a certificate
   with a unique code is issued. The learner downloads or shares it. **Before launch.**
7. **Verify:** a third party enters the code on the public verification page. **Before launch.**
8. **Manage their data:** update the display name and reset the password (**In place**). Request a
   data export or account deletion (**Before launch**, possibly by email request at first).

## 5. Administrator journey

1. **Become admin (one time):**
   - a controlled, reviewed procedure: the Phase 2 bootstrap, run by you in the SQL Editor after
     approval;
   - the admin is fixed by Supabase user ID, never by email or by the browser;
   - **[Pending approval]**: this follows Stage D on Development, then Production.
2. **Create content:** draft lessons outside the app (`03` §3). Review, then enter them in the admin
   console as **draft**. **Before launch:** the console. Until then, content can be loaded with
   reviewed SQL seed files.
3. **Review and publish:** preview the draft, then publish. Only published content is visible to
   learners; RLS enforces this. **Designed.**
4. **Monitor:** see learner counts, progress and quiz pass rates through the `admin_list_learners`
   function (Phase 2) or console reports. **Before launch:** the minimum view.
5. **Maintain:**
   - review content quarterly, because AI products change often;
   - fix reported errors;
   - rotate credentials;
   - check backups;
   - apply dependency updates.
6. **Respond:** handle learner requests (access, correction, deletion) and incidents
   (`02` §9.6).

## 6. Current implementation status versus proposed features

| Layer | Built **[Confirmed]** | Proposed / still to build |
|---|---|---|
| Frontend (React 19, Vite 6, React Router 7) | 13 pages: home, catalogue, course preview, sign-up, sign-in, check-email, auth callback, forgot/reset password, dashboard, admin placeholder, not-found | Lesson player, quiz UI, progress views, certificate page and verification, admin console, terms/privacy pages, cookie and consent notices |
| Authentication (Supabase Auth) | Email and password, email verification, password reset | Custom SMTP; optional multi-factor authentication for the admin (Enhancement, strongly recommended) |
| Database (Supabase Postgres 17) | Initial schema: 8 tables with RLS and 19 policies. **Applied in Production** per the project records; recreated on Development through Stage C | Phase 2 hardening (14 tables, 22 functions, single admin, server-side quiz scoring), **written and tested locally, not applied anywhere**. Stage D v3 package is awaiting review |
| Hosting (Netlify) | Build configuration (`netlify.toml`), single-page-app redirect. A Netlify site exists per your records | Security headers (CSP, HSTS and others), custom domain, production environment checklist |
| Development environment | Separate Supabase Development project (`efvgqmkjscwwmosathan`) with a marker and guard; Production untouched since | Stage D on Development; later a promotion procedure to Production |
| Operations | Backup and restore-verification scripts, tested locally only | Scheduled off-platform backups, uptime monitoring, error tracking, incident runbook |
| Content | 4 preview course titles and descriptions | All lessons, exercises, quizzes, media (`03`) |

**Overall [Assumption]:** about 30% of the application and less than 5% of the content are
complete.

## 7. Scope boundaries

| Item | Classification |
|---|---|
| Independent learning platform on independent accounts | In scope |
| Organisational integration (SSO, HR or learning systems) | N/A now |
| Organisational branding, logos, names | N/A now (must not be used) |
| Internal or confidential organisational data, in content or in examples | N/A now (must not be used; examples use invented data) |
| Official or internal deployment for an organisation | N/A now |
| Selling courses or advertising | N/A now. Monetisation would change the legal, tax and licensing analysis (`06`) |

## 8. Pending approvals and decisions (summary)

The full list is in `10_RISK_REGISTER_DECISION_LOG.md` §2.

| Decision | Owner |
|---|---|
| Final public name and whether "Claude" can be used (trademark) | You, with legal advice |
| Employer policy and contract check for the organisation-owned laptop and outside activity | You, with your manager / HR / Legal as your terms require |
| Stage D: D-OPT-1, D-OPT-2, local rehearsal approval | You |
| Hosting plan upgrade (Supabase Pro) before launch | You |
| Privacy notice and terms of use text | You, with legal review recommended |
