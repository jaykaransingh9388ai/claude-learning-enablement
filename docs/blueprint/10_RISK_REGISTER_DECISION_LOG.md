# 10. Risk Register and Decision Log

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
> - This register covers **project-level** risks.
> - The database-level risks (F1–F17) stay in `supabase/review/STAGE_C_RISK_REGISTER.md` and are
>   referenced here, not repeated.
> - Likelihood and impact: H, M or L.

## 1. Risk register

| ID | Risk | L | I | Mitigation | Owner | Classification |
|---|---|---|---|---|---|---|
| R-01 | **Trademark:** the name "Claude Learning Hub", a "claude" domain or vendor branding suggests affiliation with Anthropic → complaint, takedown, forced rename | M | H | Decide D-01 early (neutral name recommended); footer disclaimer; no vendor logos; legal review L-01 | You | **Before launch** |
| R-02 | **Employer IP or policy claim**, from use of an organisation-owned laptop or outside-activity rules | M | H | Check the contract and policies; get written answers (`07` §3); move to a personal device; no organisational data, names or time | You | **Before launch** |
| R-03 | **Personal secrets exposed** on a monitored or managed company device (passwords, service-role key, backups) | M | H | Browser-only use, no local secrets, separate profile, or a personal device (`07` §4); MFA everywhere | You | **Before launch** |
| R-04 | **Copyright infringement** in assets (stock, music, templates, AI images reproducing protected material) | M | M | Asset register with saved licence evidence; prefer original assets; no music at launch; P-07 rules | You | **Before launch** |
| R-05 | **Concept video and presentation** contain unlicensed elements (not reviewed here) | M | M | Audit them against `05` before any public use | You | **Before launch** |
| R-06 | **Inaccurate or outdated lessons:** AI products change fast; AI drafts can be wrong | H | M | Fact check with "last checked" dates; quarterly review; learner error reports; avoid prices and limits in lessons | You | Before launch (process) |
| R-07 | **Personal data breach** (misconfigured RLS, leaked key, compromised account) | L–M | H | Phase 2 hardening and Stage D checks; RLS tests; MFA; no keys in git; incident runbook | You | **Before launch** |
| R-08 | **DPDP non-compliance** (notice, consent, erasure, breach notice, minors) | M | M | Privacy notice; adults only; data minimisation; retention rules; legal review L-05 | You | **Before launch** |
| R-09 | **Supabase Free pausing / no downloadable backups** causing downtime or data loss | M (on Free) | M | Supabase Pro for Production; own weekly backups; restore test | You | **Before launch** |
| R-10 | **Email deliverability / rate limits** block sign-ups or password resets | H (built-in sender) | M | Custom SMTP with a verified domain (SPF, DKIM, DMARC) | You | **Before launch** |
| R-11 | **Cost overrun**, especially video egress or usage spikes | L–M | M | Video on a video platform; spend cap; usage alerts; review at 100, 500 and 2,000 learners | You | Before launch |
| R-12 | **Single maintainer** (bus factor 1): illness or time pressure stops updates or responses | H | M | Documented runbooks; continuity note; keep the scope small; pause registrations if needed | You | Enhancement |
| R-13 | **Public repository** reveals sensitive details (identifiers, notes, future personal data) | M | M | Review before each push; no secrets or personal data; GitHub secret scanning and push protection; consider a private repository for operations notes | You | Before launch |
| R-14 | **Vendor terms or prices change** (AI tools, Netlify credits, Supabase quotas) | M | L–M | Save dated terms; re-check every 6 months; portable design (Postgres, static site) | You | Enhancement |
| R-15 | **Learners paste confidential or personal data into AI tools** while doing exercises | M | M | Exercises use invented data; safety notes in every exercise; responsible-use lesson in Course 1 | You | Before launch (content) |
| R-16 | **Certificate misuse or misrepresentation** (implied accreditation; forged certificates) | L | M | Clear "completion" wording; public verification by code; revocation on account deletion | You | Before launch |
| R-17 | **Admin account takeover** gives control of content and learner list | L | H | Single designated admin (Phase 2); MFA (Enhancement, strongly recommended); audit table | You | Before launch / Enhancement |
| R-18 | **Database-level risks F1–F17** (Stage C/D reviews) | — | — | As in `STAGE_C_RISK_REGISTER.md`; Stage D v3 pending review | You | In progress |
| R-19 | **Scope creep** (AI tutor, community, payments, organisational rollout) delays the launch | M | M | Keep these N/A now; revisit after the pilot | You | In place (decision) |
| R-20 | **Assumptions in this blueprint prove wrong** (prices, effort, laws) | M | M | Labels on every statement; re-validate at each gate | You | Ongoing |

## 2. Decision log

### 2.1 Decisions already taken [Confirmed in project records]

| ID | Decision | Date / reference |
|---|---|---|
| DL-01 | Stack: React/Vite frontend on Netlify; Supabase for database, Auth and API; no own server | Phase 1 (repository) |
| DL-02 | Security is enforced in the database (RLS), never in React code; only public keys in the frontend | README; Phase 1 |
| DL-03 | Exactly one administrator, designated by Supabase user ID through an owner-controlled allowlist | Phase 2 design (`supabase/PHASE2_REVIEW.md`) |
| DL-04 | A separate Development project (`efvgqmkjscwwmosathan`) with a marker and guard. Production is never touched without separate approval | Stages A–B |
| DL-05 | Every hosted step is reviewed, hashed, separately approved and run manually by you | Stages A–D |
| DL-06 | Stage C: PASS WITH OBSERVATIONS; G1–G4 evidence kept pending until copied and reconciled; no hosted C3 re-run | Your Stage D v3 instruction |
| DL-07 | ACL-1 to ACL-3: YES (service_role checks, ownership checks, clearer notices) | Your Stage D v2.1 review; implemented in v3 (`7b54dc0`) |
| DL-08 | Project scope: **independent**. No organisational database, email, network, data, time, integration, branding or official deployment | Your clarification, 2026-12-12 [Stated] |

### 2.2 Decisions pending

| ID | Decision | Options | Recommendation | Needed by |
|---|---|---|---|---|
| D-01 | Public name and branding | (a) neutral name; (b) keep "Claude…" with permission; (c) keep it with a disclaimer only | **(a)** | G0 |
| D-02 | Device used for project work | Personal device / organisation laptop with written approvals | **Personal device** | G0 |
| D-03 | D-OPT-1 (role-wide: no PUBLIC EXECUTE on future functions) | Yes / No | Yes (see the Stage D documents) | Stage D |
| D-04 | D-OPT-2 (pin the `set_updated_at` search_path) | Yes / No | Yes (low value) | Stage D |
| D-05 | Approve the Stage D local rehearsal | — | After review of v3 | Phase 1 |
| D-06 | Supabase Pro for Production | Now / at the pilot / never | **At the pilot** (S1) | G4 |
| D-07 | Video hosting | YouTube / Vimeo / paid streaming / Supabase Storage | **YouTube or Vimeo for the pilot**; never Supabase Storage for video | Phase 2 |
| D-08 | Lesson media model | Links inside Markdown / typed media fields with a host allowlist | Typed fields (safer) | Phase 3 |
| D-09 | SMTP provider | Resend / Brevo / SES | Resend free tier to start | Phase 3f |
| D-10 | Certificates after account deletion | Revoke / keep a minimal verification record | Revoke (data minimisation); disclose in the privacy notice | Phase 3c |
| D-11 | Code and content licences | All rights reserved / open source for code and CC for content | Your choice; record it | G0 |
| D-12 | Audience age | 18+ only / include minors | **18+ only** | G0 |
| D-13 | Admin MFA | Now / later | Before the public launch | Phase 3f |
| D-14 | AI tools for images and voice | Specific tools and plans | After the `05` §2 checklist | Phase 2 |
