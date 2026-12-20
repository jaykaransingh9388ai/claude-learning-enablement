# Concept visuals: how the completed hub would look and work

> **Concept material only.** The screens are illustrative, all people, scores and codes are invented
> sample data, and "Claude Learning Hub" is a working title pending decision D-01 (trademark review,
> `../06_COPYRIGHT_COMPLIANCE_CHECKLIST.md` §3). Nothing here is the real application, and nothing was
> deployed or connected to Supabase or Netlify.

| File | What it is | How to use it |
|---|---|---|
| `Learning_Hub_Concept.pptx` | 23-slide deck: idea, users, learner journey, every main screen with callouts, admin view, content workflow, architecture, costs, roadmap, key decisions. Speaker notes on each slide | Open in PowerPoint, Keynote or Google Slides |
| `walkthrough.mp4` | 1 min 43 s silent, captioned walkthrough (1280×720) of the prototype: home → catalogue → course → lesson → quiz → dashboard → certificate → verification → admin → publishing | Any video player |
| `walkthrough_narrated.mp4` | **3 min 05 s narrated version** of the same walkthrough, with an English subtitle track. Synthetic voice (see `NARRATION_SCRIPT.md`) | Any video player; switch subtitles on if wanted |
| `NARRATION_SCRIPT.md`, `walkthrough_narration.srt` | The narration script with timecodes, and the subtitles | Read, or re-record in your own voice (§3 of the script) |
| `prototype.html` | The clickable concept prototype that produced the screens and the video. One self-contained file | Open in a browser and click around. Add `?tour=1` to play the guided tour, or `?screen=lesson` (also `home`, `catalogue`, `course`, `quiz`, `dashboard`, `certificate`, `verify`, `admin`, `editor`) to open one screen |
| `src/` | Build scripts: `shots.js` (screenshots), `rec.js` (video recording), `deck.js` (deck, pptxgenjs) | For reproducing the files; needs Node, Playwright, pptxgenjs, ffmpeg |

## Asset and licence record (see `../05_ASSET_REGISTER.md`)

| Element | Source | Licence |
|---|---|---|
| Screen designs, illustrations, text, video | Created for this project (no stock, no AI-generated images, no music) | Own work |
| Narration voice (`walkthrough_narrated.mp4` only) | Synthetic, generated offline with Kokoro-82M (voice "af_heart"); no voice cloning; disclosed on the closing card | Model weights Apache 2.0 per its authors; wrapper `kokoro-onnx` MIT. Verify before public or commercial use |
| Icons in the deck | Lucide icons via `react-icons` | ISC licence (Lucide); MIT (`react-icons`) |
| Fonts | Deck: Calibri (from the viewer's Office installation, not embedded). Prototype and video: Inter where installed (SIL Open Font License), otherwise system fonts | As stated |
| Names and logos | No vendor or employer logo is used. The hub's mark is a simple original shape | Own work; name subject to D-01 |
