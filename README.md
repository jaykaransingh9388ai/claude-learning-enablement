# Claude Learning Hub — React + Supabase starter

This is the first application scaffold for the general-purpose Claude Learning Hub.

## Included
- React + Vite application
- Responsive landing and email/password authentication screens
- Supabase client configuration using public environment variables
- Sign-up, sign-in, sign-out and password-reset calls
- Learner dashboard shell and sample learning-path cards
- Netlify build configuration and SPA redirect
- Supabase migration folder placeholder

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
In Supabase Authentication URL Configuration:
- Set the Site URL to your local development URL while testing, then to your Netlify subdomain after deployment.
- Add both local and Netlify URLs to the Redirect URLs allow-list.
- Enable email confirmation.
- Configure a production SMTP provider before inviting external learners at scale.

## 5. GitHub
Create a private or public repository as appropriate. Upload the project files, but do not commit `.env`.

```bash
git init
git add .
git commit -m "Initial Claude Learning Hub app"
git branch -M main
git remote add origin YOUR_GITHUB_REPOSITORY_URL
git push -u origin main
```

## 6. Netlify
- Import the GitHub repository in Netlify.
- Build command: `npm run build`
- Publish directory: `dist`
- Add environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
- Deploy, then add the Netlify site URL to Supabase redirect allow-list.

## Current implementation boundary
This is an application starter, not a finished learning management system. The dashboard currently displays sample learning paths. Course/module/lesson management, quizzes, progress persistence, certificate generation, admin screens, and the final database migration still need to be implemented and tested before production launch.

## Security checklist
- Enable Row Level Security on every table containing user or learning records.
- Restrict learner records to their owner.
- Restrict administrator operations to the one manually promoted admin account.
- Never expose service-role keys, database passwords, SMTP credentials, or private secrets in browser code or GitHub.
- Test with two learner accounts and one admin account before launch.
