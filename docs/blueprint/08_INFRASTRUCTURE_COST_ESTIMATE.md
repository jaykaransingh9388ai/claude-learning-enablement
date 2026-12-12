# 8. Infrastructure and Cost Estimate (independent hosting)

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
>
> **All prices are indicative [Assumption].** They come from the vendors' public pricing pages as
> found by web search in December 2026. The search results disagreed on some figures (noted below),
> and prices, quotas and taxes change. **Check each vendor's pricing page on the day you buy.**
>
> - Currency: USD, converted at **₹88 = USD 1** [Assumption].
> - Foreign digital services billed to an individual in India usually carry **18% GST** [Assumption;
>   check your invoices]. The INR columns include it.
> - No account, plan or setting was checked or changed while preparing this estimate. The current
>   plans of your Netlify and Supabase accounts are not known [Assumption: both on free plans].

## 1. What the project needs (re-assessed for an independent project)

| Need | Conclusion | Classification |
|---|---|---|
| Dedicated or self-managed server | **Not required.** Static frontend plus managed backend. See `02` §4 | N/A now |
| Organisational hosting or infrastructure | Not used [Stated] | N/A now |
| Static hosting | Netlify (existing) | In place |
| Managed database, auth and API | Supabase (existing) | In place |
| Production plan with backups and no pausing | Supabase Pro for the Production project | **Before launch** |
| Custom SMTP | Resend (or Brevo, Amazon SES) | **Before launch** |
| Video hosting | YouTube or Vimeo (free) for the pilot. A paid streaming service only if needed | **Before launch** (choose) |
| Domain | `.in` or `.com` after the name decision (D-01) | Before the public launch; Enhancement for the pilot |
| Off-platform backup storage | Personal encrypted cloud storage | Before launch |
| Monitoring | Free uptime monitor | Before launch |
| Maintenance time | About 2–4 h/month operations, plus content upkeep [Assumption] | — |

## 2. Unit prices used [indicative; verify]

| Service | Plan | Price | Included (main items) | Notes |
|---|---|---|---|---|
| Supabase | Free | $0 | Small database and storage quotas; projects **pause after a period of inactivity**; no downloadable backups [verify current limits] | Fine for Development and a closed pilot, with your own backups |
| Supabase | Pro | **$25/month** per organisation | First project included, with $10 compute credits (covers a Micro instance); **100,000 MAU** (one Supabase document says 50,000), then $0.00325/MAU; 8 GB database disk, then $0.125/GB; 100 GB file storage, then about $0.021/GB; **250 GB egress**, then $0.09/GB; daily backups | A second project in the same organisation adds about $10+/month compute. Keep Development in a separate free organisation if the terms allow [verify] |
| Supabase compute add-ons | Small / Medium | About $15 / $60 per month before the $10 credit [Assumption, from memory; verify] | — | Only at higher load |
| Netlify | Free | $0 | 300 credits/month. A production deploy costs about 15 credits; previews are free | Bandwidth and requests also use credits: check the rates |
| Netlify | Personal | $9/month | 1,000 credits | One member |
| Netlify | Pro | $20/month and up | 3,000 credits (one source says 5,000), with tiers up to 20,000 | Add-on credits: Personal 500 for $5; Pro 1,500 for $10 |
| Resend (SMTP) | Free | $0 | 3,000 emails/month, **100/day**, 1 domain | The daily cap matters at launch peaks |
| Resend | Pro | About $20/month | About 50,000 emails/month | Third-party figure; official page not confirmed |
| Domain | `.in` / `.com` | About $8–20/year [Assumption] | — | Plus privacy or WHOIS options |
| Video: YouTube (unlisted or public) | — | $0 | — | Platform terms; possible ads and recommendations around your video; a cookie/privacy note is needed |
| Video: paid streaming (for example Cloudflare Stream) | — | About $5 per 1,000 minutes stored, plus $1 per 1,000 minutes delivered [Assumption; verify] | — | No ads, more control |
| Uptime monitoring | Free tier | $0 | — | — |
| Backup storage | Personal cloud storage | $0–2/month | Small dumps | — |

## 3. Monthly cost by scenario

**Assumptions:**
- "Learners" means registered learners. About **20% are active** in a given month.
- An active learner watches about **1 hour of video** a month.
- 1 hour of 720p video is about **1.1 GB** of transfer.

| Item (USD/month) | S0 Free-tier pilot (≤50) | S1 **Recommended** launch (≤500) | S2 Growth (≤5,000) | S3 Scale (≤50,000) |
|---|---|---|---|---|
| Supabase | $0 (Free) | $25 (Pro, Micro) | $30 (Pro + Small) | $75–125 (Pro + Medium, some egress overage) |
| Supabase Development project | $0 (free organisation) | $0 | $0 | $0 |
| Netlify | $0 | $0 | $9–20 | $20–60 |
| Email (SMTP) | $0 | $0 | $20 | $35–90 |
| Domain (annual cost ÷ 12) | $0 (`netlify.app`) | $1–2 | $1–2 | $1–2 |
| Video: YouTube | $0 | $0 | $0 | $0 |
| *or* video: paid streaming | — | ~$6 | ~$60 | ~$600 |
| Monitoring and error tracking | $0 | $0 | $0–26 | $26–80 |
| Backup storage | $0 | $0–2 | $1–2 | $2–5 |
| **Total, YouTube video** | **$0** | **≈ $26–29** | **≈ $61–100** | **≈ $160–360** |
| **Total, paid video** | — | ≈ $32–35 | ≈ $121–160 | ≈ $760–960 |
| **INR incl. 18% GST, YouTube video** | **₹0** | **≈ ₹2,700–3,000** | **≈ ₹6,300–10,400** | **≈ ₹16,600–37,400** |

**Annual totals (YouTube video):**

| Scenario | USD/year | INR/year, incl. GST |
|---|---|---|
| S0 | $0 | ₹0 |
| S1 | ≈ $315–350 | ≈ ₹33,000–36,000 |
| S2 | ≈ $730–1,200 | ≈ ₹76,000–1,25,000 |
| S3 | ≈ $1,900–4,300 | ≈ ₹2,00,000–4,50,000 |

**[Recommendation]**
- Use **S1** from the pilot through to the first few hundred learners: about ₹2,700–3,000 a month.
- S0 is acceptable only for a **closed** pilot, with weekly backups of your own and acceptance of the
  pausing risk.
- Move to S2 when sign-ups approach the email cap (100/day) or the database compute is busy.

## 4. One-time and content-production costs (separate from hosting)

| Item | Estimate | Classification |
|---|---|---|
| Domain registration (first year) | $8–20 | Before the public launch |
| USB microphone (if recording narration) | ₹3,000–8,000 [Assumption] | Enhancement |
| AI tool subscriptions for content creation (personal; for example Claude Pro about $20/month; an image tool $10–30; TTS $5–22) | $0–70/month while producing content | Optional. Already partly in place [Stated] |
| Legal review (trademark name, employment/IP question, privacy notice) | Get quotes. Varies widely | **Before launch** (L-01, L-02) |
| Independent security review / penetration test | Get quotes | Enhancement |
| Your time (content about 175–265 h; application build about 120–200 h) | — | [Assumption] |

## 5. Why video drives cost

If videos were served from Supabase Storage:

| Scenario | Video transfer | Overage beyond 250 GB at $0.09/GB |
|---|---|---|
| S1 (100 active learners) | ≈ 110 GB | $0 (within quota) |
| S2 (1,000 active) | ≈ 1,100 GB | ≈ **$77/month** |
| S3 (10,000 active) | ≈ 11,000 GB | ≈ **$970/month** |

Supabase Storage also has no adaptive streaming or captions player. **Recommendation:** host video on
a video platform from the start (decision D-07), and keep the master files in your own backed-up
storage.

## 6. Cost controls (Before launch)

- Supabase **spend cap** on; usage alerts read monthly.
- Netlify usage notifications; avoid unnecessary production deploys (each costs credits).
- Images compressed (WebP or SVG); no large files in the app bundle.
- Re-check this estimate at 100, 500 and 2,000 learners.

## 7. Maintenance plan (independent)

| Task | Frequency | Classification |
|---|---|---|
| Check monitoring, errors and usage | Weekly (5 minutes) | Before launch |
| Backup run and spot-check; restore test | Weekly / quarterly | Before launch |
| Dependency and security updates | Monthly | Before launch |
| Content accuracy review | Quarterly | Before launch |
| Credential and access review (MFA, sessions, keys) | Quarterly | Enhancement |
| Re-read vendor terms and prices | Every 6 months | Enhancement |

## 8. What is already in place versus required

| Item | Classification |
|---|---|
| Netlify site, build configuration | In place |
| Supabase Development and Production projects | In place |
| Supabase Pro (Production), spend cap | Before launch |
| Custom SMTP | Before launch |
| Video platform choice | Before launch |
| Custom domain | Before the public launch (Enhancement for the pilot) |
| Monitoring, scheduled backups, restore test | Before launch |
| Paid streaming, error tracking, compute upgrades | Enhancement |
| Dedicated servers, organisational hosting | N/A now |

## 9. Sources (pricing, accessed December 2026 by web search; indicative only)

- [Supabase pricing](https://supabase.com/pricing)
- [Supabase: about billing](https://supabase.com/docs/guides/platform/billing-on-supabase)
- [Supabase: billing FAQ](https://supabase.com/docs/guides/platform/billing-faq)
- [Netlify pricing](https://www.netlify.com/pricing/)
- [Netlify: credit-based pricing plans](https://docs.netlify.com/manage/accounts-and-billing/billing/billing-for-credit-based-plans/credit-based-pricing-plans/)
- [Netlify changelog: credit-based plans](https://www.netlify.com/changelog/netlify-pricing-update-introducing-credit-based-plans/)
- [Resend pricing](https://resend.com/pricing)
- [Resend: new free tier](https://resend.com/blog/new-free-tier)
