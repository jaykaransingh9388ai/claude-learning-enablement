# Phase 2: database security hardening (review pack)

> **Status:** written and validated **in a local PostgreSQL 16 environment only**.
> **Not applied** to any Supabase project, including production. No production
> records or administrator permissions have been changed. Nothing has been deployed or merged.
>
> **Wording used in this document:**
> - **"Validated locally"** means tested on PostgreSQL 16 with a Supabase-like setup that I built
>   myself: the roles `anon`, `authenticated`, `service_role` and `authenticator`; a minimal `auth.users`
>   table and `auth.uid()`; and Supabase's default permissions. It is **not** Supabase.
> - **"Supabase validation"** means the procedures in section 10. None of them has been run yet.

| File | Purpose |
|---|---|
| `migrations/202612110001_phase2_security_hardening.sql` | The migration |
| `tests/phase2_security_tests.sql` | 97 automated checks. One transaction ending in `ROLLBACK`. Development projects only |
| `rollback/202612110001_phase2_security_hardening_down.sql` | Rollback. It has its own `BEGIN`/`COMMIT`, reports the data it will discard, and checks its own result |
| `PHASE2_REVIEW.md` | This document |

Contents:
1. Administrator model
2. Policies
3. Table permissions
4. Functions
5. Impact on existing data
6. Read-only reports: pre-flight, legacy data and long names
7. Apply instructions
8. Rollback
9. Local validation results
10. Supabase validation procedure
11. Final validation checklist
12. Remaining risks and open decisions

---

## 1. Administrator model: Supabase UUID allowlist, controlled by the database owner

**Identity.** Admin access is decided by **one row** in `public.admin_allowlist`, keyed by the
account's Supabase UUID (`auth.users.id`).

**Who can change it.** Only the **database owner** (the `postgres` role: SQL Editor, `psql`,
migrations), with these two commands:
```sql
select public.bootstrap_admin('<uuid>');
select public.revoke_admin('<uuid>', '<reason>');
```
The following **can't** change it:
- visitors;
- learners;
- the admin themself;
- the **`service_role` server key**. It is explicitly denied, so a leaked server key can't change the admin.

**The email is only a safety check.** A UUID counts only while its account is still the **verified**
`jaykaransingh9388@gmail.com`: exact address ignoring case, account not deleted.
- `bootstrap_admin` refuses any other account, so a mistyped UUID can't create a wrong admin.
- The allowlist's own trigger refuses the same, even for direct inserts.
- An email match **alone never grants admin**. If another account obtained the address, it still wouldn't be admin.

**The admin check.** `current_user_is_admin()` is used by every policy. It requires an allowlisted UUID
**and** a passing email check. It runs on every request, so removing access takes effect immediately,
even while an old login token is still valid.

**The website's role flag is a mirror.** `user_roles.role`, which the website reads to show the
Admin link, is kept in step with the allowlist by triggers. A guard trigger refuses `admin` there for
any account that isn't allowlisted, whoever is writing, including the dashboard table editor.

**Removal.** Admin is removed automatically if the account's email changes, it becomes unverified,
or the account is soft-deleted or deleted. It **never returns by itself**: the owner must run
`bootstrap_admin` again.

**Limits and audit.**
- At most one row is allowed in `admin_allowlist`, and at most one `admin` row in `user_roles` (unique indexes).
- `admin_role_events` records every grant, revocation, automatic revocation and migration demotion, with the database role that made each change.

**Transition from the current state:**

| State when the migration runs | Result |
|---|---|
| The designated account is **already admin** and verified | Carried over into the allowlist, with no gap in access |
| The designated account isn't admin, or isn't registered | No admin until `bootstrap_admin(uuid)` runs (section 7, step 6) |
| Any **other** account holds admin | Demoted to learner and logged |

## 2. Policies after Phase 2

"Admin" means `current_user_is_admin()`. An operation needs **both** a table permission (section 3)
**and** a policy to allow it.

| Table | Policy | Rule |
|---|---|---|
| `admin_allowlist`, `admin_role_events` | `*_admin_read` (new) | Admin can read. **Nobody writes from the app** |
| `profiles` | `profiles_select_self_or_admin` (kept) | Read own profile; admin reads all |
| | `profiles_update_self_or_admin` (kept) | Update own profile (admin: any). Only `display_name` and `avatar_url` can change |
| `user_roles` | `roles_select_self_or_admin` (kept) | Read own role; admin reads all |
| | `roles_admin_manage` (**removed**) | Roles can't be changed from the app, not even by the admin |
| `courses`, `modules`, `lessons` | `*_read_published` (kept) | Everyone reads published items; admin also reads drafts |
| | `*_admin_manage` (kept) | Admin only |
| `quizzes`, `quiz_questions`, `quiz_options` | `*_read_published`, `*_admin_manage` (new) | Everyone reads published quizzes; admin manages |
| `quiz_answer_keys` | `quiz_answer_keys_admin_only` (new) | Admin only, including reading |
| `lesson_progress` | `progress_select_own_or_admin` (kept) | Read own rows; admin reads all |
| | `progress_insert_own`, `progress_update_own`, `progress_admin_read` (**removed**) | Written only by `start_lesson` and `complete_lesson`. `progress_admin_read` was a duplicate |
| `quiz_attempts` | `quiz_select_own_or_admin` (kept) | Read own attempts; admin reads all |
| | `quiz_insert_own`, `quiz_admin_read` (**removed**) | Written only by `submit_quiz`. `quiz_admin_read` was a duplicate |
| `certificates` | `certificates_read_own_or_admin` (kept) | Read own certificates; admin reads all |
| | `certificates_admin_manage` (**removed**) | Replaced by the row below |
| | `certificates_admin_revoke` (new) | Admin can set only `revoked_at` and `revoked_reason`. Nobody can create a certificate by hand |

## 3. Table permissions

Supabase normally gives `anon` and `authenticated` **all** privileges on new public tables. Phase 2
removes those privileges on the tables it touches and grants only the following:
- **`anon`:** read published content only.
- **`authenticated`:** the same, plus its own profile, role, progress, attempts and certificates, and editing its own name and avatar. Content writes are granted but limited to the admin by policy.
- **`service_role`:** only **read** access to the allowlist and audit log.
- **Sequence `admin_role_events_id_seq`:** Supabase's default privileges also give `anon`, `authenticated`
  and `service_role` USAGE, SELECT and UPDATE on every new sequence. Phase 2 revokes all of them: audit
  rows are written only by owner-run functions. (Added after the Stage 2 review; found by the privilege
  inspection for the post-migration checklist.)
- **Functions:** each is closed to everyone, then opened only as listed in section 4.

**Before Phase 2** (Supabase defaults, confirmed by pre-flight key `05_P4`): `anon` and `authenticated`
hold `SELECT, INSERT, UPDATE, DELETE, TRUNCATE, TRIGGER, REFERENCES` on all 8 original tables.
- `TRUNCATE` is not subject to RLS: a holder could empty a table outright if it could issue it.
  PostgREST exposes no TRUNCATE endpoint, so the realistic path is a leaked database login or a future
  SQL-executing function, but the grant should not exist.
- `TRIGGER` and `REFERENCES` are never needed by browser roles.
- `INSERT`, `UPDATE` and `DELETE` are limited only by RLS. The original insert-own policies on
  `lesson_progress` and `quiz_attempts` let any learner write their own progress, scores and attempts
  directly from the browser.

**After Phase 2** the exact matrix is checked by `supabase/reports/phase2_postmigration_verification.sql`
(section 7, step 4a).

## 4. Functions

| Function | Who | Purpose and checks |
|---|---|---|
| `bootstrap_admin(uuid)` | owner only | Allowlist the account. Refused unless it's the verified designated email and no other admin exists. Safe to run twice |
| `revoke_admin(uuid, reason)` | owner only | Remove admin; logged |
| `start_lesson`, `complete_lesson` | signed in | Published lessons only. `complete_lesson` also runs the certificate check |
| `submit_quiz(quiz_id, answers)` | signed in | Published quiz; answers must belong to it; attempt limit; at most 10 an hour. Scored in the database. Correct answers shown only on a pass |
| `issue_certificate_if_eligible(course_id)` | signed in | At least one published lesson; all published lessons completed; all published quizzes passed via `submit_quiz`. Issues once and never re-issues a revoked certificate |
| `verify_certificate(code)` | anyone | Code, name, course, date, and valid/revoked status only |
| `admin_list_learners()` | admin | Learner emails and progress counts |
| `current_user_is_admin`, `lesson_is_published`, `quiz_is_published` | everyone | True/false only, needed by the policies |

---

## 5. Impact on existing users and data

**No historical record is deleted.** Only the changes listed below modify existing rows.

| Area | Impact |
|---|---|
| `auth.users` | **Not modified.** Passwords and sessions untouched; nobody is signed out |
| Administrator | Carried over, waiting for `bootstrap_admin`, or demoted (section 1). Every change is logged and printed by the migration |
| Profiles: empty names | Filled from the `full_name` the original app stored, **only if it's 100 characters or fewer**. Longer ones are **skipped, not truncated**, and the count is printed |
| Profiles: names over 100 characters | **Not changed.** See section 6.3 for how they behave afterwards |
| Profiles: what learners can edit | Only `display_name` and `avatar_url` |
| `user_roles` | Unchanged except for the admin changes above. New sign-ups are always `learner` |
| Lesson progress | **All rows kept unchanged.** Learners can no longer write them directly. **Existing completed rows on published lessons still count towards certificates** (see section 6.2 and decision D1). The migration prints how many |
| Quiz attempts | **All rows kept unchanged.** They get `quiz_id = null`, so they **never** count towards certificates |
| Certificates | **All rows kept.** `recipient_name` and `course_title` are filled in from the profile and course. Nothing is revoked |
| Quiz content | New, empty tables |
| Phase 1 website | Works unchanged |
| Downtime | None expected; one short transaction |

---

## 6. Read-only reports (run before applying, and keep the output)

Every query in this section only reads data. All of them work **before** the migration; 6.2-C also works after it.

### 6.1 Pre-flight

```sql
-- P1. The designated account: its UUID, verification and current role
select u.id as user_uuid, u.email, u.email_confirmed_at, u.deleted_at, r.role
from auth.users u left join public.user_roles r on r.user_id = u.id
where lower(u.email) = 'jaykaransingh9388@gmail.com';

-- P2. Every account that holds admin today (any other than P1 will be demoted)
select u.id, u.email, u.email_confirmed_at
from public.user_roles r join auth.users u on u.id = r.user_id where r.role = 'admin';

-- P3. Migration history (only if the Supabase CLI is used)
select version from supabase_migrations.schema_migrations order by version;

-- P4. Current table permissions for the browser roles
select grantee, table_name, string_agg(privilege_type, ', ' order by privilege_type)
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated')
group by 1, 2 order by 2, 1;
```

### 6.2 Legacy data report: progress, quiz attempts and certificates

```sql
-- L1. Summary
select 'lesson_progress (all)' as records, count(*) from public.lesson_progress
union all select 'lesson_progress completed', count(*) from public.lesson_progress where status = 'completed'
union all select 'quiz_attempts (all, self-reported)', count(*) from public.quiz_attempts
union all select 'certificates', count(*) from public.certificates;

-- L2. Every progress row, and whether it will count towards a certificate after Phase 2
select u.email, c.title as course, l.title as lesson, lp.status,
       lp.started_at, lp.completed_at, lp.last_viewed_at,
       (l.status = 'published' and m.status = 'published' and c.status = 'published') as lesson_published,
       (lp.status = 'completed' and l.status = 'published' and m.status = 'published'
        and c.status = 'published') as counts_towards_certificate
from public.lesson_progress lp
join auth.users u on u.id = lp.user_id
join public.lessons l on l.id = lp.lesson_id
join public.modules m on m.id = l.module_id
join public.courses c on c.id = m.course_id
order by u.email, c.title, m.sort_order, l.sort_order;

-- L3. Every quiz attempt. None counts towards a certificate after Phase 2
--     (it has no quiz_id; only attempts scored by submit_quiz count).
select u.email, qa.assessment_key, qa.score, qa.passed, qa.attempted_at,
       false as counts_towards_certificate
from public.quiz_attempts qa join auth.users u on u.id = qa.user_id
order by qa.attempted_at;

-- L4. Every certificate. They stay valid after Phase 2. Before Phase 2, only the admin
--     (by policy) or the service_role key could create them.
select u.email, c.title as course, ce.certificate_code, ce.issued_at
from public.certificates ce
join auth.users u on u.id = ce.user_id
join public.courses c on c.id = ce.course_id
order by ce.issued_at;

-- L5. Learners whose LEGACY progress alone would earn a certificate after Phase 2:
--     every published lesson of a published course is marked completed. (The quiz
--     tables start empty, so no quiz requirement applies until quizzes are published.)
with published_lessons as (
  select c.id as course_id, c.title, l.id as lesson_id
  from public.courses c
  join public.modules m on m.course_id = c.id
  join public.lessons l on l.module_id = m.id
  where c.status = 'published' and m.status = 'published' and l.status = 'published'
),
totals as (select course_id, title, count(*) as lessons from published_lessons group by 1, 2),
done as (
  select lp.user_id, pl.course_id, count(*) as completed
  from public.lesson_progress lp join published_lessons pl on pl.lesson_id = lp.lesson_id
  where lp.status = 'completed' group by 1, 2
)
select u.email, t.title as course, d.completed, t.lessons,
       exists (select 1 from public.certificates ce
               where ce.user_id = d.user_id and ce.course_id = d.course_id) as already_has_certificate
from done d
join totals t on t.course_id = d.course_id
join auth.users u on u.id = d.user_id
where d.completed = t.lessons
order by 1, 2;
```

**What can contribute to certificate eligibility after Phase 2:**

| Record | Contributes? |
|---|---|
| Completed progress on a published lesson (L2, `counts_towards_certificate = true`) | **Yes** |
| Progress on draft or archived lessons, or not completed | No |
| Any existing quiz attempt (L3) | **No, never** |
| Existing certificate (L4) | Already issued and stays valid; it isn't recalculated |

L5 lists the learners who would receive a certificate the next time `complete_lesson` or
`issue_certificate_if_eligible` runs for them. See **decision D1** in section 12. Phase 2 deletes or
changes none of these records.

### 6.3 Profile names longer than 100 characters

**How the `NOT VALID` limit behaves** (each point is checked by tests P1 to P6):
- **When it's added:** existing rows are **not checked**. A long name is kept exactly as it is, and the migration doesn't fail.
- **For new rows:** the limit applies to every newly inserted row. A sign-up with a long name is stored at 100 characters by `handle_new_user`, so sign-up is never blocked.
- **For existing rows:** it applies to **every later update of an existing row**, even one that changes only another column such as `avatar_url`. Such an update fails with SQLSTATE `23514` until the name is shortened.
- **Validation:** `alter table … validate constraint` fails while any long name exists. After that, it can be validated in a later migration.

```sql
-- N1. Existing names longer than 100 characters (kept unchanged by Phase 2)
select p.id, u.email, char_length(p.display_name) as length, left(p.display_name, 40) || '…' as starts_with
from public.profiles p join auth.users u on u.id = p.id
where char_length(p.display_name) > 100 order by length desc;

-- N2. Empty names whose sign-up full_name is over 100 characters (left empty by Phase 2)
select p.id, u.email, char_length(u.raw_user_meta_data ->> 'full_name') as full_name_length
from public.profiles p join auth.users u on u.id = p.id
where p.display_name = '' and char_length(btrim(coalesce(u.raw_user_meta_data ->> 'full_name', ''))) > 100;
```

**Recommended clean-up, which never changes anyone's details silently:**
1. Run N1 and N2 before applying. If both return no rows, nothing needs doing.
2. For each N1 row, ask the learner to choose a shorter name, or agree one with them. Don't truncate automatically.
3. Before any change, export the original value (the N1 output) to keep a record.
4. Apply the agreed name with a single reviewed `update`, run by the owner or by the learner in a profile screen (planned for a later phase).
5. Once N1 returns no rows, add a small follow-up migration: `alter table public.profiles validate constraint profiles_display_name_length;`
6. N2 learners simply have an empty name until they set one.

---

## 7. Apply instructions (only after your approval; development project first)

> **Development project = `claude-learning-hub-dev` (new), never `mxnwudtbfzytphxkcsvv`, which is PRODUCTION.**
> Follow `supabase/DEV_ENVIRONMENT_PLAN.md` (sections 2 and 6) for the development run; it adds a
> development-marker guard in front of every script.

1. **Back up.** Dashboard → Database → Backups, or `pg_dump`.
2. **Read-only reports.** Run sections 6.1, 6.2 and 6.3 (or `supabase/reports/phase2_preflight_report.sql`)
   and keep the output. Optionally run `supabase/reports/phase2_backfill_preview.sql`, which lists each
   empty profile name and what the migration will do to it (lengths only, no names).
3. **Apply the migration**, using one of these:
   - **SQL Editor:** a new query with `begin;` on the first line, the **entire** migration file, and `commit;` on the last line. Then click **Run**.
   - **Supabase CLI:** `supabase link --project-ref <dev-ref>`, then `supabase db push`.
   - **psql:**
     ```bash
     psql "<dev connection string>" -v ON_ERROR_STOP=1 -1 -f supabase/migrations/202612110001_phase2_security_hardening.sql
     ```

   **Expected:** `Phase 2:` messages giving the admin carry-over or demotions, back-filled names,
   long names, and legacy rows. Any error means nothing was changed.
4. **Automated tests** (development only, **never production**):
   ```bash
   psql "<dev connection string>" -v ON_ERROR_STOP=1 -q -t -f supabase/tests/phase2_security_tests.sql
   ```
   Or paste the file into the SQL Editor. **Expected:** about 97 `PASS` lines (P5 may report `SKIP` if long
   names exist), ending with `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)`.
4a. **Read-only verification:** run `supabase/reports/phase2_postmigration_verification.sql`. **Expected:**
   row 0 `OVERALL` = `PASS`; rows 1–18 `PASS`; compare INFO row 20 with the pre-flight counts. It checks:
   the exact table, column, sequence and function privileges for `anon`, `authenticated` and PUBLIC (no
   TRUNCATE, TRIGGER, REFERENCES or direct learner-record writes); `service_role` limits on the admin
   tables and functions; RLS on all 14 tables; the exact 22 policies; 14 triggers; single-admin indexes;
   admin consistency; and the name back-fill. Run it again after step 6.
5. **Check the admin:** run P1. If it shows `admin`, go to step 7.
6. **Allowlist the admin**, if needed. The account must have signed up and verified first:
   ```sql
   select public.bootstrap_admin('<uuid from P1>');
   ```
   **Expected:** `Administrator access granted to jaykaransingh9388@gmail.com (...)`.
7. **Supabase validation:** follow section 10.
8. **Production** only after a separate approval:
   - Repeat steps 1, 2, 3, 5 and 6.
   - **Don't run the automated test file on production.** It temporarily edits accounts and table settings inside a rolled-back transaction.
   - Instead, run the read-only post-checks in section 11, including the verification query from step 4a.

---

## 8. Rollback

### 8.1 What the rollback reverses: complete inventory

Taken from a PostgreSQL catalog comparison of a database before and after the migration:

| Phase 2 object | Count | How the rollback removes or restores it |
|---|---|---|
| Tables `admin_allowlist`, `admin_role_events`, `quizzes`, `quiz_questions`, `quiz_options`, `quiz_answer_keys` | 6 | `drop table`. Their 12 indexes, 19 constraints, 9 policies, 8 triggers and 1 identity sequence go with them |
| Column `quiz_attempts.quiz_id` (with its foreign key and index) | 1 | `drop column` |
| Columns `certificates.recipient_name`, `course_title`, `revoked_at`, `revoked_reason` | 4 | `drop column` |
| Index `user_roles_single_admin_idx` | 1 | `drop index` |
| Constraint `profiles_display_name_length` | 1 | `drop constraint` |
| Trigger `on_auth_user_updated_check_admin` (on `auth.users`) | 1 | `drop trigger` |
| Trigger `user_roles_enforce_single_admin` | 1 | `drop trigger` |
| Policy `certificates_admin_revoke` | 1 | `drop policy` |
| 19 new functions | 19 | `drop function` |
| Function `current_user_is_admin()` | replaced | Original definition restored |
| Function `handle_new_user()` | replaced | Original definition restored |
| Policies `roles_admin_manage`, `progress_insert_own`, `progress_update_own`, `progress_admin_read`, `quiz_insert_own`, `quiz_admin_read`, `certificates_admin_manage` | 7 removed | Re-created with their original definitions |
| Table, column and function permissions | changed | Restored to the pre-Phase-2 state |
| CLI migration-history row `202612110001` | 1 | Deleted if present, so the migration can be applied again |

**Built-in safeguards:**
- The rollback runs in **one transaction**.
- Before changing anything, it prints what it will discard, including a **warning if revoked certificates would show as valid again**.
- Before `COMMIT`, it **checks itself**: every Phase 2 table, index, column, constraint, trigger, policy and function must be gone, and every original policy and function restored. If not, it raises an error and **the whole rollback is undone**.

### 8.2 Schema restoration, data restoration and permanent data loss

| Category | Meaning | Items |
|---|---|---|
| **Schema restored exactly** | Structure, rules and permissions are back to their pre-Phase-2 state | Everything in 8.1. Locally, the catalog inventory, including function bodies, policy definitions and all permissions, and the `pg_dump` schema were **identical** to a never-migrated database |
| **Data kept unchanged** | Rows that exist before and after | `auth.users`, lesson progress, all quiz attempts (including database-scored ones), certificate rows, courses, modules and lessons. Locally, a before/after fingerprint of every row was identical |
| **Data changes NOT reversed** (deliberately) | Phase 2 edits that stay | Admin demotions; the bootstrapped admin **stays admin** (its `user_roles` row is `admin`); profile names back-filled from `full_name`. The rollback can't tell a back-filled name from one a learner later typed, so it never guesses |
| **Data restoration** | Getting back the exact pre-Phase-2 rows | Only possible by **restoring the backup** from section 7, step 1. The rollback script doesn't restore data |
| **Permanent data loss** | Deleted by the rollback; gone unless restored from backup | Admin allowlist; admin audit log; all quizzes, questions, options and answer keys; links between attempts and quizzes; certificates' name, title and **revocation** details (**revoked certificates become valid again**) |
| **Security after rollback** | Behaviour returns to before Phase 2 | Learners can again write their own progress and quiz scores; the admin can again change roles |

### 8.3 How to run the rollback (only after your approval, and never on production without one)

1. **Back up:** Dashboard → Database → Backups.
2. **Keep the records that will be lost** (read-only):
   ```sql
   select * from public.admin_role_events order by id;
   select id, user_id, course_id, certificate_code, revoked_at, revoked_reason
   from public.certificates where revoked_at is not null;
   ```
3. **Run the script**, using one of these:
   - **SQL Editor:** paste the **entire** rollback file and click **Run**. The file already contains `begin;` and `commit;`, so don't add your own.
   - **psql:** don't use `-1`, because the file has its own transaction:
     ```bash
     psql "<connection string>" -v ON_ERROR_STOP=1 -f supabase/rollback/202612110001_phase2_security_hardening_down.sql
     ```
4. **Expected output:** `Rollback will permanently delete …` messages, then
   `Rollback self-check passed: all Phase 2 objects removed, original policies and functions restored.`
   If you see `Rollback self-check failed, so nothing was changed: …`, the database is unchanged. Send me the message.
5. **Check:** `select to_regclass('public.admin_allowlist');` returns `null`, and pre-flight query P1 shows the admin still `admin`.
6. **To re-apply Phase 2 later:** follow section 7 again. Rollback followed by re-migration was validated locally, twice.

---

## 9. Local validation results (not Supabase)

| Check | Local result |
|---|---|
| Existing data: designated account not yet admin; another account wrongly admin; legacy progress and attempt; long names | Wrong admin demoted and logged; no admin until `bootstrap_admin`; 4 empty names filled; the 150-character `full_name` skipped (left empty); the existing 150-character name unchanged; legacy rows kept and reported |
| Existing data: designated account already admin | Carried over without a gap; other admin demoted |
| Fresh project | `learner` after sign-up and after verification; `bootstrap_admin` refused before verification; admin after `bootstrap_admin`; deleting the account removes the allowlist row |
| Automated suite (97 checks, including 6 self-tests of the test helper) | All pass in every scenario. P5 is correctly reported as `SKIP` where a legacy long name exists |
| The test helper can't produce a false PASS | Self-tests T1 to T6 show it rejects: a syntax error, a missing table, a statement that succeeds, the right SQLSTATE with the wrong message, and a test with no SQLSTATE or no message |
| Migration applied twice; SQL-Editor style (`begin; … commit;`) | Both succeed |
| Rollback, then re-migration, twice | Catalog inventory and schema dump identical to never-migrated; data as described in 8.2; suite passes after each re-migration |
| Rollback with an unknown leftover object | Self-check refused to commit; nothing changed |
| Rollback failing halfway | Nothing changed (catalog inventory identical) |
| Post-migration verification query | Before the migration: `FAIL` on 14 checks, listing every excess grant. After: all `PASS`, with and without a bootstrapped admin. Deliberate faults (TRUNCATE re-granted, sequence USAGE to anon, extra learner INSERT policy, `service_role` given `bootstrap_admin` or allowlist INSERT) each produce `FAIL`. The migration as first reviewed (without the sequence revoke) fails check 5 |

## 10. Supabase validation procedure (not yet run)

### 10.1 What local testing cannot prove

| # | Item | Why it needs real Supabase |
|---|---|---|
| S-1 | Creating and dropping the trigger on `auth.users` | `auth` belongs to Supabase's own role; permissions may differ from the local setup |
| S-2 | Sign-up through Supabase Auth runs `handle_new_user` | Supabase Auth writes `auth.users` as `supabase_auth_admin`, not as in local tests |
| S-3 | Email verification sets `email_confirmed_at` and keeps the account `learner` | Real verification links and Auth behaviour |
| S-4 | Email change (secure two-step confirmation) revokes admin when the change is **confirmed**, not when it's requested | Supabase keeps the pending address in other columns until confirmation |
| S-5 | Soft delete and hard delete through the Auth Admin API or dashboard | Real deletion behaviour of Supabase Auth |
| S-6 | Requests through the REST API (PostgREST) with real login tokens | Local tests imitate it with `SET ROLE` |
| S-7 | The `service_role` key really can't run `bootstrap_admin` or `revoke_admin` over the API | Real key and endpoint |
| S-8 | Removing admin takes effect immediately while the admin's token is still valid | Real token lifetime |
| S-9 | The project's actual default permissions, and the `postgres` role not being a superuser | Supabase-managed roles |
| S-10 | The automated suite itself runs in the Supabase SQL Editor | SQL Editor transaction handling |
| S-11 | GraphQL (`/graphql/v1`) exposes nothing beyond the permissions | Supabase's GraphQL extension |
| S-12 | Email delivery and rate limits | Supabase's mail service |

### 10.2 Preparation

- Use a **development** Supabase project with Phase 2 applied (section 7, steps 1 to 4).
- Run the Phase 1 website locally against it: `.env` holds the development URL and anon key; `npm run dev`; `http://localhost:5173/**` is allowed in the development project's Redirect URLs.
- Two test inboxes. Gmail delivers plus-addresses to the same inbox: `jaykaransingh9388+learner@gmail.com` for a learner, `jaykaransingh9388+moved@gmail.com` for the email-change test. **The plus-addresses are different accounts to Supabase and are never treated as the admin.**
- The default mail service sends only a few emails an hour. Space the steps out, or set up SMTP on the development project.
- In a terminal, set these. **Never paste keys into chat:**
  ```bash
  export SB=https://<dev-ref>.supabase.co
  export ANON=<dev anon key>
  ```
- Getting a user token:
  ```bash
  curl -s "$SB/auth/v1/token?grant_type=password" -H "apikey: $ANON" -H "Content-Type: application/json" \
    -d '{"email":"<email>","password":"<password>"}'
  ```
  Copy the `access_token` value into `TOKEN`.

**Check query** (read-only; run in the SQL Editor after every step):
```sql
select u.id, u.email, u.email_confirmed_at is not null as verified, u.deleted_at,
       r.role, (a.user_id is not null) as allowlisted
from auth.users u
left join public.user_roles r on r.user_id = u.id
left join public.admin_allowlist a on a.user_id = u.id
where u.email ilike 'jaykaransingh9388%' order by u.created_at;
select event, email, reason, actor, created_at from public.admin_role_events order by id desc limit 5;
```

### 10.3 Steps (record Pass or Fail for each)

| Step | Action | Expected result | Covers |
|---|---|---|---|
| V1 | `select tgname from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal;` | Lists `on_auth_user_created` and `on_auth_user_updated_check_admin` | S-1 |
| V2 | In the website, sign up with `jaykaransingh9388@gmail.com` (if it doesn't exist in the development project yet) | Check query: `verified = false`, `role = learner`, `allowlisted = false`; the profile has the name | S-2 |
| V3 | `select public.bootstrap_admin('<uuid>');` **before** verifying | Error: `… is not the verified designated administrator email.` | S-3 |
| V4 | Click the verification link | `verified = true`, still `learner` and not allowlisted | S-3 |
| V5 | `select public.bootstrap_admin('<uuid>');` | `Administrator access granted…`; event `granted`; the website shows **Admin** after a reload | — |
| V6 | As admin: `curl -s -X POST "$SB/rest/v1/rpc/admin_list_learners" -H "apikey: $ANON" -H "Authorization: Bearer $TOKEN"` | Returns learners with emails | S-6 |
| V7 | Sign up and verify `jaykaransingh9388+learner@gmail.com` | `learner`; no Admin link | S-2, S-3 |
| V8 | As the learner, try `rpc/admin_list_learners`; `PATCH /rest/v1/user_roles?user_id=eq.<learner uuid>` with `{"role":"admin"}`; `POST /rest/v1/lesson_progress`; `GET /rest/v1/quiz_answer_keys` | Errors `42501` / permission denied for the first three; `[]` for the last | S-6 |
| V9 | Without a token (anon key only): `GET /rest/v1/profiles`, `POST /rest/v1/rpc/bootstrap_admin` | Permission denied for both | S-6 |
| V10 | With the **service_role** key, from your own terminal only: `POST /rest/v1/rpc/bootstrap_admin` and `POST /rest/v1/admin_allowlist` | Permission denied for both | S-7 |
| V11 | As admin: `curl -X PUT "$SB/auth/v1/user" -H "apikey: $ANON" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d '{"email":"jaykaransingh9388+moved@gmail.com"}'` | Confirmation email(s) sent. **Before confirming:** still `admin` (email unchanged) | S-4 |
| V12 | Confirm the email change (both links, if secure email change is on) | Email is `…+moved@…`; `allowlisted = false`; role `learner`; event `revoked_automatically` | S-4 |
| V13 | With the **same, still-valid** admin token, repeat V6 | Error `Administrator access required.` | S-8 |
| V14 | Change the email back (as V11 and V12), then run the check query | Designated email verified again, but **still `learner`** (no automatic re-grant). Then `bootstrap_admin` again → admin | S-4 |
| V15 | `select public.revoke_admin('<uuid>', 'test');`, then V6 with the same token, then `bootstrap_admin` again | `learner` and the error at once; admin again after bootstrap | S-8 |
| V16 | Optional soft delete of a disposable account: Auth Admin API `DELETE /auth/v1/admin/users/<id>` with `{"should_soft_delete": true}` (service key) | If it was allowlisted: `allowlisted = false`, event `revoked_automatically` | S-5 |
| V17 | Hard delete: Dashboard → Authentication → Users → delete the designated account (development project) | Its allowlist, role and profile rows are gone; event `revoked`. Sign up and bootstrap again afterwards | S-5 |
| V18 | Run `tests/phase2_security_tests.sql` in the SQL Editor | `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)`; check query unchanged afterwards | S-9, S-10 |
| V19 | Optional: GraphQL query for `profilesCollection` with only the anon key | No data | S-11 |
| V20 | Website flows: sign-up, verification, sign-in, reset password; Admin link only for the admin | As in Phase 1 | S-12 |

---

## 11. Final validation checklist

| # | Check | Local | Supabase dev | Production |
|---|---|---|---|---|
| 1 | Four review files reviewed and approved by you | n/a | — | — |
| 2 | Migration applies cleanly (CLI, psql and SQL Editor style) | ✅ | ☐ | ☐ |
| 3 | Migration can be applied twice | ✅ | ☐ | n/a |
| 4 | Automated suite: 97 checks, helper self-tests included | ✅ | ☐ (V18) | **never run here** |
| 5 | Admin carry-over, demotion and bootstrap by UUID | ✅ | ☐ (V2–V5) | ☐ (P1 after apply) |
| 6 | An email match alone never grants admin; no automatic re-grant | ✅ | ☐ (V4, V14) | n/a |
| 7 | Email change and deletion revoke admin (through Supabase Auth) | simulated only | ☐ (V11–V17) | n/a |
| 8 | Immediate revocation with a still-valid token | simulated only | ☐ (V13, V15) | n/a |
| 9 | `service_role` can't change the admin (through the API) | ✅ (`SET ROLE`) | ☐ (V10) | n/a |
| 10 | Learners and anon can't write roles, progress, scores or certificates (through the API) | ✅ (`SET ROLE`) | ☐ (V8, V9) | n/a |
| 11 | Long names: kept unchanged, behaviour as in 6.3 | ✅ | ☐ (N1, N2) | ☐ (N1, N2 before apply) |
| 12 | Legacy data report reviewed and decision D1 made | n/a | ☐ | ☐ |
| 13 | Rollback: exact schema restore, data as in 8.2, re-migration works | ✅ | ☐ (optional rehearsal) | not planned |
| 14 | Rollback self-check and all-or-nothing behaviour | ✅ | ☐ (optional) | n/a |
| 15 | Backup taken immediately before apply | n/a | ☐ | ☐ |
| 16a | Verification query (step 4a): `OVERALL` = `PASS`; counts equal pre-flight | ✅ | ☐ | ☐ |
| 16 | Production post-checks (read-only): P1 shows a single `admin` = designated; `select count(*) from public.admin_allowlist` = 1; V1 trigger query; L1 counts unchanged | n/a | n/a | ☐ |

## 12. Remaining risks and open decisions

**Decisions needed from you:**

| # | Decision | Recommendation |
|---|---|---|
| D1 | Should legacy completed-lesson rows (6.2: L2, L5) count towards certificates? Phase 2 keeps and counts them today | If L5 returns rows, I recommend a follow-up migration that adds a `recorded_by` marker so only progress recorded by `complete_lesson` counts. **No historical row is changed or deleted** by that approach |
| D2 | What to do with names over 100 characters (6.3) | Follow the 6.3 clean-up; never auto-truncate |
| D3 | Admin email visible in the **public** repository | Make the repository private, or accept it. Turn on two-step verification on the Gmail account either way |
| D4 | Should courses without quizzes issue certificates (lesson completion only)? | Require at least one quiz per course before publishing, or accept completion-only certificates |
| D5 | Default `max_attempts` for quizzes | Set a limit (for example 3) on assessed quizzes, so the score can't be used to work out the answers |

**Remaining risks:**

| # | Risk | Mitigation |
|---|---|---|
| R1 | **Not yet validated on Supabase** (section 10.1) | Run section 10 on a development project before production |
| R2 | Single administrator: losing access to that account or its email locks out the admin console | Recovery is possible by the database owner (`bootstrap_admin`). Protect the Supabase account (two-step verification) and the database password |
| R3 | Whoever controls the Supabase dashboard account or the database password controls everything; database rules can't protect against that | Two-step verification on Supabase and GitHub; never share the database password or service key |
| R4 | Future tables in `public` still get Supabase's default "all" permissions | Every future migration must revoke and grant explicitly, as Phase 2 does. A later migration could change the default permissions |
| R5 | Lesson completion is on trust: a learner can call `complete_lesson` without reading | Certificates should depend on quizzes (D4) |
| R6 | The quiz score can leak information about answers over many attempts | Rate limit of 10 an hour already; set `max_attempts` (D5) |
| R7 | Rollback makes revoked certificates valid again and re-opens the old weaknesses | Prefer fixing forward; the rollback warns first; restore the backup if needed |
| R8 | Profiles with names over 100 characters can't be updated until shortened | 6.3 clean-up |
| R9 | Legacy progress may grant certificates (D1) | Review L5 before production |
| R10 | Soft-delete and email-change details depend on Supabase Auth behaviour | V11–V17 |
| R11 | Default mail service limits can delay verification and reset emails | Configure SMTP before inviting learners |
