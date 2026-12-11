# Phase 2: database security hardening (review pack)

**Status: written and tested locally. NOT applied to any Supabase project.**

| File | Purpose |
|---|---|
| `migrations/202612110001_phase2_security_hardening.sql` | The migration |
| `tests/phase2_security_tests.sql` | 65 security checks. Runs in one transaction and ends in `ROLLBACK` (development project only) |
| `rollback/202612110001_phase2_security_hardening_down.sql` | Rollback script |

## 1. How the single administrator is enforced

The address is fixed in one function, `public.admin_email()`, which returns
`jaykaransingh9388@gmail.com`. Changing the administrator therefore needs a new migration.
Five layers of protection build on it:

| Layer | What it does |
|---|---|
| `is_designated_admin(user)` | True only if the account's email is **exactly** that address (case-insensitive), the email is **verified**, and the account isn't soft-deleted. Plus-aliases (`+x@`) and dot variants are not matched. |
| `current_user_is_admin()` (used by every policy) | Requires **both** an `admin` role row **and** `is_designated_admin`. A forged role row on its own grants nothing. It's checked on every request, so losing admin takes effect immediately, even with an old login token. |
| `user_roles_enforce_single_admin` trigger | Refuses any insert or update that gives `admin` to an account other than the designated one. This applies to every writer: the browser, the service role, the SQL Editor and the dashboard table editor. |
| `user_roles_single_admin_idx` unique index | At most one `admin` row can exist. |
| No write access to `user_roles` | No signed-in user can change roles from the app, the admin included. That means the admin can't grant admin to anyone else or remove their own admin role by accident. |

The role is maintained automatically:

| Event | Result |
|---|---|
| Designated email signs up (not yet verified) | `learner` |
| Designated email verifies | promoted to `admin` |
| Admin account changes its email to another address | demoted to `learner` |
| Admin account soft-deleted | demoted |
| Any other account | always `learner` |

## 2. Every policy after Phase 2

"Admin" below always means `current_user_is_admin()` as defined above. Grants (section 3)
are a second, separate barrier: an operation must be allowed by **both** a grant and a policy.

| Table | Policy | Who / operation | Rule |
|---|---|---|---|
| `profiles` | `profiles_select_self_or_admin` (kept) | signed in: read | Own profile; admin reads all |
| | `profiles_update_self_or_admin` (kept) | signed in: update | Own profile (admin: any). Only `display_name` and `avatar_url` can change (column grant) |
| `user_roles` | `roles_select_self_or_admin` (kept) | signed in: read | Own role; admin reads all |
| | `roles_admin_manage` | **removed** | Roles can no longer be changed from the app |
| `courses`, `modules`, `lessons` | `*_read_published` (kept) | everyone: read | Published items whose parents are published too; admin reads drafts |
| | `*_admin_manage` (kept) | admin: write | Admin only |
| `quizzes` | `quizzes_read_published` (new) | everyone: read | Published quiz in a published course (and published lesson, if it's a lesson quiz) |
| | `quizzes_admin_manage` (new) | admin: write | Admin only |
| `quiz_questions`, `quiz_options` | `*_read_published` (new) | everyone: read | Belong to a published quiz |
| | `*_admin_manage` (new) | admin: write | Admin only |
| `quiz_answer_keys` | `quiz_answer_keys_admin_only` (new) | admin only | **Visitors and learners can't read correct answers at all** |
| `lesson_progress` | `progress_select_own_or_admin` (kept) | signed in: read | Own rows; admin reads all |
| | `progress_insert_own`, `progress_update_own` | **removed** | Learners write only through `start_lesson` and `complete_lesson` |
| | `progress_admin_read` | **removed** | Duplicate of the select policy |
| `quiz_attempts` | `quiz_select_own_or_admin` (kept) | signed in: read | Own attempts; admin reads all |
| | `quiz_insert_own` | **removed** | Scores are written only by `submit_quiz` |
| | `quiz_admin_read` | **removed** | Duplicate of the select policy |
| `certificates` | `certificates_read_own_or_admin` (kept) | signed in: read | Own certificates; admin reads all |
| | `certificates_admin_manage` | **removed** | Replaced by the row below |
| | `certificates_admin_revoke` (new) | admin: update | Admin can set only `revoked_at` and `revoked_reason`. Nobody, the admin included, can create a certificate by hand |

## 3. Grants

Supabase normally gives the `anon` and `authenticated` roles ALL privileges on every public
table, so RLS was the only barrier. Phase 2 removes those privileges and grants only the
following:

| Role | Can do |
|---|---|
| `anon` (not signed in) | Read courses, modules, lessons, quizzes, questions, options. Nothing else: no profiles, progress or answer keys |
| `authenticated` (signed in) | Same reads, plus: read own profile, role, progress, attempts and certificates; update own name and avatar. Content and answer-key writes are granted but the policies limit them to the admin |
| Functions | Each function is closed to everyone, then opened only as listed in section 4 |

## 4. Functions the app will call (`supabase.rpc`)

All of them run with owner rights, take the caller from `auth.uid()`, and check the rules
before writing anything.

| Function | Who | What it checks |
|---|---|---|
| `start_lesson(lesson_id)` | signed in | Lesson and its module and course are published. Never downgrades a completed lesson |
| `complete_lesson(lesson_id)` | signed in | Same, then runs the certificate check |
| `submit_quiz(quiz_id, answers)` | signed in | Quiz is published; every question and option belongs to it; attempt limit; at most 10 attempts an hour. **Scores in the database.** Returns correct answers and explanations **only when the attempt passes** |
| `issue_certificate_if_eligible(course_id)` | signed in | Course is published, has at least one published lesson, every published lesson is completed, and every published quiz has a passing attempt recorded by `submit_quiz`. Issues once, and never re-issues a revoked certificate |
| `verify_certificate(code)` | anyone | Returns only the code, name, course, date and valid/revoked status |
| `admin_list_learners()` | admin | Learner emails and progress counts. Raises an error for anyone else |

## 5. Impact on existing users and data

| Area | Impact |
|---|---|
| **Existing users** | No accounts are deleted and no passwords or sessions change. Everyone stays signed in. |
| **Admin role** | Any account currently `admin` that isn't the verified designated email is **demoted to learner**. The migration prints how many. If the designated account already exists and is verified, it's promoted. If it isn't registered yet, it becomes admin as soon as it signs up and verifies. |
| **Display names** | Profiles with an empty name are filled from the `full_name` saved by the original app. |
| **Self-reported progress** | Existing `lesson_progress` rows are **kept and still count** towards certificates. The app never wrote progress, so any existing rows came from direct API calls or testing. Check with pre-flight query 4 and clear them if needed. |
| **Self-reported quiz attempts** | Kept, but **never count** towards a certificate (they have no `quiz_id`). |
| **Existing certificates** | Kept, and name and course title are back-filled. |
| **The Phase 1 app** | Unaffected. It only reads `profiles.display_name` and `user_roles.role`, which are still allowed. |
| **Other tables or functions you added yourself** | Untouched. Grants are changed only on the tables and functions named in the migration. |
| **Downtime** | None expected. The migration runs in one short transaction. |

## 6. Pre-flight checks (read-only, run in the SQL Editor first)

```sql
-- 1. Who holds admin today, and is the designated account registered and verified?
select u.email, r.role, u.email_confirmed_at
from public.user_roles r join auth.users u on u.id = r.user_id
where r.role = 'admin' or lower(u.email) = 'jaykaransingh9388@gmail.com';

-- 2. Which migrations are recorded (if you use the Supabase CLI)?
select version from supabase_migrations.schema_migrations order by version;

-- 3. Current table grants for the browser roles
select grantee, table_name, string_agg(privilege_type, ', ' order by privilege_type)
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated')
group by 1, 2 order by 2, 1;

-- 4. Learner records that already exist (all self-reported before Phase 2)
select 'lesson_progress' as t, count(*) from public.lesson_progress
union all select 'quiz_attempts', count(*) from public.quiz_attempts
union all select 'certificates', count(*) from public.certificates;
```

## 7. Recommended apply procedure (when approved)

1. Run the pre-flight checks and keep the output.
2. Apply the migration to a **development** project, using the CLI (`supabase db push`) or by pasting the whole file into the SQL Editor.
3. Run `tests/phase2_security_tests.sql` there. Every line should say `PASS`, ending with `ALL PHASE 2 SECURITY TESTS PASSED`.
4. Check the Phase 1 site against the development project: sign up, verify, sign in, reset the password, and confirm that only the admin sees the Admin link.
5. Take a production backup (Dashboard → Database → Backups), then apply to production.
6. Run pre-flight query 1 again. The only `admin` row should be `jaykaransingh9388@gmail.com`.

## 8. Rollback plan

| Situation | Action |
|---|---|
| Migration fails part-way | Nothing to do: it runs in one transaction, so a failure changes nothing. |
| Problems after applying | Run `rollback/202612110001_phase2_security_hardening_down.sql` in one go. It restores the schema, policies, grants and functions to exactly their pre-Phase-2 state. Tested locally: the schema after rollback is identical to the original. |
| Worst case | Restore the backup taken in step 5 of the apply procedure. |

The rollback **permanently deletes** quizzes, questions, options and answer keys, the links between
attempts and quizzes, and the certificates' name, title and revocation details. It does **not**
re-promote demoted accounts, which is intentional. Because it also restores the original open
policies, learners could once again write their own progress and quiz scores.

## 9. How this was tested

These checks ran on PostgreSQL 16 with a Supabase-like setup (roles `anon`, `authenticated` and `service_role`,
`auth.users`, `auth.uid()`, and Supabase's default grants). They didn't run on Supabase itself.

| Test | Result |
|---|---|
| Applied over existing data (a wrongly promoted admin, names from the old app, a self-reported score) | Wrong admin demoted, designated admin promoted, names back-filled |
| Fresh project: designated email signs up | `learner` until verified, then `admin`. Plus-alias and dot-alias addresses stay `learner` |
| Migration applied twice | Succeeds |
| 65 security checks | All pass |
| Migrate, test and roll back, twice | Each rollback produced a schema identical to the original |

Still to confirm on a real Supabase **development** project:
- the trigger on `auth.users` can be created and dropped with your project's permissions;
- Supabase Auth's own writes (sign-up, verification, email change) fire the role sync as expected.
