# D-OPT-1: what "role-wide" means, and how it is tested

> **Version 1, 2026-12-12. Explanation and test design. Nothing was executed.** Answers review
> item 4.

## 1. The statement

```sql
alter default privileges for role postgres revoke execute on functions from public;
```

There is no `in schema`, so it is **role-wide**. PostgreSQL stores it as one row in
`pg_default_acl`:
- role `postgres`;
- namespace 0, meaning all schemas;
- type `f`;
- the ACL is the owner only.

PostgreSQL gives PUBLIC EXECUTE on every new function by default. A per-schema default cannot
remove that, because per-schema defaults only **add** to the built-in ones. That is why the option
has to be role-wide.

## 2. What it affects, and what it does not

| Situation | Affected? | Why |
|---|---|---|
| A **new** function or procedure created by `postgres` in `public` (future migrations, SQL Editor) | **Yes**: no PUBLIC EXECUTE unless granted | The intended effect |
| A new function created by `postgres` in **any other schema** it may create in, such as `extensions` (on Supabase `postgres` has CREATE there) or a new schema it creates | **Yes**, the same | Role-wide |
| Functions created by `postgres` with `CREATE EXTENSION` | **Only if the extension's functions end up owned by `postgres`.** On Supabase, the `supautils` extension may run "privileged" extensions as a superuser, so their functions can be owned by another role and are then **not** affected. Not known for the hosted project; measured locally (D-T12g) | Default privileges apply to the role that **creates** the object |
| Functions created by any other role (`supabase_admin`, `supabase_auth_admin`, `supabase_storage_admin`, platform upgrades) | **No** | Per creating role |
| **Existing** functions, in any schema (including Supabase's own in `auth`, `storage`, `extensions`, `graphql`, `vault`) | **No** | Default privileges never change existing objects |
| Grants to `anon`, `authenticated`, `service_role` on new functions | **No change** by D-OPT-1 itself. In `public`, part 20 already gives them nothing by default. Elsewhere, whatever `postgres`'s per-schema defaults say | Only PUBLIC is revoked |
| Phase 2's 22 functions | **No**. Phase 2 creates them before part 21 and sets their EXECUTE explicitly (section 9) | Order inside the file |
| Trigger functions created later | They still fire. EXECUTE on a trigger function is checked only at `CREATE TRIGGER`, which `postgres` (the owner) does | PostgreSQL rule |

**Practical consequence if approved:** any future function `postgres` creates, in any schema, is
callable only by `postgres` until a migration grants EXECUTE explicitly. This includes helpers in
`extensions` and objects of test schemas such as `phase2_tests`, which already grants explicitly.
For the app, that is the intended "closed by default" behaviour. The risk is a future function that
needs PUBLIC EXECUTE and is created without a grant. It then fails with `permission denied for
function …` until a grant is added. That failure is visible and safe.

**Rollback:** the Stage D rollback keeps this default, because it is a safer future-object default.
Removing it would need its own approval:

```sql
alter default privileges for role postgres grant execute on functions to public;
```

## 3. Tests (local rehearsal; real PostgreSQL, rolled back)

| ID | Test | Expected with D-OPT-1 = yes | With D-OPT-1 = no |
|---|---|---|---|
| D-T1a / D-T1b | The role-wide `pg_default_acl` row for `postgres`, type `f` | Present, no PUBLIC entry | Identical before and after Stage D |
| D-T12c | New function by `postgres` in `public` | No PUBLIC EXECUTE | PUBLIC EXECUTE |
| D-T12c | New function by `postgres` in a **new** schema | No PUBLIC EXECUTE | PUBLIC EXECUTE |
| D-T12c | New function by `postgres` in schema `extensions` (only if `postgres` has CREATE there; checked, not assumed) | No PUBLIC EXECUTE | PUBLIC EXECUTE |
| D-T12e | The ACL and owner of **every existing function outside `public`**, before and after Stage D | Identical | Identical |
| D-T12f | New function created in `public` by `supabase_admin` | PUBLIC EXECUTE (unaffected) | PUBLIC EXECUTE |
| D-T12g | `create extension pg_trgm schema extensions` as `postgres` (rolled back): owner of `extensions.similarity(text,text)` and PUBLIC EXECUTE | Recorded. If the owner is `postgres`: no PUBLIC EXECUTE. If another role: PUBLIC EXECUTE (unaffected) | Recorded; PUBLIC EXECUTE |
| D-T17 | After the Stage D rollback | Role-wide default still present | — |

D-T12a–e are in `supabase/tests/stage_d_role_tests.sql` (or the harness for D-T12e). D-T12f and
D-T12g are in `scripts/tests/test-stage-d.sh`, because they need `supabase_admin` or create an
extension.

**What these tests cannot show:**
- how the **hosted** project's `supautils` configuration treats `CREATE EXTENSION`;
- which other roles create functions there.

A read-only look at hosted function owners would need a separate approval (for example the ACL
inventory at D1).

## 4. Recommendation (unchanged)

Approve D-OPT-1 once D-T12c–g pass locally and D-T12g's observation has been reviewed. If you
decline, build with `--opt1=no`. Nothing role-wide is changed or checked, and every future migration
must revoke PUBLIC EXECUTE itself, as Phase 2 section 9 does.
