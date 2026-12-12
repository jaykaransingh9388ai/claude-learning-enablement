# 4. Prompt Library

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
> - These prompts are **[Recommendations]** for producing content. They have not been run for this
>   document.
> - The outputs shown are illustrative examples of the expected shape, not real model output.

## 1. Rules for every prompt (Before launch)

1. **Never paste** personal data, learner data, passwords, keys, or any organisational or
   confidential information into an AI tool. Use invented examples.
2. **AI output is a draft.** You check facts, rewrite in your own voice, and remain the author.
3. **Check product facts** against the official documentation. Models can be wrong or out of date
   about themselves.
4. **Record** the tool, date and prompt ID for every published item. Add a line to the asset
   register (`05`) for images, audio and video.
5. **Check the tool's current terms** for commercial or public use of outputs before publishing
   (`06` §2). Do not assume an output is free to use.
6. Use your **personal** account for these tools, never an organisational one (`07`).

**Placeholders:** text in `{{double braces}}` is replaced before use.

## 2. Index

| ID | Name | Category | Recommended tool |
|---|---|---|---|
| P-01 | Course outline builder | Content creation | Claude (any plan) |
| P-02 | Lesson draft writer | Lesson preparation | Claude |
| P-03 | Practical exercise designer | Lesson preparation | Claude |
| P-04 | Slide deck outline | Presentations | Claude, then your slide tool |
| P-05 | Quiz generator with explanations | Quizzes | Claude |
| P-06 | Video script and shot list | Video scripting | Claude |
| P-07 | Illustration brief (image generation) | Images | An image generator whose terms allow your use (`05` §2) |
| P-08 | Alt text and caption writer | Accessibility | Claude (vision) |
| P-09 | Lesson summary and key takeaways | Summaries | Claude |
| P-10 | Learner support reply drafter | Learner support | Claude |
| P-11 | Fact-check and risk review | Review | Claude, plus **you** against official sources |
| P-12 | Plain-language rewrite | Accessibility | Claude |
| P-13 | Transcript to caption cleanup | Video | Claude |

---

## P-01 Course outline builder

**Objective:** a structured course outline matching the hub's course → module → lesson model.

**Prompt:**
```
You are an instructional designer creating a short online course for adult beginners.

Course title: {{title}}
Audience: {{audience}}
Total learning time: {{minutes}} minutes
Learning outcomes the learner must achieve:
{{outcomes}}

Create a course outline with 3–4 modules and 2–4 lessons per module (each lesson 5–15 minutes).
For each lesson give: a title, a one-sentence objective, the estimated minutes, and one practical
exercise idea that uses only invented example data (no real people or companies).
End with 3 ideas for a final course-quiz section and a list of topics where facts must be checked
against official product documentation because they may change.
Format: a Markdown table per module. Do not include prices or plan limits.
```

| | |
|---|---|
| **Example input** | Title "Prompt Engineering"; audience "working professionals new to AI"; 60 minutes; outcomes "write structured prompts; iterate on weak answers; control output format" |
| **Expected output** | 4 module tables (like Course 2 in `03`), exercise ideas, a "facts to verify" list |
| **Use case** | Starting any new course |
| **Limitations / validation** | May propose too much content for the time: cut it. Check every "fact" item. Make sure the outline matches the hub's level labels |

## P-02 Lesson draft writer

**Objective:** a first draft of one lesson in Markdown, ready for your rewrite.

**Prompt:**
```
Write a lesson for an online course, in Markdown.

Course: {{course}}   Module: {{module}}   Lesson: {{lesson_title}}
Objective: {{objective}}
Length: {{words}} words. Reading level: plain English, short sentences, for adult beginners.

Structure:
1. "Why this matters" (2–3 sentences)
2. Core explanation with headings and one worked example using invented data
3. A "Common mistakes" list (3 items)
4. A "Try it" box with one exercise (instructions only)
5. "Key takeaways" (3 bullets)

Rules: do not invent features, prices or statistics. Where you state a product capability, add
"[VERIFY]" after it so the author can check it. Do not mention any real company except the
product being taught. Do not include personal data.
```

| | |
|---|---|
| **Example input** | Lesson "Role, task, context, format"; objective "write a prompt with all four parts"; 700 words |
| **Expected output** | A Markdown lesson with the 5 sections, and `[VERIFY]` tags on product claims |
| **Use case** | Every lesson |
| **Limitations / validation** | Check every `[VERIFY]` item against the official documentation and remove the tags. Rewrite in your own words: this is needed for quality, and it strengthens your authorship (`06` §2). Run P-11 before publishing |

## P-03 Practical exercise designer

**Objective:** a hands-on exercise with a model answer and a self-assessment rubric.

**Prompt:**
```
Design one practical exercise for the lesson "{{lesson_title}}" (objective: {{objective}}).
The learner will do it in their own AI assistant account.

Provide:
- Scenario (invented; no real people, companies or personal data)
- Starting material the learner copies (e.g. a weak prompt)
- Step-by-step instructions (max 5 steps)
- A model answer
- A 4-criterion rubric (each criterion: Met / Partly / Not yet, with a one-line description)
- A safety note reminding the learner not to paste confidential or personal information
Keep it doable in under 10 minutes.
```

| | |
|---|---|
| **Example input** | "Refining a weak answer" |
| **Expected output** | The scenario, the weak starting prompt, steps, a model improved prompt, a rubric |
| **Use case** | The "Try it" box of each lesson |
| **Limitations / validation** | **Do the exercise yourself** in the named tool. Results vary by model and version, so describe the expected outcome loosely |

## P-04 Slide deck outline

**Objective:** a slide-by-slide outline you then build with licensed templates.

**Prompt:**
```
Turn the following lesson into an outline for {{n}} slides.
For each slide give: slide title, 3–5 short bullet points (max 10 words each), a speaker note
(2–3 sentences), and a description of a simple visual (diagram or icon idea; no logos, no photos of
real people, no copyrighted characters).
Slide 1 is the title slide; the last slide is "Key takeaways".

Lesson:
{{lesson_markdown}}
```

| | |
|---|---|
| **Example input** | The lesson draft from P-02; 8 slides |
| **Expected output** | 8 slide outlines with visual ideas |
| **Use case** | Module decks; video backgrounds |
| **Limitations / validation** | The visual ideas are suggestions. Every actual image, icon, font and template must come from a licensed source and be recorded in `05` |

## P-05 Quiz generator with explanations

**Objective:** quiz questions matching the Phase 2 quiz model: single or multiple choice, points,
and an explanation.

**Prompt:**
```
Write {{n}} quiz questions that test the objective "{{objective}}" using only the lesson text below.

For each question:
- type: "single" or "multiple"
- question text (clear, no trick wording, no "all/none of the above")
- 4 options labelled A–D
- correct option(s)
- a one-sentence explanation of why each correct option is right
- difficulty: easy / medium / hard
Mix: about 60% easy, 30% medium, 10% hard. Do not test facts that are not in the lesson.
Output as a Markdown table, then the same content as JSON with keys:
type, prompt, options[], correct[], explanation, difficulty.

Lesson:
{{lesson_markdown}}
```

| | |
|---|---|
| **Example input** | Lesson "Being specific"; 5 questions |
| **Expected output** | A table plus JSON; for example "Which prompt is more specific? A… B… C… D…", correct B, with an explanation |
| **Use case** | Lesson quizzes and course quizzes |
| **Limitations / validation** | **Check every answer key by hand.** AI-generated keys can be wrong. Make sure no answer is ambiguous. Have a second person review the course quiz (Enhancement). The JSON is for your seed file; answer keys go **only** into `quiz_answer_keys` |

## P-06 Video script and shot list

**Objective:** a narration script with timing and an on-screen shot list.

**Prompt:**
```
Write a {{minutes}}-minute narration script for a screen-recorded lesson video: "{{title}}".
Audience: adult beginners. Tone: friendly, clear, no hype.
Format as a table: time code | narration (spoken words) | on-screen action | on-screen text.
About 140 spoken words per minute.
Include: a 10-second intro, the demonstration steps, a recap, and a closing line pointing to the
exercise.
On-screen rules: use a test account with no personal data or chat history visible; do not show
other companies' logos or websites except the product being taught.
```

| | |
|---|---|
| **Example input** | "Your first conversation", 4 minutes |
| **Expected output** | About 560 words in a timed table |
| **Use case** | Module videos |
| **Limitations / validation** | Read it aloud: AI scripts are often too long. Re-check the interface steps on the day you record |

## P-07 Illustration brief (image generation)

**Objective:** a consistent, original illustration style, avoiding infringement.

**Prompt (for the image tool):**
```
Flat vector illustration, simple geometric shapes, soft {{palette}} colour palette, white background,
no text, no logos, no brand marks, no real or recognisable people, no copyrighted characters.
Subject: {{subject}}. Composition: centred, generous margins, 16:9.
```

| | |
|---|---|
| **Example input** | Subject "a person organising sticky notes into three columns labelled by colour"; palette "teal and warm grey" |
| **Expected output** | An original, abstract illustration suitable as a lesson header |
| **Use case** | Course covers, lesson headers, slide visuals |
| **Limitations / validation** | **Never** prompt "in the style of {{named artist}}", or for brand logos or real people. Inspect the output for distorted text, logos or watermarks; reject any that appear. Check the tool's commercial-use and ownership terms on the plan you use (`05`, `06`). AI images may not be protected by copyright, so others may reuse them. Log the result in `05` with the tool, plan, date and prompt |

## P-08 Alt text and caption writer

**Objective:** accessible descriptions for every image.

**Prompt:**
```
Write alt text (max 125 characters) and a one-sentence caption for this image, which appears in a
lesson about "{{lesson}}". Describe what matters for understanding the lesson, not decoration.
If the image is purely decorative, say "decorative" instead of alt text.
```

| | |
|---|---|
| **Example input** | The image from P-07, uploaded. Only upload your own or licensed images |
| **Expected output** | Alt text: "Three columns of sticky notes sorted by colour"; a caption |
| **Use case** | Every image |
| **Limitations / validation** | Check accuracy. Never upload images containing personal data |

## P-09 Lesson summary and key takeaways

**Objective:** a recap for the lesson end, the dashboard and the course page.

**Prompt:**
```
Summarise this lesson in (a) one sentence of max 25 words for a course listing, and (b) three
key-takeaway bullets of max 15 words each. Use only information in the lesson. No new claims.

{{lesson_markdown}}
```

| | |
|---|---|
| **Use case** | `lessons.summary`, recap boxes, certificate course descriptions |
| **Limitations / validation** | Check that no new or changed claims appear |

## P-10 Learner support reply drafter

**Objective:** a polite, accurate reply to a learner question, drafted for **your** review.

**Prompt:**
```
Draft a short, friendly reply to a learner of an independent online course about using AI
assistants. The learner's question (anonymised — no name or email included):
"{{question}}"

Relevant course facts (the only facts you may rely on):
{{facts}}

Rules: if the facts do not answer the question, say we will check and follow up; never guess about
accounts, data, certificates or refunds; never ask for passwords; point account-deletion or data
requests to {{privacy_contact}}; max 120 words.
```

| | |
|---|---|
| **Example input** | "I passed the quiz but have no certificate." Facts: certificate rules (all lessons complete + course quiz passed) |
| **Expected output** | A reply explaining the two conditions and how to check progress |
| **Use case** | Email support |
| **Limitations / validation** | **Remove the learner's name, email and any personal details before pasting.** Always review before sending. Do not use it for complaints or incidents: handle those personally (`02` §9.6). An automated in-app chatbot is N/A now |

## P-11 Fact-check and risk review

**Objective:** a second pass that flags errors and compliance issues before publishing.

**Prompt:**
```
Review this lesson draft as a careful editor. Return a table: line/quote | issue type | why | suggested fix.
Issue types: possible factual error or outdated claim; unsupported statistic; unclear instruction;
personal data present; mention of a real company, brand or person; possible copied text (unusually
polished passages that may come from a source); content that could be read as official or endorsed
by a vendor; accessibility problem. Do not rewrite the whole lesson.

{{lesson_markdown}}
```

| | |
|---|---|
| **Use case** | Before every publication |
| **Limitations / validation** | **The model cannot reliably verify facts or detect copying.** Its table is a prompt for your own check against official sources, and a plagiarism check if in doubt |

## P-12 Plain-language rewrite

**Objective:** easier reading for a wider audience.

**Prompt:**
```
Rewrite this text for a reading age of about 12–14 (plain English). Keep every fact and instruction;
do not add new information. Keep headings and lists. Mark any sentence you could not simplify
without losing meaning with [CHECK].

{{text}}
```

| | |
|---|---|
| **Limitations / validation** | Compare the result with the original; meaning can shift |

## P-13 Transcript to caption cleanup

**Objective:** accurate captions from an automatic transcript.

**Prompt:**
```
Clean up this automatic transcript into captions: fix punctuation and obvious mis-hearings of the
terms in this glossary: {{glossary}}. Keep the speaker's words; do not paraphrase. Keep the
timestamps unchanged. Output in SRT format.

{{transcript_srt}}
```

| | |
|---|---|
| **Limitations / validation** | Watch the video with the captions on before publishing |

## 3. Prompt maintenance

| Item | Status |
|---|---|
| Keep this library in git; change prompts with a version note | Before launch |
| Re-test the prompts when you change tool or model version | Enhancement |
| Publish selected prompts to learners as a course resource. They are your own text, so no licence issue; include a "results vary" note | Enhancement |
