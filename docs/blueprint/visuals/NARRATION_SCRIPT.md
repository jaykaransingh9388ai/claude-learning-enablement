# Narration script: concept walkthrough video

> Narration for `walkthrough_narrated.mp4` (3 min 05 s). The picture comes from `prototype.html` (concept
> screens, invented sample data, working title subject to decision D-01).
>
> - **Voice in this version: synthetic.** It was generated offline with the open-weight Kokoro-82M
>   text-to-speech model (voice "af_heart"). The model's authors publish the weights under the
>   Apache 2.0 licence; the `kokoro-onnx` wrapper is MIT-licensed. No real person's voice was cloned.
>   The video's closing card says "Narration: synthetic voice". Licence notes as understood when this
>   was written: re-check before any public or commercial use (`../05_ASSET_REGISTER.md` §2).
> - **Recommended for the public version:** record this script in your own voice (`05` lists own
>   voice as the preferred narration source). §3 explains how; the timings below are the slots to fill.
> - 414 words; about 150 words a minute.

## 1. Script with timecodes

Times are positions in `walkthrough_narrated.mp4`. Each scene on screen is held until its narration
ends. The same text is in the subtitle file `walkthrough_narration.srt` and inside the MP4 as a
subtitle track that viewers can switch on.

| # | Time | Scene | Narration |
|---|---|---|---|
| 1 | 0:00.1–0:12.3 | Title card | This is a short walkthrough of the Claude Learning Hub: a concept of how the finished hub could look and work. The name is a working title, and every person and number you will see is invented sample data. |
| 2 | 0:13.0–0:23.0 | 1 · Home page | A visitor lands on the home page. The promise is simple: free, self-paced courses on using AI assistants safely and well, with a certificate at the end. |
| 3 | 0:25.3–0:33.9 | 2 · Course catalogue | The catalogue lists four courses, from the fundamentals to advanced workflows. Each one shows its level, its length, and the learner's progress. |
| 4 | 0:36.1–0:46.0 | 3 · Course page | Inside a course, lessons are grouped into modules. Finished lessons are ticked, the next one is highlighted, and the course quiz unlocks only when every lesson is done. |
| 5 | 0:48.3–1:01.8 | 4 · Lesson | A lesson combines a short, captioned video, a clear explanation, and a worked example. It ends with a hands-on exercise that uses invented details only, never personal or confidential information. |
| 6 | 1:04.1–1:11.8 | 5 · Progress saved | When the learner marks the lesson complete, a checked function on the server saves their progress. Nobody can fake progress from the browser. |
| 7 | 1:14.1–1:18.8 | 6 · Quiz | Next comes a short quiz. The learner picks an answer for each question, and submits. |
| 8 | 1:21.5–1:31.8 | 7 · Quiz result | Answers are scored on the server, where the answer keys stay hidden. The learner sees the result straight away, with explanations, a pass mark, and a limit on attempts. |
| 9 | 1:34.1–1:41.9 | 8 · My learning | The My Learning page brings it all together: lessons completed, the quiz average, the next lesson to resume, and any certificates earned. |
| 10 | 1:44.2–1:55.0 | 9 · Certificate | When every lesson is complete and the course quiz is passed, a certificate is issued automatically. Its wording is careful: it records completion. It is not an accreditation. |
| 11 | 1:57.2–2:07.1 | 10 · Verification | Anyone, an employer for example, can check a certificate by entering its code. The answer shows only the name, the course and the date. Never an email address. |
| 12 | 2:07.8–2:20.0 | 11 · Admin overview | Now the administrator's view. There is exactly one designated administrator. The overview shows learners, activity, certificates and pass rates. Learners only ever see published content. |
| 13 | 2:22.2–2:33.3 | 12 · Publishing | Lessons are written and edited here. Before anything goes live, a checklist confirms the facts, the licences, privacy and accessibility. Then one click publishes the lesson. |
| 14 | 2:34.0–2:50.5 | Card · Behind the scenes | Behind the scenes, the hub runs on independent, low-cost cloud services: Netlify for the website, Supabase for the database and sign-in, plus email and video providers. For up to about five hundred learners, that is roughly three thousand rupees a month. |
| 15 | 2:51.2–3:03.3 | Card · Next steps | The next steps are the name and employment checks, finishing the database hardening, building lessons, quizzes and certificates, then testing, a small pilot, and a public launch. Thank you for watching. |

## 2. Style notes

- Tone: friendly, calm, plain English; no hype, no claims of official status.
- Say "A-I" as two letters. "Supabase" is pronounced "SOO-pa-base"; "Netlify" is "NET-li-fy".
- Pause briefly at each colon and full stop. A gap of about 1–2 seconds between scenes is intended:
  that is when the pointer moves to the next button.
- If a line is changed, keep it no longer than the slot in §1, or the video timing must be rebuilt
  (`src/` scripts do that automatically from the new text).

## 3. Recording it in your own voice (recommended before public use)

1. Use a quiet room and a phone or USB microphone, 15–20 cm from your mouth.
2. Record each numbered line as a separate audio file (`01.m4a` to `15.m4a`), or one file reading
   the lines in order with a 2-second pause between them.
3. Send the files back in this session (or put them in a folder in the repository). The video can then
   be rebuilt with your voice: each scene is held for the length of your recording, the subtitles are
   retimed, and the synthetic voice is removed.
4. Do not include any other person's voice without their written consent.

## 4. Files

| File | What it is |
|---|---|
| `walkthrough_narrated.mp4` | 1280×720, H.264 video, AAC narration (loudness about −16 LUFS), English subtitle track |
| `walkthrough_narration.srt` | The same subtitles as a separate file (35 cues) |
| `walkthrough.mp4` | The earlier silent 1 min 43 s version (kept unchanged) |
| `src/narration/` | `script.json` (the text above), `gen.py` (voice), `build.py` (mix, subtitles, encoding), `recn.js` (records the tour, holding each scene for its narration) |
