# 6. Copyright and Content Compliance Checklist, with licensing audit

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
>
> **This is not a legal clearance or legal advice.** It identifies risks and questions. Items marked
> **Legal review** should be put to a qualified Indian IP / technology lawyer before a public launch.
> References to the Copyright Act 1957 and the Trade Marks Act 1999 are as understood when this was
> written.

## 1. Licensing audit: current state [Confirmed from the repository]

| Item | What exists today | Licence position | Classification |
|---|---|---|---|
| Application source code | Your code in a **public** GitHub repository | **No `LICENSE` file**, so by default all rights are reserved, although anyone can view it. Decide: keep it all-rights-reserved, or choose an open-source licence | Before launch: decide (D-11) |
| npm dependencies | React (MIT), React Router (MIT), supabase-js (MIT), Vite (MIT) [as understood; verify with a licence checker] | Permissive. Keep the notices in the bundle (default) | In place. Enhancement: run a licence report |
| Course content | 4 titles and one-line descriptions (`src/data/courses.js`) | Your own text | In place |
| Lessons, quizzes | None yet | — | N/A until created |
| Prompts (`04`) | Written for this project | Your own text. Prompts are short, functional instructions, so their protection is limited. They can be published as your work | In place (document) |
| Images, video, music, templates | **None in the repository** [Confirmed: no image or media files are tracked] | — | Register from the first asset (`05`) |
| Concept video and presentation (mentioned by you) | **Not reviewed** (not in the repository) | Unknown. Every element (music, stock clips, AI visuals, voice, templates, logos) needs a register entry before public use | **Before launch: audit them against `05`** [Pending] |
| Project name "Claude Learning Hub" | Used in the code, repository and page titles | **Trademark issue**: see §3 | **Before launch: decide (D-01)** |
| Documentation (`supabase/`, `docs/`) | Your own text, AI-assisted | Yours | In place |

## 2. AI-generated content: ownership and licensing

| # | Point | Status |
|---|---|---|
| 2.1 | **Vendor terms:** most major AI vendors' terms (including Anthropic's consumer terms, as understood) say that, between you and the vendor, the output belongs to you or is licensed to you, subject to their usage policies. **Verify the current terms for your plan and save a dated copy** | Before launch |
| 2.2 | **Copyright protection is uncertain.** Indian law (Copyright Act §2(d)(vi), "computer-generated works": the author is the person who causes the work to be created) and other countries treat AI output differently. Purely AI-generated material may get little or no protection. **Human authorship** (substantial rewriting, selection, arrangement) strengthens your position. That is one reason the workflow requires your rewrite | Legal review |
| 2.3 | **AI output can reproduce third-party material.** Text can echo sources; images can contain logos or artists' styles. Mitigations: P-11 review; no "in the style of" prompts; reject any output with logos or watermarks; plagiarism check on lesson text if in doubt | Before launch |
| 2.4 | **Disclosure:** state on the About page that content is AI-assisted and human-reviewed. Label any synthetic voice or AI images | Before launch |
| 2.5 | **Inputs:** do not paste third-party copyrighted text wholesale into AI tools to "rewrite" it. That creates a derivative-work risk | Before launch (rule) |
| 2.6 | **Training settings:** record whether each tool trains on your inputs. Your own drafts are not confidential, but check the setting anyway | Enhancement |

## 3. Branding and trademark (most important)

| # | Item | Risk | Status |
|---|---|---|---|
| 3.1 | **"Claude" is a trademark of Anthropic.** A site named "Claude Learning Hub", with a domain containing "claude", may suggest it is official, affiliated or endorsed. That risks a trademark or passing-off complaint, takedown of the domain or social accounts, and confusion among learners | High | **Before launch: Legal review.** Read Anthropic's current brand or trademark guidelines |
| 3.2 | **Options [Recommendation]:** (a) a neutral name (for example "Practical AI Assistant Academy") with course titles that describe the product ("Getting started with Claude"). This is the lowest risk. (b) Keep the name only with written permission from the trademark owner. (c) Keep it with a prominent disclaimer: still risky, because a disclaimer does not cure a confusing name | — | Decision D-01 |
| 3.3 | **Disclaimer on every page footer:** "Independent educational project. Not affiliated with, sponsored by or endorsed by Anthropic. Claude is a trademark of Anthropic." Adjust for the other vendors mentioned | Before launch |
| 3.4 | **No vendor logos**, product icons, colour schemes imitating the vendor, or the vendor's fonts, unless their brand guidelines expressly allow it | Before launch |
| 3.5 | **No employer or organisational names or logos** anywhere: content, site, repository, author bio. A personal bio stating your job title needs your employer's policy check (`07`) | Before launch |
| 3.6 | **Your own name or logo:** do a trademark search (Indian Trade Marks Registry public search) before adopting a new name and domain | Before launch |
| 3.7 | **Certificates:** must not suggest official certification by Anthropic or any body; no accreditation claims | Before launch |

## 4. Third-party content and media checklist (apply to every lesson before publishing)

- [ ] All text is original, or short attributed quotes (fair dealing for education, criticism or
  review under §52 may apply; **Legal review** of how far it extends).
- [ ] No copied documentation, articles, course material or book extracts beyond short quotes.
- [ ] Links instead of copies for third-party resources.
- [ ] Every image, video, audio file, icon, font and template has a register row with saved licence
  evidence (`05`).
- [ ] Stock assets: the licence allows website and video use, and the asset has no identifiable
  people or brands without a release.
- [ ] Creative Commons: licence compatible (no NC/ND if you might ever monetise); attribution text
  present.
- [ ] Music and voice: none, or licensed for every platform where the video appears; no
  voice clones.
- [ ] Screenshots: no personal data; no decorative vendor logos; captioned.
- [ ] Interviews or guest contributions: a written contributor agreement (rights granted,
  attribution, consent to publish their name and likeness).
- [ ] People appearing in video or photos: written consent (also a DPDP point).

## 5. Content ownership and usage rights

| # | Item | Status |
|---|---|---|
| 5.1 | **Who owns the hub's content:** you as an individual [Stated]. **Check your employment contract and policies** for IP-assignment clauses that might cover work created outside hours, on company equipment, or related to the employer's business. This is the main ownership risk (`07` §2) | **Before launch: Legal / HR review** |
| 5.2 | **Learner terms of use:** learners get a personal, non-transferable licence to use the materials for learning, and may not republish courses. Learners own their own exercise answers. You may store and process them only to run the course | Before launch |
| 5.3 | **Code licence decision** (D-11): all rights reserved (default), or an open-source licence such as MIT. Content can be licensed separately (for example CC BY-NC 4.0, or all rights reserved) | Before launch |
| 5.4 | **Takedown / complaint contact:** an email address on the site for copyright or trademark complaints; respond promptly and remove disputed material while you review it | Before launch |
| 5.5 | **Source records:** keep for every published item the prompt ID, tool, date, sources checked, and reviewer. That makes good faith and authorship easier to show | Before launch |
| 5.6 | **Monetisation** (fees, ads, sponsorship) changes the licence analysis (NC licences, AI-tool plan terms, consumer law, tax) | N/A now. Re-review if it changes |

## 6. Items flagged for Legal / Compliance review

| ID | Question | Priority |
|---|---|---|
| L-01 | May the site use "Claude" in its name or domain? What disclaimer and usage is acceptable? | **High** |
| L-02 | Does my employment contract or policy give my employer any rights in this independent project, given the use of an organisation-owned laptop (even outside hours and without company data)? Is outside-activity disclosure needed? | **High** |
| L-03 | How far does fair dealing (§52) cover screenshots and short quotes of AI products and documentation in a free public course? | Medium |
| L-04 | Ownership and protectability of AI-assisted lessons and images under Indian law; any vendor-terms conflicts | Medium |
| L-05 | DPDP obligations and timeline for an individual running a free learning site; privacy notice and terms review | Medium |
| L-06 | Whether CERT-In incident-reporting directions apply | Low |
| L-07 | Certificate wording: avoiding any implied accreditation | Low |
