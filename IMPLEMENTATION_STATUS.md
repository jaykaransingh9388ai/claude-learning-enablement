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
| Supabase project connection | Awaiting your project URL and public key in deployment configuration |
| Database hardening: single admin by Supabase UUID allowlist (owner-controlled), tightened grants, server-side quiz scoring | Phase 2: migration written and tested locally (Stage D local rehearsal Run 4 passed). **Not applied to any hosted project.** Stage D gates (2026-12-12): A1 and A2 closed; A3 package (revision 2) accepted; **now: read-only Development isolation checks N-1 to N-6 (consolidated 2026-12-12: N-1, N-2, N-3 and N-4c passed; N-4a pending (user-count conflict), N-4b review point, N-4d pending (log coverage), N-5 provisional pass (repository scope only), N-6 pending; no fail; A3 readiness report prepared); **A3 (read-only D1a/D1b) approved and executed by the owner 2026-12-12; result: PASS WITH DOCUMENTED OBSERVATION, subject to the owner's acceptance (checker B3 FAIL retained, on the `implicit` annotation only; D1b CSV `cd4634df…ea14`, 486 rows, supplied by the owner and inspected and checked (checker v2, offline) by the independent reviewer; report revision 2.4: local hashes verified; the CSV's `clh_env` rows support D1b having run on Development; the original D1a Development screenshot unavailable (evidence limitation; D1a location not independently established); A3 pending acceptance; outstanding items O-1 to O-9 in `supabase/review/STAGE_D_OUTSTANDING_ITEMS_REGISTER.md`; D1a screenshot and local hash outputs pending). A4 not ready: N-4, N-5 and N-6 open, and a separate `service_role` function-permission design decision is needed; A4 not approved****, then separate approval for A3 (read-only D1a/D1b), then separate approval for A4 (D2). Production untouched. See `supabase/review/STAGE_D_APPROVAL_CHECKLIST.md` |
| Lessons in the database, lesson player, seed content | Phase 3 |
| Quiz and progress persistence | Phase 4 |
| Certificate generation and verification | Phase 5 |
| Admin console | Phase 6 |
| Security headers, production checklist, end-to-end tests | Phase 7 |
