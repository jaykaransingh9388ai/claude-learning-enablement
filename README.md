# Claude Learning Hub — React + Supabase starter

This is the first application scaffold for the general-purpose Claude Learning Hub.

## Included
- React + Vite application with React Router (`src/pages`, `src/auth`, `src/components`)
- Public pages: home, course catalogue, course preview pages
- Email/password registration with email verification (check-inbox screen, resend link, expired-link handling)
- Sign-in with friendly errors (including "email not verified" with a resend option)
- Complete password recovery: request a link → open it → choose a new password
- Protected learner dashboard and administrator-only page (`/admin`)
- Supabase client configuration using public environment variables
- Netlify build configuration (Node 22) and SPA redirect
- Initial Supabase schema migration

## Pages
| Path | Who | Purpose |
|---|---|---|
| `/`, `/courses`, `/courses/:slug` | Everyone | Public landing page and catalogue |
| `/signup`, `/login` | Signed-out visitors | Register and sign in |
| `/check-email` | Everyone | "Check your inbox" + resend verification |
| `/auth/callback` | Everyone | Target of the email-verification link |
| `/forgot-password` | Everyone | Request a password-reset link |
| `/reset-password` | Recovery link only | Target of the reset link: set a new password |
| `/dashboard` | Signed-in learners | Learner dashboard |
| `/admin` | Administrator | Admin console (placeholder) |

The admin page is hidden from other users in the interface, but **data access is enforced by Supabase Row Level Security**, never by the React code.

## 1. Create your Supabase project
In Supabase, create a project. In **Project Settings → API**, copy:
- Project URL
- Publishable key (or legacy anon/public key)

Do not use the service-role key in this frontend.

## 2. Configure local environment
Copy `.env.example` to `.env` and replace the placeholders:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

Then run:

```bash
npm install
npm run dev
```

## 3. Apply the database migration
In the Supabase SQL Editor, run the file `supabase/migrations/202612100001_initial_schema.sql`. Review the SQL and test the resulting policies before production use. The first registered account is not automatically an administrator; promote the one approved admin account manually using the controlled SQL procedure documented in the original architecture notes.

## 4. Configure authentication URLs
In Supabase **Authentication → URL Configuration**:
- Set the **Site URL** to your local development URL while testing, then to your Netlify URL after deployment.
- Add these to **Redirect URLs** (the app sends verification links to `/auth/callback` and reset links to `/reset-password`):
  - `http://localhost:5173/**`
  - `https://YOUR-SITE.netlify.app/**`
- In **Authentication → Sign In / Providers → Email**, keep **Confirm email** enabled.
- Configure a production SMTP provider before inviting external learners at scale (the built-in sender is heavily rate-limited).

If a redirect URL is not allow-listed, Supabase falls back to the Site URL; the app detects verification and recovery links arriving there and forwards them to the right page.

## 5. GitHub
`.env` files are ignored by `.gitignore`; only `.env.example` is committed. Commit `package-lock.json` so Netlify installs the same dependency versions.

## 6. Netlify
- Import the GitHub repository in Netlify.
- Build command: `npm run build` (already set in `netlify.toml`, which also pins Node 22)
- Publish directory: `dist`
- Add environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
- Deploy, then add the Netlify site URL to Supabase redirect allow-list.

## Current implementation boundary
This is not yet a finished learning management system. The catalogue and dashboard currently display preview learning paths from `src/data/courses.js`. Lesson content, course/module/lesson management, quizzes, progress persistence, certificate generation, admin screens, and the final database migration still need to be implemented and tested before production launch.

## Security checklist
- Enable Row Level Security on every table containing user or learning records.
- Restrict learner records to their owner.
- Restrict administrator operations to the one manually promoted admin account.
- Never expose service-role keys, database passwords, SMTP credentials, or private secrets in browser code or GitHub.
- Test with two learner accounts and one admin account before launch.
