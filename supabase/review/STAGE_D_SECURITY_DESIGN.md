# Stage D security design: Phase 2 plus future-object hardening (development only)

> **Version 1, 2026-12-12. Design for review. Nothing here has been executed, not even locally.**
> - **Drafts:** `supabase/stage-d/STAGE_D_PHASE2_MIGRATION.sql` and
>   `supabase/stage-d/STAGE_D_PHASE2_ROLLBACK.sql`.
> - **Tests:** `STAGE_D_TEST_PLAN.md`.
> - **Approvals:** `STAGE_D_APPROVAL_CHECKLIST.md`.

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

Stage D does three things:
1. **Applies the already-reviewed Phase 2 migration, unchanged:** a single administrator, quizzes,
   learner progress written only through checked functions, and exact permissions for every
   existing table and function.
2. **Closes the door for future objects.** Tables, sequences and functions created later by the
   `postgres` role start with **no** access for visitors and learners, so every future migration
   must grant access explicitly and visibly.
3. **Proves the result in the same transaction.** If any permission is not exactly as designed,
   nothing is changed at all.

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
- **D-OPT-2** also pins `set_updated_at()` (risk F8).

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
the same kind of post-check. The Stage D post-check (PART 3 of the migration draft) is the
template.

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
| Phase 2 has not run on the `dxtm-defaults` variant (F6) | Local rehearsal first (test plan L1–L4) |
| A post-check expectation is wrong | Fail-safe: the transaction rolls back, nothing changes. Fix and re-review |
| D-OPT-1 affects functions `postgres` later creates in any schema, not only `public` | Only `postgres`'s own future functions. Extensions installed by the platform are owned by other roles. Verified locally in L3 |
| Frontend still uses direct writes removed by Phase 2 | Development only. The Phase 2 review lists the frontend changes; Stage E checks the app |

## 6. Rollback considerations

- **The existing Phase 2 rollback must not be used as it is (F5).** It re-grants ALL on the 8
  tables to `anon`/`authenticated`.
- **The corrected wrapper** (`STAGE_D_PHASE2_ROLLBACK.sql`) runs that reviewed file unchanged, then
  in the same transaction:
  1. restores exactly the C3 state: the 15 explicit table grants, with the same fail-closed check as
     C2;
  2. restores the C3 function grants;
  3. refuses beforehand if quizzes, progress, attempts, certificates or content exist (data that
     would be destroyed).
- **Default privileges are deliberately not restored.** They protect future objects and no feature
  depends on them.
- **Data loss on rollback is listed in the existing file's header:** the admin audit log and quiz
  tables are dropped. This is why the pre-flight refuses when such data exists.

## 7. What is deliberately not in Stage D

- **Removing the LOCK right that table-level INSERT/UPDATE/DELETE gives `authenticated` on content
  tables (F2, residual):** this needs admin writes through functions. It is a Phase 3 design
  decision. It can't be reached through the REST API.
- **Changing `service_role`'s defaults:** that is the server key. It bypasses RLS by design and is
  not used by the browser.
- **Anything on Production.**
