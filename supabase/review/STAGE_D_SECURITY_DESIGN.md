# Stage D security design: Phase 2 plus future-object hardening (development only)

> **Version 2, 2026-12-12 (v1: commit `76f5623`). Design for review. Nothing here has been executed
> against any database, not even locally.**
> - **Sources:** the parts in `supabase/stage-d/` (see its `README.md`), assembled by
>   `scripts/build-dev-sql.sh stage-d` / `stage-d-rollback` with `--opt1=yes|no --opt2=yes|no`.
> - **Generated files for review:** `supabase/stage-d/generated/` (all four option combinations, both
>   directions). Hashes: `STAGE_D_HASH_REGISTER.md`.
> - **Tests:** `STAGE_D_TEST_PLAN.md`. **Approvals:** `STAGE_D_APPROVAL_CHECKLIST.md`.
>   **Changes from v1:** `STAGE_D_V2_CHANGELOG.md`.

## 1. In plain language

The database has two layers of protection.

1. **Permissions (grants)** say which kinds of action a role may perform on a table at all: read,
   add, change, delete, empty, lock.
2. **Row Level Security (RLS)** decides which rows a permitted action may touch: "only your own
   profile", "only published lessons".

Both must agree before anything happens. Some actions, though, ignore RLS completely:
- emptying a table (TRUNCATE);
- attaching code to it (TRIGGER);
- locking or maintaining it (MAINTAIN);
- referencing it (REFERENCES).

So those must never be granted to website visitors (`anon`) or signed-in learners
(`authenticated`).

Stage D does four things, all in **one transaction** (all or nothing):
1. **Checks the starting point exactly** (pre-flight). The database must be exactly what Stage C
   left; otherwise it stops before changing anything. It never "fixes" a difference.
2. **Applies the already-reviewed Phase 2 migration, unchanged:** a single administrator, quizzes,
   learner progress written only through checked functions, and exact permissions for every
   existing table and function.
3. **Closes the door for future objects.** Tables, sequences and functions created later by the
   `postgres` role in `public` start with **no** access for visitors and learners, so every future
   migration must grant access explicitly and visibly. Two further hardening steps are **your
   decision** (D-OPT-1, D-OPT-2; section 3a).
4. **Proves the result before committing.** If any permission is not exactly as designed, nothing
   is changed at all.

**Order inside the file** (`stage-d`):

| # | Part | Changes anything? |
|---|---|---|
| 1 | `begin;` and the development guard (marker, project reference, cluster identity) | No |
| 2 | `10_preflight_stage_c_state.sql`: exact Stage C state (section 3b) | No |
| 3 | Phase 2 migration, byte for byte as reviewed (`c23133c0…dbb`) | Yes |
| 4 | `20_restrict_future_object_defaults.sql` (mandatory) | Yes (defaults only) |
| 5 | `21_opt1_yes_apply.sql` **or** `21_opt1_no.sql` (a notice only) | Only if D-OPT-1 = yes |
| 6 | `22_opt2_yes_apply.sql` (only if D-OPT-2 = yes) | Only if D-OPT-2 = yes |
| 7 | `30_postcheck_stage_d_state.sql`: exact Stage D state, the same for every option | No |
| 8 | `41_assert_opt1_applied.sql` (only if D-OPT-1 = yes) | No |
| 9 | `42_assert_opt2_applied.sql` **or** `42_assert_opt2_declined.sql` | No |
| 10 | `commit;` | — |

## 2. Roles

| Role | Who | Changed by Stage D? |
|---|---|---|
| `anon` | Website visitor without sign-in (anon key) | Yes: exact grants (§3); no defaults for future objects |
| `authenticated` | Signed-in learner or administrator (JWT) | Yes: exact grants (§3); no defaults for future objects |
| `postgres` | SQL Editor, migrations; owner of all app objects | Only its **default privileges** (what it hands out on objects it creates later) |
| `service_role` | Server key (not used by the browser) | Phase 2 only: no access to change the administrator. Its defaults are not changed |
| `supabase_admin`, `supabase_auth_admin`, … | Supabase platform | **No** |

## 3. Current and proposed permissions

**Existing tables.**

| Table | Now (after C2) | After Stage D (Phase 2 section 7) | Why |
|---|---|---|---|
| `courses`, `modules`, `lessons` | anon, authenticated: SELECT | anon: SELECT; authenticated: SELECT, INSERT, UPDATE, DELETE | RLS lets only the administrator write. Admin content editing |
| `profiles` | authenticated: SELECT, UPDATE (whole row) | authenticated: SELECT; UPDATE of `display_name`, `avatar_url` only (column-level) | Learners can't change protected columns. **Removes the LOCK residual on `profiles` (F2)** |
| `user_roles` | authenticated: SELECT | authenticated: SELECT | Unchanged |
| `lesson_progress` | authenticated: SELECT, INSERT, UPDATE | authenticated: SELECT | Progress is written only by `start_lesson`/`complete_lesson`. **Removes the LOCK residual (F2)** |
| `quiz_attempts` | authenticated: SELECT, INSERT | authenticated: SELECT | Written only by `submit_quiz` (anti-cheating) |
| `certificates` | authenticated: SELECT | authenticated: SELECT; UPDATE of `revoked_at`, `revoked_reason` | Issued only by `issue_certificate_if_eligible`; admin may revoke |

**New tables.**

| Table | After Stage D |
|---|---|
| `quizzes`, `quiz_questions`, `quiz_options` | anon: SELECT; authenticated: SELECT, INSERT, UPDATE, DELETE (RLS: published for all, writes admin only) |
| `quiz_answer_keys` | authenticated: SELECT, INSERT, UPDATE, DELETE (RLS: administrator only) |
| `admin_allowlist`, `admin_role_events` | authenticated: SELECT (RLS: admin only); no write for anyone except via owner-run functions |
| `admin_role_events_id_seq` | none for the API roles |

- **Never, on any table:** TRUNCATE, REFERENCES, TRIGGER or MAINTAIN for `anon`/`authenticated`.
- **RLS:** on for all 14 tables.

**Functions.** Phase 2 section 9 revokes EXECUTE on all 22 functions from PUBLIC, `anon` and
`authenticated`, then grants only:

| Function | Granted to | Used by |
|---|---|---|
| `current_user_is_admin()`, `lesson_is_published(uuid)`, `quiz_is_published(uuid)` | anon, authenticated | RLS policies (evaluated as the caller); return a boolean only |
| `verify_certificate(text)` | anon, authenticated | Public certificate check page |
| `start_lesson`, `complete_lesson`, `issue_certificate_if_eligible`, `submit_quiz`, `admin_list_learners` | authenticated | The app (`supabase.rpc`); each checks the caller inside |
| All others: trigger functions, `bootstrap_admin`, `revoke_admin`, validators | nobody (owner only) | Triggers fire regardless of EXECUTE; admin changes need the database owner |

This is **not** a blind revoke. Trigger functions keep working because PostgreSQL checks EXECUTE
on a trigger function only when a trigger is created, never when it fires. Sign-up is covered by
test D3-6.

- **SECURITY DEFINER:** all 17 of them pin `search_path = ''` and are owned by `postgres`. The
  post-check asserts it for every function.
- **D-OPT-2** may also pin `set_updated_at()` (risk F8; section 3a).

**Future objects (default privileges of `postgres`).**

| Object type | Now (C1/C3 observed) | Proposed | How |
|---|---|---|---|
| Tables in `public` | anon, authenticated: TRUNCATE, REFERENCES, TRIGGER, MAINTAIN | nothing | `alter default privileges for role postgres in schema public revoke all on tables from anon, authenticated` |
| Sequences in `public` | nothing (owner only) | nothing | Same statement for sequences: no change, but the result no longer depends on it |
| Functions in `public` (schema level) | nothing for anon/authenticated | nothing | Same for functions |
| Functions, any schema (role-wide) | PUBLIC EXECUTE (PostgreSQL built-in) | no PUBLIC EXECUTE (**D-OPT-1**) | `alter default privileges for role postgres revoke execute on functions from public` |
| Schema `public` | anon, authenticated: USAGE, no CREATE | unchanged; asserted | USAGE is needed by the REST API |

**Migration role.** Every future migration runs as `postgres`, because the defaults above apply
only to objects `postgres` creates. Each migration must grant what it needs explicitly and end with
the same kind of post-check. `30_postcheck_stage_d_state.sql` is the template.

## 3a. The two optional decisions (neither is ever applied silently)

| | D-OPT-1: no PUBLIC EXECUTE on future functions | D-OPT-2: pin `set_updated_at()` search_path |
|---|---|---|
| Statement | `alter default privileges for role postgres revoke execute on functions from public;` (role-wide: every schema) | `alter function public.set_updated_at() set search_path = '';` |
| Build option | `--opt1=yes` / `--opt1=no` | `--opt2=yes` / `--opt2=no` |
| If **approved** | Statement (part 21) **and** its check (part 41) are in the file. The rollback checks it before and after, and **keeps** it (future-object default) | Statement (part 22) and its check (part 42 "applied") are in the file. The rollback checks it before, then **resets** it (part 53) so the function is exactly as Stage C left it |
| If **declined** | Neither the statement nor any check of it is in the file; part 21 only prints a notice. Other checks are unchanged | No statement. Part 42 "declined" checks that the function is still unchanged, so it cannot be applied by accident |
| Benefit | Future functions start closed even if a migration forgets to revoke | Defence in depth; behaviour unchanged (`now()` is in `pg_catalog`) |
| Cost or risk | Affects functions `postgres` creates in **any** schema (F13): each needs an explicit grant | None found |
| Recommendation | Approve, after local test L3 | Approve (low value, no risk) |

The builder refuses to run without both options stated, so no default is assumed. Each option is
in the output file name: `stage-d-opt1<yes|no>-opt2<yes|no>-<ref>.sql`.

## 3b. Pre-flight: the exact starting state it requires

`10_preflight_stage_c_state.sql` refuses (with every difference listed) unless **all** of these
hold. Nothing is normalised. **Scope:** privilege checks are exact for `PUBLIC`, `anon` and
`authenticated` only (the roles a browser request can act as). They do not prove other roles'
privileges (`postgres`, `service_role`, platform roles) are exact. See `STAGE_D_ACL_COVERAGE.md`.
v3 (ACL-1 to ACL-3) adds ownership checks P1b/Q1b, the `service_role` check Q11 in part 30 (SELECT
only on the 2 admin tables, nothing on their sequence, no EXECUTE on `bootstrap_admin`/`revoke_admin`)
and success notices that name the roles covered. v4 extends Q11 to `service_role`'s column
privileges on the 2 admin tables (direct, PUBLIC and through role membership; Q11c, Q11d) and rejects
any grant option (Q11a, Q11b, Q11c, Q11d); see `STAGE_D_ACL_COVERAGE.md` §5a.
v4.4 does two more things (`STAGE_D_ACL_COVERAGE.md` §5b):
- it rejects grant options held by `anon` or `authenticated` (P3, P5, Q2, Q3 and Q5; P4 and Q4 already allowed no entry);
- it adds Q11e: no privilege on the 5 admin objects for any role `service_role` is a member of, including memberships usable only through SET ROLE.

| Check | Required |
|---|---|
| Role | `current_user` is `postgres` (the SQL Editor role) |
| Marker and cluster | The development guard runs first, in the same transaction: marker present, reference `efvgqmkjscwwmosathan`, cluster identifier matches |
| P1 relations | Exactly the 8 Stage C tables; no view, sequence or Phase 2 object |
| P1b owners (v3) | Every relation in `public` owned by `postgres` |
| P2 functions | Exactly 3, owned by `postgres`: `current_user_is_admin()` and `handle_new_user()` SECURITY DEFINER with `search_path=""`; `set_updated_at()` invoker with no setting |
| P2b definitions | md5 of each full definition equals the Stage C reference (`21c04920…`, `cec40ff5…`, `4d6804d5…`) |
| P3 table grants | For `anon`, `authenticated` and PUBLIC only: exactly the 15 explicit privileges (nothing more, nothing less). Other grantees are not checked |
| P4 column grants | None |
| P5 function EXECUTE | For `anon`, `authenticated` and PUBLIC only, exactly: `current_user_is_admin()` to `anon` and `authenticated`; `handle_new_user()` and `set_updated_at()` to PUBLIC |
| P6 RLS and policies | RLS on all 8 tables; exactly the 19 initial policies |
| P7 `auth.users` triggers | Exactly `on_auth_user_created` → `public.handle_new_user`, enabled |
| P7b `public` triggers | Exactly the 3 `*_set_updated_at` triggers, enabled |
| P7c schema `public` | No CREATE for `anon`, `authenticated` or PUBLIC |
| P8 future-object defaults | Exactly `dxtm-defaults` (first run), or exactly `restricted` (only after a Stage D rollback). Anything else, for example Supabase's full defaults, is refused |
| P9 data | No account in `auth.users` and no row in any of the 8 tables |

The same file is the **final** check of the rollback, so a rollback must return to exactly this
state.

## 4. Application impact

| Area | Impact |
|---|---|
| Visitors | Unchanged: published courses, modules, lessons and quizzes; certificate verification |
| Learners | Profile: only the name and avatar are editable. Progress, quiz results and certificates are recorded through the app's functions instead of direct writes. **The frontend must use those functions** (Phase 2 review, section 4) |
| Administrator | Content editing as before. Becoming administrator needs `bootstrap_admin` by the database owner (Stage E, separate approval) |
| Future development | A new table or function is invisible to the app until the migration grants access. That is intended, and the post-check catches mistakes |
| Dashboard Table Editor | Tables created there as `postgres` also get no API access until granted. Expected; document it for anyone using the dashboard |

## 5. Risks of the change

| Risk | Mitigation |
|---|---|
| Phase 2 has not run on the `dxtm-defaults` variant (F6), and the Stage D parts have not run anywhere (F14) | Local rehearsal first (test plan L1–L4), only after this package passes independent review |
| A post-check expectation is wrong | Fail-safe: the transaction rolls back, nothing changes. Fix and re-review |
| D-OPT-1 affects functions `postgres` later creates in any schema, not only `public` (F13) | Only `postgres`'s own future functions. Extensions installed by the platform are owned by other roles. **To be verified** locally in L3 (D-T12c) before you decide |
| Frontend relies on a direct write that Phase 2 removes | **Checked: none exists** (section 8). Future pages must use the functions |

## 6. Rollback (`stage-d-rollback`)

**Source reviewed:** `supabase/rollback/202612110001_phase2_security_hardening_down.sql`
(`0ddbf2ce…df3c5`, 267 lines). It is included **unchanged** except for its own `begin;` (line 27)
and `commit;` (line 267), which the builder removes after checking there is exactly one of each and
nothing after `commit;`. It uses no CASCADE (the builder refuses any `drop/truncate/revoke …
cascade`).

**What that file does** (all of it reviewed):
- **Step 0:** reports what will be lost.
- **Step 1 drops:**
  - triggers `on_auth_user_updated_check_admin`, `on_auth_user_updated_sync_role`,
    `user_roles_enforce_single_admin`;
  - tables `admin_allowlist`, `admin_role_events`, `quiz_answer_keys`, `quiz_options`,
    `quiz_questions`, `quizzes`;
  - column `quiz_attempts.quiz_id`;
  - certificate columns `recipient_name`, `course_title`, `revoked_at`, `revoked_reason`;
  - index `user_roles_single_admin_idx`;
  - constraint `profiles_display_name_length`.
- **Step 2:** drops policy `certificates_admin_revoke` and recreates the 7 original policies.
- **Step 3:** drops the Phase 2 functions and recreates `current_user_is_admin()` and
  `handle_new_user()`. Their text is identical to the initial schema (checked line by line).
- **Step 4 (the F5 problem):** `grant all` on the 8 tables to `anon` and `authenticated`, and
  EXECUTE on the trigger functions to `public`, `anon` and `authenticated`.
- **Step 5:** removes the CLI migration-history row, if that table exists.
- **Step 6:** self-check that every Phase 2 object is gone.

**Assembled order:**

| # | Part | Purpose |
|---|---|---|
| 1 | `begin;` + guard | Development project only |
| 2 | `30_postcheck_stage_d_state.sql` | Refuse unless the database is exactly in the Stage D state. v4.2: runs first (before the data check), and its Q0 refuses with `STOP (Stage D state check): Q0 required Stage D objects missing: …` when Phase 2 objects do not exist (for example on a Stage C database) |
| 3 | `50_rollback_refuse_if_data.sql` | Refuse if any account or any row exists in the 14 tables (data-loss protection) |
| 4 | `41_…` (if D-OPT-1 yes), `42_…` applied/declined | Refuse unless the options match the ones Stage D was built with |
| 5 | Phase 2 rollback body (unchanged) | Steps 0–6 above |
| 6 | `supabase/dev/02_restrict_initial_schema_privileges.sql` (unchanged C2 file) | Revokes everything step 4 granted on the 8 tables; restores exactly the **15 explicit grants**; same fail-closed check as C2 |
| 7 | `52_rollback_restore_c3_function_privileges.sql` | Removes the `anon`/`authenticated` EXECUTE that step 4 added on the two trigger functions (back to PUBLIC only, as in C3) |
| 8 | `53_rollback_reset_opt2.sql` (only if D-OPT-2 yes) | `set_updated_at()` back to its exact C3 definition |
| 9 | `10_preflight_stage_c_state.sql` | Exact Stage C state, including definition fingerprints and the `restricted` defaults |
| 10 | `54_assert_future_defaults_restricted.sql`, then `41_…` if D-OPT-1 yes | The safer future-object defaults are **kept** |
| 11 | `commit;` | — |

**Data and the admin.**
- **Refused whenever data exists:** this rollback is only for an empty database, straight after
  Stage D.
- **Why:** the source would permanently delete the admin allowlist, the **admin audit log**
  (`admin_role_events`), all quiz content and answer keys, the quiz link of attempts, and the
  certificate snapshot and revocation columns. That would make revoked certificates appear valid.
- **With data:** a rollback once data exists (after Stage E) needs its own reviewed plan, which
  starts by exporting the audit log.
- **Failure protection:** every check raises an exception, so any failure undoes the whole
  transaction, including the drops.

## 7. What is deliberately not in Stage D

- **Removing the LOCK right that table-level INSERT/UPDATE/DELETE gives `authenticated` on content
  tables (F2, residual):** this needs admin writes through functions. It is a Phase 3 design
  decision. It can't be reached through the REST API.
- **Changing `service_role`'s defaults:** that is the server key. It bypasses RLS by design and is
  not used by the browser.
- **Anything on Production.**

## 8. Frontend compatibility (function-to-frontend mapping)

Checked against `src/` at its last change (`fc43b00`). The frontend was not modified.

**Every database call the current site makes:**

| File | Call | After Stage D |
|---|---|---|
| `src/auth/AuthProvider.jsx:45` | `from('profiles').select('display_name').eq('id', userId)` | Works: SELECT granted, policy `profiles_select_self_or_admin` |
| `src/auth/AuthProvider.jsx:46` | `from('user_roles').select('role').eq('user_id', userId)` | Works: SELECT granted, policy `roles_select_self_or_admin` |
| `src/pages/Signup.jsx:23` | `auth.signUp({ …, options: { data: { display_name } } })` | Works: trigger `on_auth_user_created` runs the Phase 2 `handle_new_user()` (profile and learner role; never admin) |
| `Login.jsx`, `ForgotPassword.jsx`, `ResetPassword.jsx`, `ResendVerification.jsx`, `AuthProvider.jsx` | `auth.signInWithPassword`, `resetPasswordForEmail`, `updateUser`, `resend`, `getSession`, `onAuthStateChange`, `signOut` | Supabase Auth only. Confirming an email updates `auth.users.email_confirmed_at`, which fires the new `on_auth_user_updated_check_admin` trigger (SECURITY DEFINER; it acts only on the allowlisted account). Covered by test D-T8 |

**Direct writes removed by Phase 2:**

| Write path removed | Used by the current frontend? |
|---|---|
| INSERT/UPDATE on `lesson_progress` (policies `progress_insert_own`, `progress_update_own`; table grants) | **No** |
| INSERT on `quiz_attempts` (policy `quiz_insert_own`; grant) | **No** |
| UPDATE of any `profiles` column other than `display_name`, `avatar_url` | **No** (the site never updates profiles) |
| Admin writes on `user_roles` (`roles_admin_manage`) | **No** |
| Admin INSERT/DELETE on `certificates` (`certificates_admin_manage`) | **No** |

The site makes **no** table write at all. Courses come from `src/data/courses.js`; Dashboard,
CourseDetail and Admin are placeholders ("being added in the next phases"). **Stage D breaks no
current feature.**

**The six functions are for future frontend work** (none is called today):

| Function | Who may call | Intended caller (future) | Replaces |
|---|---|---|---|
| `start_lesson(uuid)` | authenticated | Lesson page, on opening a published lesson | Direct INSERT into `lesson_progress` |
| `complete_lesson(uuid)` | authenticated | Lesson page, "mark complete"; also checks for a certificate | Direct UPDATE of `lesson_progress` |
| `submit_quiz(uuid, jsonb)` | authenticated | Quiz page; scores in the database, reveals answers only on a pass | Direct INSERT into `quiz_attempts` (self-reported score) |
| `issue_certificate_if_eligible(uuid)` | authenticated | Dashboard or course page, "get certificate" | Admin-only certificate insert |
| `admin_list_learners()` | authenticated (refuses non-admins inside) | Admin page, learner report | Nothing (new; `auth.users` is not readable from the browser) |
| `verify_certificate(text)` | anon, authenticated | Public certificate check page | Nothing (new) |

When those pages are built, they must call these functions with `supabase.rpc(...)`. Phase 2 has
removed the direct-write paths, so a page that tries a direct write will get a permission error.
