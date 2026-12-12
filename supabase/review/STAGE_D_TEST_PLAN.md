# Stage D test plan

> **Version 1, 2026-12-12. Plan only; nothing executed.**
> Each test is one of three kinds:
> - **Role**: a real database role, switched to with `SET ROLE anon` / `SET ROLE authenticated` plus
>   the JWT claims PostgREST would set;
> - **Auth**: through the real Auth server (sign-up);
> - **Sim**: a controlled simulation, such as a privilege deliberately re-granted inside a
>   rolled-back transaction, or an edited input file.

## 1. Where tests run

| Phase | Where | What | Approval |
|---|---|---|---|
| L1–L4 (local rehearsal) | Throwaway Docker stacks (official `supabase/postgres:17.12.0.002` and `.006`, `supabase/gotrue`), 127.0.0.1 only | The whole package, in the reproduced `dxtm-defaults` variant | Yours, as a local-only step (no hosted access) |
| H1 (hosted pre-check) | Development SQL Editor, read-only | Environment snapshot + schema report (as C3) | Separate approval |
| H2 (hosted apply) | Development | The Stage D file (one transaction) | Separate approval |
| H3 (hosted tests) | Development | `supabase/tests/phase2_security_tests.sql` (ends in ROLLBACK, keeps nothing) + new D tests (also ROLLBACK) | Separate approval |
| H4 (hosted post-check) | Development, read-only | Snapshot + schema report + checker | Separate approval |

**Local rehearsal steps:**
- **L1:** build the package and check that the Phase 2 file inside is byte-identical.
- **L2:** apply it on stack D in `dxtm-defaults` and expect `STAGE D POST-CHECK PASSED`.
- **L3:** run all the tests below.
- **L4:** apply the rollback wrapper, then confirm the C3 state again (checker and schema report
  equal to C3, except the expected default-privilege rows), then re-apply.

## 2. Functional and security tests

The existing suite `phase2_security_tests.sql` already covers many of them (97 checks; sections A–H,
P, T). They are referenced, not duplicated.

| # | Requirement | Test | Kind | Expected | Existing? |
|---|---|---|---|---|---|
| 1 | Anonymous users see only published content | As anon: select courses, modules, lessons, quizzes, questions and options, with published and draft rows present | Role | Only published rows; answer keys: permission denied | Phase 2 suite B |
| 2 | Learners read their own profile | As learner A: select profiles | Role | Own row only (admin: all) | Suite C/E |
| 3 | Learners cannot change other users' profiles | As A: update B's profile; update own `id`/`created_at` | Role | 0 rows affected; column not permitted | Suite C/E |
| 4 | Learners update their own progress | As A: `start_lesson`, `complete_lesson` on a published lesson; direct insert/update on `lesson_progress` | Role | Function works; direct write: permission denied | Suite C/D |
| 5 | Admin authorization | Allowlisted verified admin: content writes and `admin_list_learners`; learner: refused | Role | As designed | Suite A/G |
| 6 | Sign-up creates profile and role | Sign-up through the Auth server; check profile + `learner` row | Auth (local); manual procedure on hosted (Phase 2 review §10) | 1 profile, role learner | Local test-stage-c F1/H6; new for Stage D (D-T6) |
| 7 | Triggers still execute | Update own profile (updated_at), quiz validation triggers, auth.users update trigger | Role + Auth | updated_at changes; invalid quiz refused; admin removed on email change | Suite A/H; new D-T7 for updated_at as authenticated |
| 8 | TRUNCATE rejected | As anon and authenticated: `truncate … cascade` on each of the 14 tables | Role | permission denied, 28/28 | **New D-T8** |
| 9 | CREATE TRIGGER rejected | As both roles: `create trigger … execute function public.set_updated_at()` on each table | Role | permission denied | **New D-T9** |
| 10 | REFERENCES rejected | `has_table_privilege(role, t, 'REFERENCES')` for both roles on all tables (they cannot create tables, so this is a privilege check) | Role (catalog) | false everywhere | **New D-T10** |
| 11 | MAINTAIN restricted | As both roles: `analyze`, `vacuum`, `lock table … access exclusive` on each table | Role | Refused on every table without table-level write. **Residual:** `authenticated` can LOCK the 7 tables with table-level INSERT/UPDATE/DELETE (documented F2), which must be exactly that list | **New D-T11** |
| 12 | Future tables get no excessive privileges | As postgres, inside a rolled-back transaction: `create table public.d_probe(id int)`, `create function public.d_probe_fn() …`, `create sequence public.d_probe_seq` | Sim | anon/authenticated: no privilege on any; PUBLIC: no EXECUTE on the function (D-OPT-1) | **New D-T12** |
| 13 | Required functions stay executable | `has_function_privilege` for the 13 expected (function, role) pairs; calls through the suite | Role | true for exactly those, false otherwise | Post-check PART 3 #5 + suite |
| 14 | RLS on and effective | `relrowsecurity` on all 14; cross-user reads return 0 rows | Role | All on; isolation holds | Post-check #7 + suite E |
| 15 | Post-check fails closed | Sim: an event trigger re-grants TRUNCATE during the Stage D file | Sim | `STOP (D post-check)`, nothing changed | **New D-T15** (as C2's H7) |
| 16 | Pre-flight refuses a wrong start | Sim: one user in auth.users / an extra table / defaults not dxtm | Sim | `STOP (D pre-flight)`, nothing changed | **New D-T16** |
| 17 | Rollback refuses with data, and restores C3 exactly | Sim: a quiz row → refused; empty → C3 checker OK (variant explicit-only), function grants as C3 | Sim | As stated | **New D-T17** |
| 18 | Variant independence | L2–L4 on `dxtm-defaults` **and** `supabase-defaults` | Sim | Same end state | **New D-T18** |

## 3. Pass criteria

- **Local:** every case passes on both images, and no container, file or credential is left behind.
- **Hosted:**
  - H2 returns `Success. No rows returned`;
  - H3 ends with `ALL PHASE 2 SECURITY TESTS PASSED (rolling back)` and the D tests pass;
  - H4 snapshot rows match the local post-D snapshot, except expected differences such as hosted
    extensions.
