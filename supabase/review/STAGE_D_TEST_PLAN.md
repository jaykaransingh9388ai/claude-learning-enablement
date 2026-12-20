# Stage D test plan

> **Version 4.4, 2026-12-12.** Adds:
> - D-T2n and D-T2o: grant options in P3 and P5;
> - D-T3t (Q11c PUBLIC branch, not Q11d);
> - D-T3u, D-T3v, D-T3w: grant options in Q2, Q3 and Q5;
> - D-T3x, D-T3x2, D-T3y, D-T3z: Q11e, privileges reachable through SET ROLE;
> - "must be absent" texts (`!…`);
> - an unchanged-database case (`-x`) for **every** negative test: each D-T2 row, D-T2k, D-T2j, D-T15a1, D-T15a2 and each D-T16 row.
>
> Counts: D-T2 15 → 17, D-T3 19 → 27, D-T16 15 per stack. See `STAGE_D_V4_4_CHANGELOG.md`. Not yet executed.
> **Version 4.2, 2026-12-12.** After rehearsal run 1: D-T3m setup corrected; D-T16a expects the new Q0
> refusal and has D-T16a-x; new `D-T2-count`, `D-T3-count`, `<stack>-D-T16-count` cases (see
> `STAGE_D_V4_2_CHANGELOG.md`).
> **Version 4 (v1: commit `76f5623`; v2: `93621cc`; v2.1: `8ab3524`; v3: `c99db4b`).**
> v4 adds D-T3n–s (Q11 column privileges and grant options; see `STAGE_D_V4_CHANGELOG.md`), and
> every D-T3 case now also checks that no test role is left. v3 added D-T2m
> (P1b ownership), D-T3j–m (Q11 `service_role`, Q1b ownership), harness step L0 (reviewed-file
> comparison) and the v3 notice texts in D-T1. v2.1 added:
> - the runnable harness `scripts/tests/test-stage-d.sh` and `supabase/tests/stage_d_role_tests.sql`
>   (both prepared, **never run**);
> - the exact instructions `STAGE_D_LOCAL_REHEARSAL.md`;
> - tests D-T12e–g (D-OPT-1 reach, `STAGE_D_OPT1_IMPACT.md`);
> - all-grantees comparisons (`STAGE_D_ACL_COVERAGE.md`).
> - So far only the file-level tests (kinds **File** and **Parse**) have been run; section 5 has
>   the results.
> - No database test has run.
> - Local rehearsal will not start until this package passes independent review.

## 0. Kinds of test, and what each can prove

| Kind | What it is | What it proves | What it does not prove |
|---|---|---|---|
| **File** | `scripts/tests/test-build-stage-d.sh`, with no database | How the files are assembled: byte-for-byte composition, unchanged sources, options, refusals | Anything about PostgreSQL behaviour |
| **Parse** | `scripts/tests/parse-check-sql.py`, the PostgreSQL 17 parser with no database | SQL grammar and PL/pgSQL structure of every part | Names, types, privileges or behaviour |
| **Role** | A **real PostgreSQL role**, on a real Supabase Postgres image: `SET ROLE anon` or `SET ROLE authenticated`, plus the JWT claims PostgREST sets (`request.jwt.claims`) | What that role can really do | REST/PostgREST routing, network or platform behaviour |
| **Auth** | A real Auth server: `supabase/gotrue` locally, or the hosted Auth (manual) | Sign-up, email confirmation and the triggers they fire | — |
| **Sim** | A deliberately prepared state: an extra grant, a row, a changed default, or a test-only file. Always on a throwaway local database, or inside a transaction that is rolled back | That a check **refuses** the bad state | That such a state can occur on hosted |
| **Catalog** | A query of `pg_class`, `pg_proc` or `has_*_privilege` | What is granted | That the privilege is usable (Role tests show that) |

**Local results are not hosted validation.** Hosted confirmation comes only from H1–H4, each with
its own approval.

## 1. Where tests run

| Phase | Where | What | Approval |
|---|---|---|---|
| F (done) | This repository | File and Parse tests | None needed (no database) |
| L1–L4 (local rehearsal) | Throwaway Docker stacks bound to 127.0.0.1: `supabase/postgres:17.12.0.002` and `.006`, `supabase/gotrue:v2.199.0` | Everything in section 2, for all **4 option builds** in **2 default-privilege configurations** | Yours, local only, **after** independent review of this package |
| H1 | Development SQL Editor, read-only | Optional: environment snapshot and schema report (the Stage D pre-flight re-checks the C3 state anyway) | Separate |
| H2 | Development | The approved `stage-d-opt1…-opt2…` file, in one transaction | Separate |
| H3 | Development | `phase2_security_tests.sql` and the Stage D test file. Both end in ROLLBACK and keep nothing | Separate |
| H4 | Development, read-only | Snapshot, schema report and checker after Stage D | Separate |

**Local rehearsal steps:**
- **L1:** start both stacks, apply Stage C exactly as on hosted (the C2 file), and confirm
  `dxtm-defaults`.
- **L2:** apply each of the 4 `stage-d` builds, each on a fresh stack.
- **L3:** run every test in section 2.
- **L4:** run the matching `stage-d-rollback`, confirm the exact Stage C state, then re-apply
  Stage D (D-T17).

**The two default-privilege configurations:**
- **(a) `dxtm-defaults`**, as observed on development. The pre-flight must pass.
- **(b) `supabase-defaults`**, the images' own full defaults. The pre-flight must **refuse** at P8
  (D-T2). Separately, a Sim build without the pre-flight (test-only, never for hosted) checks that
  Phase 2 + part 20 + part 30 reach the **same end state** from (b) (D-T18).

## 2. Tests

### A. Builds, options and transaction safety

| # | Test | Kind | Expected |
|---|---|---|---|
| D-T1 | Each of the 4 builds on configuration (a) | Role (postgres) | `Success`. Notices `STAGE C STATE CONFIRMED: 8 tables and 3 functions, all owned by postgres … exact privileges for PUBLIC, anon and authenticated (other roles not checked) …` and `STAGE D STATE CONFIRMED: 14 tables + 1 sequence, all owned by postgres … service_role on admin objects: SELECT on the 2 admin tables only …`, plus the option notices of that build only |
| D-T1a | D-OPT-1 **yes**: the role-wide default is present (`pg_default_acl`, `defaclnamespace = 0`, type `f`, no PUBLIC) | Catalog | Present |
| D-T1b | D-OPT-1 **no**: the role-wide default for functions is the same before and after Stage D (compare `pg_default_acl`) | Catalog | Unchanged |
| D-T1c | D-OPT-2 **yes**: `set_updated_at()` has `proconfig = {search_path=""}` and the `updated_at` triggers still work | Catalog + Role | Pinned, and `updated_at` changes |
| D-T1d | D-OPT-2 **no**: `proconfig` is null and the definition md5 is still `4d6804d5…` | Catalog | Unchanged |
| D-T1e | A failing statement injected after Phase 2 (Sim test-only build) | Sim | Error. Afterwards the database is identical to before: equal schema report, no Phase 2 objects |

### B. Pre-flight: exact rejection

Each test runs on a fresh Stage C stack. Each must fail with `STOP (Stage C state check)`, name
exactly the listed check, and change nothing.

| # | Prepared state | Kind | Expected message part |
|---|---|---|---|
| D-T2 | Configuration (b): Supabase's full defaults | Sim | `P8 default privileges in public` |
| D-T2a | Extra table grant: `grant truncate on public.courses to anon` | Sim | `P3 table privileges` |
| D-T2b | Missing grant: `revoke select on public.lessons from anon` | Sim | `P3 table privileges` |
| D-T2c | Column grant: `grant update (display_name) on public.profiles to anon` | Sim | `P4 column privileges` |
| D-T2d | Extra EXECUTE: `grant execute on function public.handle_new_user() to anon` | Sim | `P5 function EXECUTE` |
| D-T2e | Missing EXECUTE: `revoke execute on function public.current_user_is_admin() from anon` | Sim | `P5 function EXECUTE` |
| D-T2f | RLS off on one table; one policy dropped | Sim | `P6 RLS disabled`, `P6 policies` |
| D-T2g | `on_auth_user_created` disabled; an extra trigger on `auth.users` | Sim | `P7 auth.users triggers` |
| D-T2h | `set_updated_at()` body or setting changed | Sim | `P2 functions` or `P2b function definitions` |
| D-T2i | One account in `auth.users`; one row in `courses` | Sim (Auth for the account) | `P9 …rows` |
| D-T2j | Phase 2 already applied (Stage D run a second time) | Sim | `P1 relations`, among others |
| D-T2k | Run as a role other than `postgres` | Role | `run as postgres` |
| D-T2l | Several problems at once | Sim | All of them listed in one message |
| D-T2m | `alter table public.courses owner to supabase_admin` (undone afterwards) | Sim | `P1b owners` |
| D-T2n (v4.4) | Grant option on an expected table grant: `grant select on public.courses to anon with grant option` (undone with `revoke grant option for …`) | Sim | `courses anon SELECT WITH GRANT OPTION` (P3) |
| D-T2o (v4.4) | Grant option on an expected EXECUTE: `grant execute on function public.current_user_is_admin() to anon with grant option` (undone) | Sim | `current_user_is_admin() anon WITH GRANT OPTION` (P5) |

**Unchanged-database checks (v4.4: each one reported as its own case):**
- **D-T2a–o:** after each row is undone, `<case>-x` checks that the schema report and the all-grantees ACL inventory equal the baseline and that the Stage C check passes. D-T2h2-x keeps its v4.3 wording.
- **D-T2k:** D-T2k-x makes the same comparison.
- **D-T2j:** run on the Stage D database; D-T2j-x checks that the state is unchanged and the exact Stage D check passes.

### C. Post-check: exact rejection of excess

Each test is a Sim: a test-only build inserts one statement between part 20 and part 30. Such a
build is never generated for hosted.

| # | Inserted statement | Expected |
|---|---|---|
| D-T3a | `grant truncate on public.quizzes to authenticated` | `Q2 table privileges` |
| D-T3b | `grant select on public.quiz_answer_keys to anon` | `Q2` |
| D-T3c | `grant update (user_id) on public.certificates to authenticated` | `Q3 column privileges` |
| D-T3d | `grant usage on sequence public.admin_role_events_id_seq to anon` | `Q4 sequence privileges` |
| D-T3e | `grant execute on function public.bootstrap_admin(uuid) to authenticated` | `Q5 function EXECUTE` |
| D-T3f | `alter function public.start_lesson(uuid) reset search_path` | `Q6 search_path not pinned` |
| D-T3g | `create policy x on public.quizzes for select using (true)` | `Q7 policies` |
| D-T3h | `alter default privileges for role postgres in schema public grant select on tables to anon` | `Q10 default privileges` |
| D-T3i | `grant create on schema public to authenticated` | `Q9` |
| D-T3j | `grant insert on public.admin_allowlist to service_role` | `Q11a service_role direct privileges` |
| D-T3k | `revoke select on public.admin_role_events from service_role` | `Q11a` |
| D-T3l | `grant execute on function public.revoke_admin(uuid, text) to service_role` | `Q11b service_role effective privileges` |
| D-T3m | `create role d_t3m nologin; grant d_t3m to postgres; grant create on schema public to d_t3m; alter table public.quizzes owner to d_t3m` (all inside the rolled-back transaction; v4.2 added the CREATE grant, which PostgreSQL requires of a new owner — run 1 failed without it before reaching Q1b) | `quizzes owner=d_t3m`, `Q1b owners` |
| D-T3n | `grant update (granted_by) on public.admin_allowlist to service_role` (**column-level UPDATE to service_role**) | `Q11c service_role column privileges`, `admin_allowlist.granted_by service_role UPDATE`, `Q11d service_role effective column privileges` |
| D-T3o | `grant select on public.admin_allowlist to service_role with grant option` (**SELECT WITH GRANT OPTION**, table level) | `Q11a service_role direct privileges`, `admin_allowlist SELECT WITH GRANT OPTION`, `Q11b service_role effective privileges` |
| D-T3p | `grant select (user_id) on public.admin_allowlist to service_role with grant option` (SELECT WITH GRANT OPTION, column level) | `Q11c service_role column privileges`, `admin_allowlist.user_id service_role SELECT WITH GRANT OPTION`, `admin_allowlist.user_id SELECT WITH GRANT OPTION` (Q11d) |
| D-T3q | `create role d_t3q nologin; grant update (email) on public.admin_role_events to d_t3q; grant d_t3q to service_role with inherit true, set false` (**column privilege through inherited role membership**) | `Q11d service_role effective column privileges`, `admin_role_events.email UPDATE`, `admin_role_events.email d_t3q UPDATE` (Q11c) |
| D-T3r | `create role d_t3r nologin; grant select (email) on public.admin_role_events to d_t3r with grant option; grant d_t3r to service_role with inherit false, set true` (column privilege with grant option, reachable only through `SET ROLE`; not an effective privilege, so only Q11c can see it) | `Q11c service_role column privileges`, `admin_role_events.email d_t3r SELECT WITH GRANT OPTION` |
| D-T3s | `grant references (reason) on public.admin_role_events to public` (**column privilege through PUBLIC**) | `Q11d service_role effective column privileges`, `admin_role_events.reason REFERENCES` (Q11d), `Q11c service_role column privileges`, `admin_role_events.reason PUBLIC REFERENCES` (Q11c PUBLIC branch; Q3 also reports it) — v4.1 added the Q11c label |
| D-T3t (v4.4) | `grant select (reason) on public.admin_role_events to public` (**Q11c PUBLIC branch without Q11d**: `service_role` already has SELECT, so its effective privileges do not change) | `Q11c service_role column privileges`, `admin_role_events.reason PUBLIC SELECT`, `Q3 column privileges`; **absent:** `Q11d`, `Q11b`, `Q11e`. Q3 cannot be made absent: it checks every PUBLIC column grant, so isolating Q11c from it would mean weakening Q3 |
| D-T3u (v4.4) | `grant select on public.courses to anon with grant option` | `Q2 table privileges`, `courses anon SELECT WITH GRANT OPTION` |
| D-T3v (v4.4) | `grant update (display_name) on public.profiles to authenticated with grant option` | `Q3 column privileges`, `profiles.display_name authenticated UPDATE WITH GRANT OPTION` |
| D-T3w (v4.4) | `grant execute on function public.verify_certificate(text) to anon with grant option` | `Q5 function EXECUTE`, `verify_certificate(text) anon WITH GRANT OPTION` |
| D-T3x (v4.4) | Role `d_t3x` with INSERT on `admin_allowlist`, granted to `service_role` **with inherit false, set true**, plus a premise block | `Q11e …`, `admin_allowlist d_t3x INSERT`; **absent:** `Q11a`, `Q11b`, `Q11c`, `Q11d` (the route is invisible to them; only Q11e sees it) |
| D-T3x2 (v4.4) | **Indirect**: `d_t3x2a` holds DELETE WITH GRANT OPTION on `admin_role_events`; `d_t3x2a` → `d_t3x2b` (inherit true, set true) → `service_role` (inherit false, set true); premise block | `Q11e …`, `admin_role_events d_t3x2a DELETE WITH GRANT OPTION`; **absent:** `Q11a`–`Q11d` |
| D-T3y (v4.4) | Role `d_t3y` with USAGE on `admin_role_events_id_seq`, set-only membership of `service_role`; premise block | `Q11e …`, `admin_role_events_id_seq d_t3y USAGE`; **absent:** `Q4 sequence privileges`, `Q11a`, `Q11b` |
| D-T3z (v4.4) | Role `d_t3z` with EXECUTE on `bootstrap_admin(uuid)`, set-only membership of `service_role`; premise block | `Q11e …`, `bootstrap_admin(uuid) d_t3z EXECUTE`; **absent:** `Q5 function EXECUTE`, `Q11a`, `Q11b` |

**Premise blocks (D-T3x, D-T3x2, D-T3y, D-T3z).** Each case first checks, in the same transaction, that the test really creates the SET ROLE situation Q11e is for:
- `pg_has_role('service_role', <role>, 'SET')` is true: `service_role` may switch to the role;
- `pg_has_role(…, 'USAGE')` is false: it does not inherit the role's privileges;
- the role itself holds the privilege (`has_table_privilege`, `has_sequence_privilege` or `has_function_privilege`);
- `service_role`'s own effective privilege is false.

If any of these does not hold, the case raises `D-T3… premise not met` before the post-check runs, and fails because the Q11e text is missing. A PASS therefore shows both that the privilege is reachable only through SET ROLE and that Q11e, alone among the Q11 checks, refuses it.

**Absent texts (`!…`)** are checked by the harness: the text must not appear anywhere in the output.

Each must end with nothing committed: the database is still in the exact Stage C state. The harness
checks this after **every** D-T3 case and reports it as its own case (`<case>-x`, PASS or FAIL): the schema report and the all-grantees ACL
inventory equal the baseline taken before the rejections (the v4 inventory lists every role except
`pg_*`, every membership of `service_role`, and grant options), the Stage C pre-flight passes, and no
role named `d_t3*` exists. Every listed text must appear in the STOP message; several checks can
report the same change, and all problems are listed in one message.

### D. Every table, and every privilege RLS does not control

These run after each build, on **all 14 tables**, as `anon` and as a signed-in learner.

| # | Test | Kind | Expected |
|---|---|---|---|
| D-T4 | `truncate public.<t> cascade` | Role | `permission denied`, 28 of 28 |
| D-T5 | `create trigger … execute function public.set_updated_at()` on each table | Role | `permission denied`, 28 of 28 |
| D-T6 | `has_table_privilege(role, t, …)` for `REFERENCES`, `TRIGGER`, `TRUNCATE` and `MAINTAIN` | Catalog | false, 224 of 224 |
| D-T7 | `lock table … in access exclusive mode` on each table (Role). ANALYZE and VACUUM are covered by the MAINTAIN privilege in D-T6: a denied ANALYZE is only a WARNING, and VACUUM cannot run inside a transaction block | Role + Catalog | Refused everywhere, with one exception: `authenticated` can LOCK exactly the 7 tables where it has table-level writes (`courses`, `modules`, `lessons`, `quizzes`, `quiz_questions`, `quiz_options`, `quiz_answer_keys`). This is residual risk F2, and the list must be exactly those 7 |
| D-T7a | SELECT/INSERT/UPDATE/DELETE on each table, for `anon`, a learner and the admin | Role | As in section 3 of the design (grants and RLS together) |

### E. Future objects

These run after each build, and again after each rollback.

| # | Created by `postgres` inside a rolled-back transaction | Kind | Expected |
|---|---|---|---|
| D-T12a | `create table public.d_probe(id int)` | Sim + Catalog | No privilege for `anon` or `authenticated` |
| D-T12b | `create sequence public.d_probe_seq` | Sim + Catalog | No privilege for `anon` or `authenticated` |
| D-T12c | `create function public.d_probe_fn() returns int …`, and one more in another schema (`extensions`) | Sim + Catalog | `anon` and `authenticated` have no EXECUTE. PUBLIC has no EXECUTE if D-OPT-1 = yes, and keeps EXECUTE if D-OPT-1 = no |
| D-T12d | The same as `authenticated` (`create table`) | Role | `permission denied for schema public` |
| D-T12e | ACL and owner of every existing function outside `public`, before and after Stage D | Catalog | Identical (D-OPT-1 never touches existing functions) |
| D-T12f | A function created in `public` by `supabase_admin` | Sim + Catalog | Keeps PUBLIC EXECUTE (D-OPT-1 applies per creating role) |
| D-T12g | `create extension pg_trgm schema extensions` as `postgres` (rolled back) | Sim + Catalog | Owner and PUBLIC EXECUTE **recorded**. If the owner is `postgres`, it follows D-OPT-1; otherwise it is unaffected |

### F. Sign-up, triggers, learner and admin authorization

| # | Test | Kind | Expected |
|---|---|---|---|
| D-T8 | Sign up through the local Auth server with `display_name`, then confirm the email | Auth | 1 profile with that name and role `learner`. The confirmation fires `on_auth_user_updated_check_admin` without error |
| D-T8a | Sign up with only `full_name` (the earlier app version) | Auth | Name taken from `full_name` |
| D-T9 | The learner updates their profile | Role | `updated_at` changes |
| D-T10 | As a learner: `start_lesson`, `complete_lesson`, `submit_quiz` and `issue_certificate_if_eligible` on published and draft items; direct INSERT/UPDATE on `lesson_progress`, `quiz_attempts` and `certificates` | Role | The functions follow the rules. Direct writes get `permission denied`. The answer key is never readable |
| D-T10a | Learner A reads or updates learner B's rows | Role | 0 rows |
| D-T11 | Admin: run `bootstrap_admin` as `postgres` for a local throwaway account with the designated address (no password, no reusable credential). Then try content writes, `admin_list_learners` and a certificate revoke. Repeat as a learner | Role | Allowed for the admin, refused for the learner. The Phase 2 admin policy is not changed for the test |
| D-T11a | The admin's email is changed or unverified | Auth/Role | Admin removed, and an audit row written |
| D-T13 | `has_function_privilege` for all 22 functions × `anon`, `authenticated` and PUBLIC | Catalog | True for exactly the 13 expected pairs |
| D-T14 | The existing `phase2_security_tests.sql` (97 checks) | Role | `ALL PHASE 2 SECURITY TESTS PASSED` |

### G. Rollback

| # | Test | Kind | Expected |
|---|---|---|---|
| D-T15 | Empty database: the matching `stage-d-rollback` for each of the 4 builds | Role (postgres) | `Success`. The final check confirms the exact Stage C state with defaults `restricted` |
| D-T15b | Compare the schema report **and the all-grantees ACL inventory** after the rollback with the Stage C ones | Catalog | Identical, except the default-privilege rows of role `postgres`. This covers **every** grantee, `service_role` included |
| D-T15a | Wrong options: a rollback built with different options from the applied build | Sim | `STOP (D-OPT-…)`; nothing changed. v4.4: D-T15a2-x (every stack) and D-T15a1-x (opt1=no stacks) check the schema report, the ACL inventory and the exact Stage D check |
| D-T16 | Data present: one row in **each** of the 14 tables in turn, then one account | Sim (+ Auth for the account) | `STOP (rollback data check)`, naming that table; nothing dropped. v4.4: `<stack>-D-T16-<table>-x` after **each** refusal, before the row is removed (schema report and ACL inventory equal the state before the refusals; exact Stage D check), in addition to the overall D-T16-x |
| D-T16a | Rollback run on a Stage C database (Stage D never applied) | Sim | `STOP (Stage D state check)`, `Q0 required Stage D objects missing`, `public.admin_allowlist` (v4.2: part 30 runs first and Q0 refuses cleanly; run 1 got a raw "does not exist" error from part 50). D-T16a-x: database unchanged (schema report, ACL inventory, Stage C check) |
| D-T17 | After the rollback: repeat D-T12a–c, then re-apply Stage D | Sim + Catalog | Future-object defaults are still restricted, and the D-OPT-1 default is still present if it was approved. The pre-flight reports `future-object defaults: restricted`, and Stage D applies again |
| D-T17d | The re-applied state compared with the first application (schema report and all-grantees ACL inventory) | Catalog | Identical |
| D-T17a | A failure injected in the rollback after the drops | Sim | Error. The Stage D state is intact (nothing dropped) |

### H. Configuration independence

| # | Test | Kind | Expected |
|---|---|---|---|
| D-T18 | Configuration (b), with a test-only build without the pre-flight: Phase 2 + part 20 + part 30 | Sim | Part 30 passes: the same end state as configuration (a) |

## 3. Pass criteria

- **File and Parse:** every case passes. Done (section 5).
- **Local:**
  - every case in section 2 passes on both images, for all 4 builds;
  - nothing is left behind (no containers, files or credentials).
- **Hosted:**
  - H2 shows `Success. No rows returned`;
  - H3 ends with `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)`, and the Stage D tests pass;
  - H4 matches the local post-D reference, except for expected differences such as hosted
    extensions.

## 4. Not covered

- The REST API, GraphQL, Storage and email delivery.
- Production.
- Rollback with data. That needs a separate plan (risk F10).

## 5. Results so far (no database involved)

| Test | Result | Log |
|---|---|---|
| `scripts/tests/test-build-stage-d.sh` | 147 passed, 0 failed | `supabase/stage-d/logs/test-build-stage-d.log` |
| `scripts/tests/parse-check-sql.py`, on all 13 parts and the C2 restriction file | All 14 files parse | `supabase/stage-d/logs/parse-check.log` |
| v4: `scripts/tests/test-build-stage-d.sh` at the v4 commit | 147 passed, 0 failed | `supabase/stage-d/logs/v4-test-build-stage-d.log` |
| v4: parse checks (13 parts, C2 file, 8 generated files, role tests, ACL inventory) | 24 files parse, 0 fail | `supabase/stage-d/logs/v4-parse-check.log` |
| v4: `bash -n` (4 scripts), shellcheck `-S warning` (harness, stack helper), line 1 of the 8 generated files, generated files = fresh build, v3→v4 diff limited to part 30, Phase 2 migration and rollback unchanged, every D-T3 label present in part 30 | All OK | `supabase/stage-d/logs/v4-static-checks.log` |

D-T3n–s have **not** run. Whether PostgreSQL on the local image accepts each inserted statement
(for example `grant … with inherit true, set false`, PostgreSQL 16+) is only proven by the rehearsal.
