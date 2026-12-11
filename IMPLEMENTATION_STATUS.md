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
| Database hardening: single admin by Supabase UUID allowlist (owner-controlled), tightened grants, server-side quiz scoring | Phase 2: migration written and tested locally, **awaiting review; not applied** (see `supabase/PHASE2_REVIEW.md`) |
| Lessons in the database, lesson player, seed content | Phase 3 |
| Quiz and progress persistence | Phase 4 |
| Certificate generation and verification | Phase 5 |
| Admin console | Phase 6 |
| Security headers, production checklist, end-to-end tests | Phase 7 |
