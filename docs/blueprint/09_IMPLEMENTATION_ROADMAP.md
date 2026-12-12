# 9. Implementation Roadmap

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
> - Timelines are **indicative [Assumption]**: one person working about **8–10 hours a week** in
>   personal time, with AI assistance.
> - Phases can overlap where their dependencies allow. Every approval gate is yours unless another
>   role is named. No phase starts without its gate.

## Roles

| Role | Who [Assumption] |
|---|---|
| Owner / product lead / administrator | You |
| Developer | You, with AI coding assistance (all changes reviewed and approved by you) |
| Content author | You |
| Content reviewer | A trusted second person (optional for the pilot) |
| Independent reviewer | Your independent (ChatGPT-based) reviewers, as used so far; a human security reviewer is an Enhancement |
| Legal adviser | External, for L-01 and L-02 (`06` §6) |
| Pilot learners | 10–50 invited adults |

## Phase overview

| # | Phase | Indicative duration | Status |
|---|---|---|---|
| 0 | Requirements and approvals | 2–4 weeks (in parallel with phase 1) | **Partly done**: this blueprint |
| 1 | Technical validation (finish the database hardening) | 3–6 weeks | **In progress**: Stages A–C done; Stage D awaiting review |
| 2 | Content development (pilot courses) | 8–12 weeks (overlaps 3) | Not started |
| 3 | Application development | 10–16 weeks | About 30% (Phase 1 app) |
| 4 | Testing and security review | 3–4 weeks | Not started |
| 5 | Pilot launch | 4–6 weeks | Not started |
| 6 | Public launch | 2–4 weeks | Not started |
| 7 | Ongoing support and enhancement | Continuous | — |

**Indicative total to the public launch: about 6–9 months.**

## Phase 0: Requirements and approvals

| | |
|---|---|
| **Deliverables** | This blueprint, reviewed. Decisions D-01 (name), D-02 (employment/laptop), D-07 (video host), D-11 (licences). Written answers to `07` §3 if the organisation laptop is used. Legal advice on L-01 and L-02. Privacy notice and terms (drafts) |
| **Dependencies** | None |
| **Responsible** | You. Legal adviser. Your employer's functions only where your policies require |
| **Approval gate G0** | Name decided; employment/IP question answered; device decision taken (personal device preferred); scope confirmed as independent |

## Phase 1: Technical validation

| | |
|---|---|
| **Deliverables** | Stage D: review the v3 package; decide D-OPT-1 and D-OPT-2; run the local rehearsal (both images); review its results; then Stage D on Development (D2) and its checks. Close the Stage C evidence (G1–G4). Promotion plan for Production (Phase 2 hardening on Production, with backup first) |
| **Dependencies** | G0 is not strictly needed for Development work, but should precede any Production change |
| **Responsible** | You (approval and execution in the SQL Editor). Claude Code (preparation). Independent reviewers |
| **Approval gates** | Each stage separately, as so far: local rehearsal → D0/D0r → D2 on Development → Production promotion. **Production only after a separate approval and a fresh backup** |

## Phase 2: Content development (pilot: Course 1 and Course 2)

| | |
|---|---|
| **Deliverables** | About 19 lessons with exercises; lesson and course quizzes; 2–4 videos; module slide decks; asset register entries with licence evidence; the certificate template; the About page and disclaimers |
| **Dependencies** | D-01 (the name appears in content and certificates); content rules (`03` §4); AI tool terms checked (`05` §2) |
| **Responsible** | You (author). Content reviewer (optional) |
| **Approval gate G2** | Every pilot lesson has passed fact check, P-11 review and the compliance checklist (`06` §4) |

## Phase 3: Application development

| Step (`IMPLEMENTATION_STATUS.md` phases 3–7) | Deliverable | Indicative |
|---|---|---|
| 3a Lessons in the database, lesson player, seed loader | Learners can read published lessons (Markdown, embedded video from the approved host) | 3–4 weeks |
| 3b Quizzes and progress (Phase 2 functions) | Quiz UI, server-side scoring, progress display | 3–4 weeks |
| 3c Certificates and verification | Certificate page or PDF; public verification page (no email shown) | 2–3 weeks |
| 3d Admin console (minimum) | Create, edit, preview and publish content; learner progress overview | 3–4 weeks |
| 3e Legal pages and account features | Privacy notice, terms, 18+ confirmation, data-request route, footer disclaimer | 1–2 weeks |
| 3f Production hardening | Security headers, custom SMTP, Supabase Pro, spend cap, monitoring, scheduled backups | 1–2 weeks |

| | |
|---|---|
| **Dependencies** | Phase 1 complete on Development (the Phase 2 schema). Decision D-08 (media fields) |
| **Responsible** | You, with AI coding assistance; independent review of database changes |
| **Approval gate G3** | Feature-complete on a Development or preview deployment; no change to Production without the Phase 1 promotion |

## Phase 4: Testing and security review

| | |
|---|---|
| **Deliverables** | Test plan and results. Two learners and one admin end-to-end (README security checklist). RLS tests (the Phase 2 suite, 97 checks, plus the Stage D role tests). Accessibility check. Mobile check. Backup restore test. Self security review against `02` §7. Dependency audit. Privacy-notice review |
| **Dependencies** | Phase 3 |
| **Responsible** | You. Independent reviewers. Optional external tester |
| **Approval gate G4** | No open high-severity issue; restore test passed; Production changes approved and applied |

## Phase 5: Pilot launch (closed, 10–50 invited adults)

| | |
|---|---|
| **Deliverables** | Invitation email; feedback form; incident runbook ready; weekly monitoring; pilot report (completion rate, quiz pass rates, issues, costs) |
| **Dependencies** | G4; S1 infrastructure live (`08`) |
| **Responsible** | You |
| **Approval gate G5** | Pilot report reviewed; fixes made; go/no-go for the public launch |

## Phase 6: Public launch

| | |
|---|---|
| **Deliverables** | Open registration; custom domain; announcement (personal channels only, no organisational channels); final legal pages; complaint/takedown contact |
| **Dependencies** | G5; L-01 resolved; D-01 applied everywhere |
| **Responsible** | You |
| **Approval gate G6** | Launch checklist complete (all "Before launch" items in documents 02, 05, 06, 07 and 08 closed) |

## Phase 7: Ongoing support and enhancement

| | |
|---|---|
| **Deliverables** | Maintenance tasks (`08` §7); quarterly content review; Courses 3 and 4; enhancements (MFA, learner feedback, Hindi edition, error tracking) |
| **Responsible** | You |
| **Gates** | Each database change follows the reviewed, approved stage process. New courses pass G2 |

## Critical path

```
G0 (name + employment check) ──────────────┐
Phase 1 (Stage D → Production) ──► Phase 3 ─┼──► Phase 4 ──► G4 ──► Pilot ──► G5 ──► Public launch
Phase 2 (content) ─────────────────────────┘
```

The longest items are **content creation** and the **application build**. The highest-risk
dependencies are **L-01 (trademark)** and **L-02 (employment/IP)**: resolve them early, because a
name change late in the plan affects the content, certificates, domain and assets.
