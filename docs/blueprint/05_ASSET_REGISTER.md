# 5. Image, Video and Asset Register

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
>
> **Principle:** no asset is assumed free to use. This applies to AI-generated assets, "free" stock
> sites and anything found on the internet. Each asset is used only after its licence has been read,
> saved and recorded here.
>
> **Licence summaries below are as understood when this was written.** Licences and terms of
> service change, and differ by plan (free or paid) and by date. Before use, read the current terms
> for the plan you actually use, and save a dated copy (PDF or screenshot) in the licence archive.
> Items marked **Legal review** need a qualified opinion.

## 1. Asset plan by category

| Category | Proposed source / tool [Recommendation] | Licence (as understood; verify) | Attribution | Commercial-use and other restrictions | Status |
|---|---|---|---|---|---|
| **Original illustrations and diagrams** | Made by you in a diagram or vector tool (draw.io / diagrams.net, Excalidraw, Figma, Inkscape) | You own the copyright in your own work | None | Check the tool's terms for any library shapes or icons you use | Preferred source. Before launch: create |
| **Screenshots of your own app** | Your own screen | Yours | None | Remove personal data | As needed |
| **Screenshots of AI products** (Claude interface and others) | Your own screen, a test account | The product interface is the vendor's copyright and trade dress. Educational use **may** fall under fair dealing (Indian Copyright Act §52) | Caption: "Screenshot of {{product}}, {{date}}" | No vendor logos as decoration; no implied endorsement; crop to what teaches the point | **Legal review** (fair dealing scope). Before launch |
| **Stock photos** | Unsplash, Pexels, Pixabay | Their own free licences: free use, including commercial, with restrictions | Not required but appreciated. Record the photographer and URL anyway | No selling of unaltered copies; no competing stock service. **Identifiable people, logos, buildings and artworks in a photo may need separate permission.** No use that implies endorsement by people shown | Enhancement (prefer illustrations) |
| **Free illustrations** | unDraw; Storyset (Freepik); Open Peeps | unDraw: own open licence. Storyset free tier: **attribution required**. Open Peeps: CC0 | As each licence requires | Check the redistribution limits | Optional |
| **Creative Commons media** | Wikimedia Commons, Openverse, Flickr CC | Per item: CC0, CC BY, CC BY-SA, CC BY-NC… | **CC BY / BY-SA: attribution required** (title, author, source, licence, changes) | **NC = non-commercial only.** Avoid NC and ND, to keep the option of monetising later. SA forces the same licence on adaptations | Use sparingly |
| **AI-generated images** | Image generators (for example Adobe Firefly, Midjourney, OpenAI or Google image models) on a **paid personal plan** whose terms allow commercial use | Terms differ. Typically the vendor assigns or licenses the output rights to you, subject to its usage policy. **Copyright protection of AI output is uncertain** in India and elsewhere, so others may be free to copy it. Some vendors' free or trial plans restrict commercial use | Not legally required by most vendors; **disclose AI use** on the About page (transparency). Some tools add watermarks or C2PA/SynthID metadata: do not remove it | No real people, brands, logos, named artists' styles or copyrighted characters (P-07). Check the outputs for accidental logos or text | **Legal review** of ownership. Before launch: choose the tool and save the terms |
| **Videos: screen recordings** | OBS Studio (free, open source) or the OS recorder; you as narrator | Your own work. OBS is GPL software; its output is yours | None | No personal data or other brands on screen | Before launch (1 per course for the pilot) |
| **Videos: animations** | Your slides exported to video, or simple motion in your editor | Yours, if all elements are licensed | Per element | Each icon, font and music track inside must be licensed | Enhancement |
| **AI video generators** | Avoid at launch | Terms vary; realistic synthetic people raise deepfake and consent issues | — | — | **N/A now** |
| **Voiceover: your own voice** | You, with a decent USB microphone | Yours | None | — | **Recommended** |
| **Voiceover: AI text-to-speech** | A TTS service on a **paid** plan (for example ElevenLabs) | As understood, free tiers of some TTS services are non-commercial and/or need attribution; paid tiers usually allow commercial use. Verify | As each plan requires | **Never clone anyone else's voice**, and do not clone your own without understanding the vendor's data terms. Disclose synthetic voice | Enhancement |
| **Music** | **None at launch** [Recommendation]. Later: a licensed library whose licence explicitly covers your website and embedded video platform | Free libraries (YouTube Audio Library, Pixabay Music, Free Music Archive) have per-track terms. Some need attribution. Some are limited to one platform. Some trigger Content ID claims | Per track | Commercial-use limits per track | N/A now |
| **Sound effects** | Freesound.org (filter **CC0**), or none | Per file: CC0 / CC BY / CC BY-NC | CC BY: attribution | Avoid NC | N/A now |
| **Icons** | Lucide (ISC licence), Heroicons (MIT), Material Symbols (Apache 2.0) | Open-source licences: free use with the licence notice kept in the code | The notice in the source code or a credits page | Few. **Do not use the Font Awesome brand icons, or any vendor logo icons, to imply affiliation** | Before launch (choose one set) |
| **Fonts** | Google Fonts families under the SIL Open Font License (for example Inter or Source Sans 3), **self-hosted** | OFL: free use, embedding allowed; the font may not be sold on its own | None for use; keep the licence file | Self-hosting avoids sending visitors' IP addresses to a font CDN (privacy) | Before launch |
| **Slide templates** | Your own simple template (recommended), or the built-in themes of your presentation tool | Built-in themes are licensed for presentations made with the tool. **Verify any redistribution as PDF or download** | — | Third-party template marketplaces: per-item licences, often single-use or with resale limits | Before launch |
| **Design-platform templates and elements** (Canva and similar) | Optional | Platform content licence: free and Pro elements have different rights. Templates usually cannot be used as a logo or trademark, or resold as templates | Per platform | **Do not build the site logo from platform elements.** Record the plan used | Enhancement. Verify terms |
| **Certificate template** | Original design by you, with licensed fonts and no third-party logos | Yours | — | **No Anthropic or employer logos.** Wording "Certificate of completion", not "accreditation" | Before launch |
| **Logo / site mark** | Original, simple wordmark designed by you | Yours (trademark search before adoption: `06` §3) | — | Must not resemble the Anthropic or Claude marks | Before launch, after decision D-01 |
| **Third-party documents and articles** | Link to them; don't copy | The original publisher's copyright | Cite with a link | Short quotes only, with attribution | As needed |

## 2. AI tool selection checklist (for each image, voice or video tool) — Before launch

- [ ] Plan used (free, paid, team) and its price recorded.
- [ ] Current terms of service and usage policy saved as a dated PDF.
- [ ] Commercial or public use of outputs is permitted on this plan.
- [ ] Who owns the outputs: assignment, licence or unclear.
- [ ] Any attribution or watermark requirement.
- [ ] Whether inputs and outputs are used for training, and whether this can be switched off.
- [ ] Indemnity for IP claims. Usually only on enterprise plans: note "none" if absent.
- [ ] Prohibited content (real people, trademarks, minors and others) understood.

## 3. Register: the record kept for every asset (Before launch)

Keep it as a spreadsheet, or as `content/assets/ASSET_REGISTER.csv` in git, with one row per asset.
Store licence evidence in `content/assets/licences/` (or a backed-up drive).

| Column | Example |
|---|---|
| Asset ID | IMG-0001 |
| File name / location | `course2-cover.svg` |
| Type | Illustration / photo / icon / font / video / audio / template / screenshot |
| Used in | Course 2 cover; Module 2.1 slides |
| Creator / source | Self / Unsplash / AI tool name |
| Source URL | — |
| Tool and plan | e.g. "Image tool X, paid personal plan" |
| Date obtained or created | 2027-01-10 |
| Licence name | Own work / Unsplash Licence / OFL 1.1 / CC BY 4.0 / vendor terms vN |
| Licence evidence file | `licences/IMG-0001-terms-2027-01-10.pdf` |
| Attribution required? Exact text | No / "Photo by … on …" |
| Commercial use allowed? | Yes / No / Unclear (if Unclear, **do not use**) |
| Modifications made | Cropped; recoloured |
| People / property / trademark in asset? Release held? | None |
| AI-generated? Prompt ID | Yes, P-07 |
| Reviewed by / date | You, 2027-01-12 |
| Status | Approved / rejected / replaced |

## 4. Planned assets (initial list for the pilot) [Recommendation]

| ID | Asset | Source | Status |
|---|---|---|---|
| IMG-0001…0004 | 4 course cover illustrations | Original or AI (P-07) | Before launch |
| IMG-0010+ | Lesson diagrams (prompt anatomy, workflow loops) | Original (diagrams.net) | Before launch |
| VID-0001, VID-0002 | "Your first conversation", "Prompt makeover" | Screen recording, own voice | Before launch |
| ICN-SET | Icon set | Lucide (ISC) | Before launch |
| FNT-0001 | Body font | Self-hosted OFL font | Before launch |
| TPL-0001 | Slide template | Original | Before launch |
| TPL-0002 | Certificate template | Original | Before launch |
| LOGO-0001 | Site wordmark | Original, after D-01 | Before launch |
| AUD-* | Music / SFX | — | N/A now |
