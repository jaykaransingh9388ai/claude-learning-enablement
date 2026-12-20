# 3. Content and Course Catalogue

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
> - **[Confirmed]** Four course titles exist as preview data (`src/data/courses.js`). Everything else
>   in this catalogue is a **proposal [Recommendation]** for your review.
> - No lesson content has been written yet.

## 1. Content hierarchy

```
Course (e.g. Prompt Engineering)                       → table courses
 └── Module (e.g. Structuring a prompt)                → table modules
      └── Lesson (5–15 min)                            → table lessons (content_md)
           ├── Reading material (Markdown)
           ├── Video (embedded, 3–8 min, optional)
           ├── Presentation (slide PDF or embedded deck, optional)
           ├── Practical exercise (in the lesson text)
           └── Lesson quiz (3–5 questions, optional)   → quizzes (lesson_id set)
      Course quiz (10–20 questions)                    → quizzes (lesson_id null)
 Certificate (course complete + course quiz passed)    → certificates
```

Every item has a **draft → published → archived** status [Confirmed: `content_status` type].
Learners see only published items.

## 2. Proposed course catalogue

### Course 1: Claude Fundamentals. Beginner, about 45 min [title Confirmed; outline Recommendation]

| Module | Lessons |
|---|---|
| 1.1 What an AI assistant is | 1. What large language models do, and don't do · 2. Where Claude fits among AI tools · 3. Strengths and limitations: hallucinations, knowledge cut-off |
| 1.2 Getting started | 4. Creating a personal account and choosing a plan · 5. Your first conversation · 6. Files, images and long documents |
| 1.3 Using AI responsibly | 7. Privacy: what never to paste · 8. Checking facts and citing sources · 9. Your organisation's AI policy comes first |

**Example lesson 7, "Privacy: what never to paste":**
- reading of about 600 words;
- a checklist graphic;
- an exercise: "Rewrite this prompt so it contains no personal data";
- a 4-question quiz.

### Course 2: Prompt Engineering. Beginner to intermediate, about 60 min

| Module | Lessons |
|---|---|
| 2.1 Anatomy of a good prompt | 1. Role, task, context, format · 2. Being specific · 3. Examples (few-shot) |
| 2.2 Structure and iteration | 4. Step-by-step instructions · 5. Asking for a plan first · 6. Refining a weak answer |
| 2.3 Output control | 7. Tables, JSON and templates · 8. Tone and audience · 9. Length and summarising |
| 2.4 Practice lab | 10. Five before-and-after prompt makeovers |

**Example exercise:**
- the learner is given a vague prompt ("write about marketing");
- they rewrite it using the role/task/context/format template;
- they compare their result with a model answer and a scoring rubric.

### Course 3: Projects and Knowledge. Intermediate, about 50 min

| Module | Lessons |
|---|---|
| 3.1 Organising ongoing work | 1. Projects and custom instructions · 2. Adding reference documents safely |
| 3.2 Working with documents | 3. Summaries that keep the important detail · 4. Comparing two documents · 5. Extracting a table from text |
| 3.3 Quality and citation | 6. Asking for quotes and page references · 7. Verifying against the source |

### Course 4: Advanced Workflows. Advanced, about 75 min

| Module | Lessons |
|---|---|
| 4.1 Multi-step work | 1. Breaking a task into steps · 2. Drafting → critiquing → revising |
| 4.2 Analysis | 3. Data analysis with uploaded files · 4. Charts and their limits |
| 4.3 Automation, responsibly | 5. What agents and tool use are · 6. Human review and approval points · 7. When not to automate |
| 4.4 Capstone | 8. A capstone project with a self-assessment rubric |

### Proposed later courses (Enhancement)

| Course | Note |
|---|---|
| AI for Educators | Lesson planning, quizzes, feedback |
| AI Ethics and Safety Basics | Bias, misuse, transparency |
| Hindi-language edition of Course 1 | Wider reach. Needs a reviewer fluent in Hindi |

**Naming note:** the course titles use the product name "Claude". Describing a product by its name is
usually acceptable (nominative use). Using it in the **site's own name or logo** is a different
question. See `06` §3 and decision D-01.

## 3. Content categories: examples and lifecycle

**Common workflow for every category [Recommendation]:**

```
Plan (outline) → Draft (you, AI-assisted) → Fact check (you, against official docs)
→ Compliance check (asset register, copyright checklist) → Peer review (second person, optional for pilot)
→ Load as draft → Preview → Publish → Quarterly review → Update or archive
```

The master copy of all text lives in git (`content/` folder, proposed) or in a backed-up personal
drive. The database is the publishing copy.

| Category | Example | How it is created | Review | Upload / storage | Maintenance |
|---|---|---|---|---|---|
| **Course** | "Prompt Engineering": title, description, level, cover image | Outline from this catalogue | You approve the scope | Admin console (or a reviewed SQL seed until the console exists) | Annual scope review |
| **Module** | "Structuring a prompt" | Part of the course outline | As above | As above | With the course |
| **Lesson** | "Role, task, context, format": summary and 400–900 words | Written by you, AI drafts allowed (prompts P-01/P-02 in `04`), always rewritten in your own voice | Fact check against the official product documentation; check the date of each product claim | `lessons.content_md` (Markdown) | **Quarterly.** AI products change fast; record "last checked" in the lesson |
| **Video** | 4-minute screen recording: "Your first conversation" | Script (P-06) → you record the screen and voice (preferred) or an AI voice (`05`) → edit | Check for personal data on screen (emails, chat history) and for third-party logos | Video platform (`08` §5), embedded by link | Re-record when the interface changes. Captions file kept with the master |
| **Presentation** | 8-slide deck "Prompt anatomy" | Outline (P-04) → build in your own slide tool, using licensed templates and fonts (`05`) | Licence check of every image, font and template | PDF in Supabase Storage, or embedded viewer | Update with the lesson |
| **Reading material** | "Checklist: safe prompting", 1-page PDF, plus links to official documentation | Written by you; links, not copies, of third-party documents | Link check; no copied text beyond short quotes with attribution | PDF in Storage, or Markdown | Link check every quarter |
| **Practical exercise** | "Rewrite this vague prompt" with a model answer and a rubric | P-03 in `04` | Test it yourself in the named tool; make sure it uses **invented** data only | In the lesson Markdown | Re-test when tools change |
| **Quiz / assessment** | 5 single-choice questions with explanations | P-05 in `04`, then you edit | Each answer checked; no trick questions; key reviewed by a second person (Enhancement) | `quizzes`, `quiz_questions`, `quiz_options`, `quiz_answer_keys` (Phase 2). Answer keys are never sent to the browser | Re-check when the lesson changes; review pass rates (a very low pass rate suggests a wrong key or an unclear question) |
| **Certificate** | "Certificate of completion: Prompt Engineering", name, date, code `CLH-XXXX-XXXX`, verification URL | Generated design template (`05` templates). Issued automatically by `issue_certificate_if_eligible` (Phase 2) | Wording reviewed: it must say "completion", not "accreditation" or "certification by Anthropic" | Generated on demand (PDF or print page), recorded in `certificates` | Template versioned. Old certificates keep verifying |

## 4. Content rules (Before launch)

1. **No organisational content:**
   - no internal documents, data, examples, names, logos or case studies from any employer
     (out of scope);
   - all examples use invented people and companies.
2. **No personal data** in examples, screenshots or videos.
3. **Accuracy:**
   - every product claim is checked against official documentation, with a "last checked" date;
   - prices and plan limits are avoided in lessons, because they change.
4. **Independence statement on every course page:** "Independent course. Not affiliated with or
   endorsed by Anthropic." (`06` §3)
5. **AI assistance disclosed** in the site's About page: "Lessons are drafted with AI assistance and
   reviewed by the author."
6. **Every asset is listed in the asset register (`05`) before publishing.**
7. **Accessibility:**
   - videos have captions;
   - images have alt text;
   - reading level is plain English;
   - colour contrast meets WCAG AA (Enhancement for the pilot, Before launch for the public launch).

## 5. Effort estimate [Assumption]

| Item | Count (4 courses) | Hours each | Total hours |
|---|---|---|---|
| Lessons (text + exercise) | ~34 | 2–3 | 70–100 |
| Videos (optional, 1 per module) | ~13 | 3–5 | 40–65 |
| Slide decks (1 per module) | ~13 | 1–2 | 15–25 |
| Quizzes (lesson + course) | ~34 + 4 | 0.5–1 | 20–35 |
| Review and fixes | — | — | 30–40 |
| **Total** | | | **about 175–265 hours** (about 5–8 months at 8–10 hours per week) |

**Recommended for the pilot:** Course 1 and Course 2 only, text-first, with one video per course.
That is about 60–90 hours.
