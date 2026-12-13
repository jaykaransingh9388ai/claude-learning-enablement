# Implementation status

| Area | Status |
|---|---|
| React/Vite application with page routing | Done (Phase 1) |
| Public home, catalogue and course preview pages | Done (Phase 1) — preview data in `src/data/courses.js` |
| Email sign-up with verification, resend and expired-link handling | Done (Phase 1) |
| Sign-in with friendly error messages | Done (Phase 1) |
| Password recovery (request link → set new password) | Done (Phase 1) |
| Protected learner and admin routes (interface only) | Done (Phase 1) |
| Repo housekeeping (`.gitignore`, `.env.example`, lockfile, Node 22) | Done (Phase 1) |
| Netlify build and SPA routing | Included |
| Supabase project connection | Awaiting your project URL and public key in deployment configuration. **REQUIRES VERIFICATION (flagged 2026-12-13; statement retained, not updated):** this line dates from the initial commit (`0dd3b1e`, 2026-12-10) and is probably outdated. Owner-reported evidence from 2026-12-12 (`supabase/review/STAGE_D_A3_ISOLATION_CHECKS_RECORD.md`, N-1 and N-3; not independently verified by Claude): `VITE_SUPABASE_URL` is set to the Production project `mxnwudtbfzytphxkcsvv` in all four Netlify deploy contexts, and the live bundle contains the Production host. Not conclusive: the public key variable is only implied (N-1 notes that screenshots would need its value hidden), its presence in each context is not recorded, and a working connection from the live site has not been verified. To be confirmed by the owner (look-only, no values shared) before this line is changed |
| Database hardening: single admin by Supabase UUID allowlist (owner-controlled), tightened grants, server-side quiz scoring | Phase 2: migration written and tested locally (Stage D local rehearsal Run 4 passed). **Not applied to any hosted project.** Stage D gates (current, 2026-12-13): **done:** A1 and A2 closed; A3 **execution package** (revision 2) accepted; isolation checks N-1 to N-6 consolidated (as at 2026-12-12: N-1, N-2, N-3, N-4c passed; N-5 provisional, repository scope only; others open; since then N-4a, N-4b, N-4d and N-5 closed as O-3 to O-6, and N-6 remains open as O-7); A3 readiness report prepared; **A3 approved (A3 only) and executed by the owner on 2026-12-12** (read-only D1a then D1b on Development). **A3 CLOSED: formally accepted by the owner on 2026-12-12 as PASS WITH DOCUMENTED OBSERVATION** (checker v2 B3 FAIL retained, `implicit` note only; local SHA-256 outputs verified; D1b CSV `cd4634df…ea14`, 486 rows, independently checked, `clh_env` rows present; original D1a execution screenshot unavailable, a disclosed limitation; O-1 screenshot clarification resolved: Development, not Production; acceptance limited strictly to A3; see `supabase/review/STAGE_D_A3_RESULTS_REPORT.md` revision 2.6 §9). **A4/D2: NOT AUTHORISED**; prerequisites: O-3 (N-4a) and O-4 (N-4b) CLOSED, PASS, on the owner's acceptance and decision (2026-12-12); O-5 (N-4d logs) CLOSED, PASS WITH OBSERVATIONS, on the owner's acceptance (2026-12-13); O-6 (N-5) CLOSED, PASS, on the owner's Option C commitment (2026-12-13); summary: **O-1 to O-6 CLOSED; O-7 to O-9 OPEN** (O-7 in progress: step 7.1 CLOSED PASS, no personal access tokens, 2026-12-13; N-6, `service_role` design decision, pre-D2 repeats; `supabase/review/STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`), Stage C G1–G3 evidence limitations carried into the A4 readiness report; then a separate A4 approval. Production untouched. See `supabase/review/STAGE_D_APPROVAL_CHECKLIST.md` |
| Lessons in the database, lesson player, seed content | Phase 3 |
| Quiz and progress persistence | Phase 4 |
| Certificate generation and verification | Phase 5 |
| Admin console | Phase 6 |
| Security headers, production checklist, end-to-end tests | Phase 7 |
