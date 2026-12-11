# Phase 2: database security hardening (review pack)

**Status: written and tested locally only. NOT applied to any Supabase project,
including production. No production records or administrator permissions have changed.**

| File | Purpose |
|---|---|
| `migrations/202612110001_phase2_security_hardening.sql` | The migration |
| `tests/phase2_security_tests.sql` | 82 security checks. Runs in one transaction that ends in `ROLLBACK` (development project only) |
| `rollback/202612110001_phase2_security_hardening_down.sql` | Rollback script. It has its own `BEGIN`/`COMMIT`, so it is all-or-nothing |

---

## 1. How the single administrator works

### Identity is the Supabase account UUID, held in a database allowlist

Admin access is decided by **one row** in `public.admin_allowlist`. The row holds the
account's Supabase UUID (`auth.users.id`) and nothing else identifies the admin.

| Who can add or remove that row | How |
|---|---|
| **Database owner only** (the `postgres` role: SQL Editor, `psql`, migrations) | `select public.bootstrap_admin('<uuid>');` and `select public.revoke_admin('<uuid>', 'reason');` |
| Visitors, learners and **the admin themself** | No: no table permissions and no permission to run those functions |
| The `service_role` key (server key) | No: explicitly excluded, so a leaked server key can't change who is admin |

### The email is a safety check, never the source of access

The allowlisted UUID only counts while that account is still the **verified**
`jaykaransingh9388@gmail.com` (exact match ignoring case; plus-aliases and dot variants don't count;
the account must not be deleted). In detail:

- `current_user_is_admin()`, used by every security policy, requires **both** that the caller's UUID is in the allowlist **and** that the email safety check passes.
- `bootstrap_admin(uuid)` and the allowlist's own trigger **refuse** any UUID whose account fails the email check. So even the owner can't allowlist the wrong account by mistyping a UUID.
- An email match **on its own grants nothing**. If someone else ever obtained the address on another account, that account would still not be admin.

### The admin flag in the browser is display-only

The website reads `user_roles.role` to decide whether to show the Admin link.
`user_roles` is now a **mirror** that triggers keep in step with the allowlist, so editing it
gives nothing: a trigger refuses `admin` for any account that isn't allowlisted, and all
data access goes through `current_user_is_admin()` in the database.

### Safeguards

| Safeguard | Effect |
|---|---|
| Unique index on `admin_allowlist` | At most **one** admin, ever |
| Unique index on `user_roles` (`role = 'admin'`) | At most one admin row in the mirror too |
| `admin_allowlist_validate` trigger | Only the verified designated account can be allowlisted, whoever is writing |
| `user_roles_enforce_single_admin` trigger | `admin` in `user_roles` is allowed only for the allowlisted UUID, whoever is writing (including the dashboard table editor) |
| `on_auth_user_updated_check_admin` trigger on `auth.users` | If the admin account's email changes, it becomes unverified, or it's soft-deleted, admin is **removed immediately**. It **never comes back by itself**: the owner must run `bootstrap_admin` again |
| Account deleted | Allowlist row is removed automatically (cascade) |
| Checked on every request | Revocation takes effect at once, even while an old login token is still valid |
| `admin_role_events` | Permanent log of every grant, revocation, automatic revocation and migration demotion, with the database role that made each change. Readable by the admin only |

### How the admin gets access

The migration handles the two states your project could be in:

| State when the migration runs | Result |
|---|---|
| The designated account is **already admin** (promoted by UUID as the original README described) and verified | **Carried over** into the allowlist automatically, so access continues without a gap |
| The designated account isn't admin yet, or hasn't signed up | **No admin** until the owner runs `bootstrap_admin(uuid)` (section 7, step 6) |
| Any **other** account holds admin | **Demoted to learner** and logged in `admin_role_events` |

---

## 2. Every policy after Phase 2

"Admin" always means `current_user_is_admin()`: UUID allowlisted **and** email check passed.
An operation needs **both** a table permission (section 3) **and** a policy to allow it.

| Table | Policy | Who / operation | Rule |
|---|---|---|---|
| `admin_allowlist` | `admin_allowlist_admin_read` (new) | admin: read | Admin can see the row. **Nobody writes from the app** |
| `admin_role_events` | `admin_role_events_admin_read` (new) | admin: read | Audit log. **Nobody writes from the app** |
| `profiles` | `profiles_select_self_or_admin` (kept) | signed in: read | Own profile; admin reads all |
| | `profiles_update_self_or_admin` (kept) | signed in: update | Own profile (admin: any). Only `display_name` and `avatar_url` can change |
| `user_roles` | `roles_select_self_or_admin` (kept) | signed in: read | Own role; admin reads all |
| | `roles_admin_manage` | **removed** | Roles can't be changed from the app, not even by the admin |
| `courses`, `modules`, `lessons` | `*_read_published` (kept) | everyone: read | Published items whose parents are published too; admin also reads drafts |
| | `*_admin_manage` (kept) | admin: write | Admin only |
| `quizzes` | `quizzes_read_published` (new) | everyone: read | Published quiz in a published course (and published lesson, if it's a lesson quiz) |
| | `quizzes_admin_manage` (new) | admin: write | Admin only |
| `quiz_questions`, `quiz_options` | `*_read_published` (new) | everyone: read | Belong to a published quiz |
| | `*_admin_manage` (new) | admin: write | Admin only |
| `quiz_answer_keys` | `quiz_answer_keys_admin_only` (new) | admin only | Visitors and learners can't read correct answers at all |
| `lesson_progress` | `progress_select_own_or_admin` (kept) | signed in: read | Own rows; admin reads all |
| | `progress_insert_own`, `progress_update_own` | **removed** | Written only by `start_lesson` and `complete_lesson` |
| | `progress_admin_read` | **removed** | Duplicate of the select policy |
| `quiz_attempts` | `quiz_select_own_or_admin` (kept) | signed in: read | Own attempts; admin reads all |
| | `quiz_insert_own` | **removed** | Written only by `submit_quiz` |
| | `quiz_admin_read` | **removed** | Duplicate of the select policy |
| `certificates` | `certificates_read_own_or_admin` (kept) | signed in: read | Own certificates; admin reads all |
| | `certificates_admin_manage` | **removed** | Replaced by the row below |
| | `certificates_admin_revoke` (new) | admin: update | Admin can set only `revoked_at` and `revoked_reason`. Nobody can create a certificate by hand |

## 3. Table permissions

Supabase normally gives the `anon` and `authenticated` roles **all** privileges on new public tables, which
leaves the security policies as the only barrier. Phase 2 removes those privileges and grants only the following:

| Role | Can do |
|---|---|
| `anon` (not signed in) | Read courses, modules, lessons, quizzes, questions and options. Nothing else |
| `authenticated` (signed in) | The same reads, plus: read own profile, role, progress, attempts and certificates; update own name and avatar. Content and answer-key writes are granted but the policies limit them to the admin |
| `service_role` | Unchanged, except that it can only **read** `admin_allowlist` and `admin_role_events`, and can't run `bootstrap_admin` or `revoke_admin` |
| Functions | Each function is closed to everyone, then opened only as listed in section 4 |

## 4. Functions

| Function | Who can run it | Purpose and checks |
|---|---|---|
| `bootstrap_admin(uuid)` | **database owner only** | Allowlists the account. Refuses if it isn't the verified designated email or another account is already admin. Safe to run twice |
| `revoke_admin(uuid, reason)` | **database owner only** | Removes admin and logs the reason |
| `start_lesson(lesson_id)` | signed in | Lesson, module and course are published. Never downgrades a completed lesson |
| `complete_lesson(lesson_id)` | signed in | Same checks, then the certificate check |
| `submit_quiz(quiz_id, answers)` | signed in | Quiz is published; every question and option belongs to it; attempt limit; at most 10 attempts an hour. **Scores in the database.** Shows correct answers only on a pass |
| `issue_certificate_if_eligible(course_id)` | signed in | Course has at least one published lesson; all published lessons completed; all published quizzes passed through `submit_quiz`. Issues once and never re-issues a revoked certificate |
| `verify_certificate(code)` | anyone | Returns only code, name, course, date and valid/revoked status |
| `admin_list_learners()` | admin | Learner emails and progress counts. Raises an error for anyone else |
| `current_user_is_admin()`, `lesson_is_published()`, `quiz_is_published()` | everyone | Return true/false only; the policies need them |
| Everything else (`admin_email`, `is_designated_admin`, trigger functions) | nobody | Used internally |

---

## 5. Impact on existing users and data

| Area | What happens |
|---|---|
| **User accounts** (`auth.users`) | Not modified. No account is deleted; passwords and sessions are untouched; everyone stays signed in. |
| **Administrator** | See section 1, "How the admin gets access": an existing verified designated admin is carried over, otherwise nobody is admin until `bootstrap_admin` runs, and any other admin is demoted. The migration prints exactly which of these happened. |
| **Profiles** | Not deleted. Profiles with an **empty** name get the `full_name` the original app saved. A new length limit (100 characters) applies only to future edits, so existing rows are never rejected. Learners can now edit only their name and avatar. |
| **Roles** (`user_roles`) | Unchanged for learners. New sign-ups are always `learner`. |
| **Lesson progress** | All rows **kept**. Learners can no longer write them directly. **Existing completed rows still count towards certificates.** The app never wrote progress, so any existing rows came from direct API calls or testing. Review them with pre-flight query 4 before going live. |
| **Quiz attempts** | All rows **kept**. Existing rows were self-reported, so they get no `quiz_id` and **never count** towards a certificate. New attempts are scored only by `submit_quiz`. |
| **Quiz content** | New tables, which start empty. |
| **Certificates** | All rows **kept**. Name and course title are filled in. Revocation fields are added, and nothing is revoked. |
| **The Phase 1 site** | Works unchanged. It reads `profiles.display_name` and `user_roles.role`, which are still allowed. |
| **Your own extra tables or functions** | Untouched. Only the objects named in the migration change. |
| **Downtime** | None expected. One short transaction. |

---

## 6. Pre-flight checks (read-only; run first and keep the output)

```sql
-- 1. The designated account: its UUID, whether it's verified, and its current role
select u.id as user_uuid, u.email, u.email_confirmed_at, r.role
from auth.users u left join public.user_roles r on r.user_id = u.id
where lower(u.email) = 'jaykaransingh9388@gmail.com';

-- 2. Every account that holds admin today (anything other than the row above will be demoted)
select u.id, u.email, u.email_confirmed_at
from public.user_roles r join auth.users u on u.id = r.user_id
where r.role = 'admin';

-- 3. Migration history (only if you use the Supabase CLI)
select version from supabase_migrations.schema_migrations order by version;

-- 4. Existing learner records (all self-reported before Phase 2)
select 'lesson_progress' as t, count(*) from public.lesson_progress
union all select 'completed lessons', count(*) from public.lesson_progress where status = 'completed'
union all select 'quiz_attempts', count(*) from public.quiz_attempts
union all select 'certificates', count(*) from public.certificates;
```

You can also find the UUID in **Dashboard → Authentication → Users**: click the user and copy its **UID**.

---

## 7. Exact execution instructions (only after your approval)

Do every step on a **development** Supabase project first. Production comes later, as a separate
approval.

**Step 1: Back up.** Dashboard → Database → Backups (or `pg_dump`). For a development project created
just for this, the backup is optional.

**Step 2: Pre-flight.** Run the queries in section 6 and keep the output.

**Step 3: Apply the migration.** Use one of these three methods.

- **A. SQL Editor.** Open Dashboard → SQL Editor → New query. Type `begin;` on the first line, paste the **entire** migration file below it, and type `commit;` on the last line. Click **Run**.
- **B. Supabase CLI.** Run `supabase link --project-ref <dev-project-ref>`, then `supabase db push`. The CLI applies each migration in its own transaction.
- **C. psql.** Use the connection string from Dashboard → Connect:
  ```bash
  psql "<dev connection string>" -v ON_ERROR_STOP=1 -1 -f supabase/migrations/202612110001_phase2_security_hardening.sql
  ```

**Expected result:** messages starting `Phase 2:` that say how many admins were carried over or
demoted, and how many existing rows were kept. With methods A and C, a single error means nothing was changed.

**Step 4: Run the tests.** Paste `supabase/tests/phase2_security_tests.sql` into the SQL Editor and
run it, or use:
```bash
psql "<dev connection string>" -v ON_ERROR_STOP=1 -q -t -f supabase/tests/phase2_security_tests.sql
```
**Expected result:** 82 lines starting `PASS`, ending with `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)`.
Everything is rolled back, so no test data remains.

**Step 5: Check the admin.** Run pre-flight query 1 again.
- If it shows role `admin`, the admin was carried over. Go to step 7.
- If it shows `learner`, go to step 6.

**Step 6: Allowlist the admin (only if needed).** The account must have signed up and **verified its
email** first. Replace the UUID with the one from pre-flight query 1:
```sql
select public.bootstrap_admin('00000000-0000-0000-0000-000000000000');
```
**Expected result:** `Administrator access granted to jaykaransingh9388@gmail.com (...)`.

**Step 7: Check the website** against the development project:
- sign up, verify the email and sign in;
- reset the password;
- only the admin account sees the Admin link.

**Step 8: Production.** Repeat steps 1 to 7 on production **only after a separate approval**, and always
take the backup in step 1 first.

---

## 8. Rollback plan

### When to use which

| Situation | Action |
|---|---|
| The migration reports an error | Nothing to do: with any of the three methods, a failure leaves the database unchanged |
| Problems after a successful migration | Run the rollback script (below) |
| Worst case, or the rollback itself won't run | Restore the backup taken in step 1 |

### Running the rollback

1. **Back up first** (Dashboard → Database → Backups).
2. Optionally export the admin audit log, which the rollback deletes:
   ```sql
   select * from public.admin_role_events order by id;
   ```
3. Run the script, using either method:
   - **SQL Editor.** Open a new query, paste the **entire** file `supabase/rollback/202612110001_phase2_security_hardening_down.sql`, and click **Run**. The file already contains `begin;` and `commit;`, so don't add your own.
   - **psql.** Don't use `-1`, because the file has its own transaction:
     ```bash
     psql "<connection string>" -v ON_ERROR_STOP=1 -f supabase/rollback/202612110001_phase2_security_hardening_down.sql
     ```
4. Check: `select to_regclass('public.admin_allowlist');` should return `null`. Pre-flight query 1 should show the admin still `admin`.

### What the rollback does

- **Restores** the schema, policies, permissions and functions to **exactly** their pre-Phase-2 state.
  If the CLI was used, it also removes Phase 2 from the migration history.
- **Keeps the current admin as admin.** Their `user_roles` row stays `admin`, which is what the old
  schema uses.
- **Keeps** all users, profiles, roles, lesson progress, quiz attempts and certificate rows.
- **Permanently deletes:**
  - the allowlist and the audit log;
  - all quizzes, questions, options and answer keys;
  - attempts' links to quizzes;
  - certificates' name, title and revocation fields.
- **Doesn't undo** admin demotions or back-filled names. Both are intentional.
- **Re-opens** the original weaknesses: learners can again write their own progress and quiz scores,
  and the admin can again change roles.

---

## 9. How this was validated

Tested on PostgreSQL 16 with a Supabase-like setup: the roles `anon`, `authenticated`, `service_role` and
`authenticator`; `auth.users` and `auth.uid()`; and Supabase's default permissions. Supabase itself has not been tested yet.

| Test | Result |
|---|---|
| Existing data; designated account registered but not yet admin; another account wrongly admin | Wrong admin demoted and logged; no admin until `bootstrap_admin`; after it, the designated account is admin |
| Existing data; designated account already admin; another account wrongly admin | Designated admin carried over without a gap; wrong admin demoted |
| Fresh project | Sign-up is `learner`; `bootstrap_admin` is refused before verification; **after verification it's still `learner`** until `bootstrap_admin` runs; deleting the account removes the allowlist row |
| 82 security checks | All pass in every scenario, including after re-applying and after rollback followed by re-migration |
| Migration applied twice | Succeeds; admin stays allowlisted |
| Migration applied SQL-Editor style (`begin; … commit;`) | Succeeds |
| Rollback, twice, on data with an allowlisted admin | Schema identical to a never-migrated database; admin kept; all user, profile, progress and attempt rows kept |
| Rollback forced to fail halfway | **Nothing changed**: the allowlist, triggers and policies were all still in place |

Still to confirm on a real Supabase **development** project (the test script covers both):
- the trigger on `auth.users` can be created with your project's permissions;
- Supabase Auth's own writes (sign-up, verification, email change) behave as expected.
