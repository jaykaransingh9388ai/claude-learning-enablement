# Claude Learning Hub: Feasibility, Compliance and Project Blueprint

> **Version 1.0, 2026-12-12. Documentation and feasibility review only.**
> - Nothing was executed, installed, deployed or connected while preparing these documents.
> - No Supabase project (Development or Production) and no Netlify site was contacted.
> - No organisational system, account or information was used.
> - **This is not legal advice.** The copyright, privacy and compliance sections are checklists for
>   review. They are not a legal clearance.

## 1. The documents

| # | Deliverable | File |
|---|---|---|
| 1 | Detailed Project Blueprint (vision, users, journeys, status, scope) | `01_PROJECT_BLUEPRINT.md` |
| 2 | Technical Architecture Document. Includes **Privacy and Security** (request item 8) and **safeguards for independent cloud accounts** (revision item 6) | `02_TECHNICAL_ARCHITECTURE.md` |
| 3 | Content and Course Catalogue | `03_CONTENT_CATALOGUE.md` |
| 4 | Prompt Library | `04_PROMPT_LIBRARY.md` |
| 5 | Image, Video and Asset Register | `05_ASSET_REGISTER.md` |
| 6 | Copyright and Compliance Checklist, including the licensing audit (revision item 5) | `06_COPYRIGHT_COMPLIANCE_CHECKLIST.md` |
| 7 | IT Approval Checklist: organisation-owned laptop and independent infrastructure | `07_IT_APPROVAL_CHECKLIST.md` |
| 8 | Infrastructure and Cost Estimate, for independent hosting | `08_INFRASTRUCTURE_COST_ESTIMATE.md` |
| 9 | Implementation Roadmap | `09_IMPLEMENTATION_ROADMAP.md` |
| 10 | Risk Register and Decision Log | `10_RISK_REGISTER_DECISION_LOG.md` |

## 2. Labels used in every document

**Nature of a statement**

| Label | Meaning |
|---|---|
| **[Confirmed]** | Verified in this repository (code, schema, configuration or recorded evidence), or stated by you in writing in this project |
| **[Stated]** | Stated by you, but not verifiable from the repository. Example: "no working hours are used" |
| **[Assumption]** | Assumed so that planning can continue. It must be confirmed before it is relied on |
| **[Recommendation]** | The author's recommendation. It is not a decision |
| **[Pending approval]** | Needs a named person's or function's decision |

**Status of an item** (the classification you requested)

| Status | Meaning |
|---|---|
| **In place** | Already in place |
| **Before launch** | Required before launch. A launch means any use by people other than you, including a pilot |
| **Enhancement** | Recommended enhancement, not a launch blocker |
| **N/A now** | Not applicable at present. This includes everything you placed out of scope: organisational integration, branding, internal data and official deployment |

## 3. Scope of this review (your revision, applied throughout)

- **[Stated]** The Claude Learning Hub is an **independent** AI learning and experimentation
  initiative. It does not use any official organisational database, official email ID,
  organisational network, internal business data or working hours. Its tools, cloud platforms and
  materials are accessed independently, and its data is kept in cloud-based tools.
- **[Stated]** Development **may involve an organisation-owned laptop**. That is the only remaining
  point of contact with an organisation. `07_IT_APPROVAL_CHECKLIST.md` covers it.
- **Out of scope (N/A now):**
  - organisational integration (SSO, HR or learning systems);
  - organisational branding;
  - internal or confidential data;
  - official or internal deployment;
  - organisational funding.

## 4. Sources

- **This repository** (branch `claude/beautiful-hypatia-d5zt76`): application code (`src/`),
  database migrations (`supabase/migrations/`), Netlify configuration (`netlify.toml`),
  implementation status (`IMPLEMENTATION_STATUS.md`), and the Development and Stage A–D evidence
  and reviews (`supabase/`).
- **Not seen:** the concept video and the presentation you mention. They are not in the repository
  or in this session. Where your concept may differ from what is described here, the repository is
  the basis. Please flag any difference.
- **Vendor prices:** taken from the public pricing pages of Supabase, Netlify and Resend, as found
  by web search in December 2026 (sources in `08_INFRASTRUCTURE_COST_ESTIMATE.md` §9). The search
  results disagreed on some figures, and prices change. Every price is **indicative** and must be
  checked on the vendor's page before any purchase.
- **Laws and terms of service** are described as understood when this was written. They must be
  checked against the current official text. The checklists mark these items "Legal review".

## 4a. Where your revision points are answered

| Revision point | Answered in |
|---|---|
| 1. Independent versus organisation-owned infrastructure | `07` §1; `02` §8 (account owners) |
| 2. Server, hosting, storage, maintenance reassessed | `02` §4–§6; `08` §1, §7 |
| 3. Updated cost estimate for independent hosting | `08` §2–§5 |
| 4. Remaining considerations from the organisation-owned laptop | `07` §2–§4 |
| 5. Copyright and licensing audit | `06` §1–§5; `05` |
| 6. Safeguards for independent cloud accounts and data | `02` Part C |
| 7. Organisational integration, branding, internal data and official deployment kept out of scope | `00` §3; `01` §7; classified **N/A now** throughout |

## 5. The five points that most affect feasibility

1. **The name "Claude" is a trademark of Anthropic.** Publishing a public site called "Claude
   Learning Hub" carries trademark and implied-affiliation risk. This is the most important item to
   resolve before a public launch. See `06` §3 and risk R-01.
2. **An employer may claim work created on its equipment.** Your employment terms (IP assignment,
   outside-activity rules, acceptable use) may apply even though no working hours or company data
   are used. Check this before publishing. See `07` §2 and risk R-02.
3. **No dedicated server is needed.** The current serverless arrangement (Netlify static hosting
   plus managed Supabase) is enough from a pilot up to tens of thousands of learners. See `02` §4
   and `08` §2.
4. **Video is the main cost and copyright driver.** Serving video from Supabase would cost far more
   than everything else combined. Use a video platform, and keep a licence record for every asset.
   See `08` §5 and `05`.
5. **The application is about 30% built.** Sign-up, sign-in and password recovery work, and the
   database is designed. Lessons, quizzes, progress, certificates and the admin console are not built
   yet. See `01` §6.
