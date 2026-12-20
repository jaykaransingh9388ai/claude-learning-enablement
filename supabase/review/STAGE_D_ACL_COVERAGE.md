# Stage D: what the privilege checks cover, and what they do not

> **Version 3 (v4 package), 2026-12-12. Nothing was executed.** v4 extends Q11 to column privileges
> and grant options (section 5a) and widens the all-grantees inventory (section 4, v4 note).
> Version 2 (v3 package): you approved ACL-1 to ACL-3; they are
> implemented in parts 10 and 30 of the v3 package (section 5). Sections 1–4 describe the v2 state;
> where v3 changes it, section 5 says so. The exclusions for roles other than PUBLIC, anon,
> authenticated and (on the admin objects only) `service_role` still stand.

## 1. The short answer

The pre-flight (part 10) and the post-check (part 30) check privileges **exactly** for three
grantees only:
- `PUBLIC`;
- `anon`;
- `authenticated`.

These are the grantees a browser request can act as. For them, every privilege is listed: nothing
missing and nothing extra.

They do **not** prove that the privileges of any **other** role are exact. Examples are the owner
`postgres`, `service_role` and `supabase_admin`. A passing pre-flight or post-check says nothing
about those roles. Where earlier documents said "exactly the 15 table grants" or "exact C3 function
grants", that means: **for `PUBLIC`, `anon` and `authenticated`**. The wording has been corrected
in the v2.1 documents (section 6).

## 2. What each check covers

| Check | Object scope | Grantees checked exactly | Other grantees |
|---|---|---|---|
| P3 / Q2 table privileges | Tables in `public` | PUBLIC, anon, authenticated | **Not checked** |
| P4 / Q3 column privileges | Columns in `public` | PUBLIC, anon, authenticated | **Not checked** |
| Q4 sequence privileges | Sequences in `public` | PUBLIC, anon, authenticated (must be none) | **Not checked** |
| P5 / Q5 function EXECUTE | Functions in `public` | PUBLIC, anon, authenticated | **Not checked** |
| P2 / Q6 function owner | Functions in `public` | — | Owner must be `postgres` (all roles: checked) |
| P7c / Q9 CREATE on schema `public` | Schema `public` | PUBLIC, anon, authenticated | **Not checked** |
| P8 / Q10 / part 54 future-object defaults | `postgres`'s defaults **in `public`** | anon, authenticated (P8 also PUBLIC) | Other roles' defaults, and other grantees in `postgres`'s defaults: **not checked** |
| Part 41 (D-OPT-1) | `postgres`'s role-wide default for functions | PUBLIC only (must have none) | **Not checked** |
| P6 / Q7 RLS and policy names | All tables in `public` | Applies to every role without BYPASSRLS | Policy **text** is not compared, only names (the Phase 2 suite tests behaviour) |

Owner privileges of `postgres` are deliberately outside P3–P5. The owner can always grant itself
anything, so checking its ACL adds no protection.

## 3. Exclusions and why

| Excluded | Why it is excluded from the exact checks | How it is covered instead |
|---|---|---|
| `postgres` (owner, SQL Editor) | It owns the objects. An owner's ACL can always be changed by the owner, so asserting it protects nothing | Ownership itself is asserted for functions (Q6). Table ownership: **v3 asserts it** (P1b, Q1b; section 5) |
| `service_role` (the server key) | Not reachable from the browser. It has BYPASSRLS on Supabase, so RLS does not limit it anyway. Its table grants come from Supabase's defaults and differ between projects. The hosted C1 row 18 was passed to the reviewers only as a summary of `postgres`'s anon/authenticated entries, so its hosted state is **not known** | Phase 2 changes it in only 3 places: SELECT only on `admin_allowlist` and `admin_role_events`; no privilege on `admin_role_events_id_seq`; no EXECUTE on `bootstrap_admin` and `revoke_admin`. The Phase 2 suite tests 3 of them by behaviour (A21, A22, A23). **None is asserted by part 30** (gap ACL-1) |
| `supabase_admin`, `supabase_auth_admin`, `supabase_storage_admin`, `dashboard_user`, `pgbouncer`, `authenticator` | Platform roles. Stage D does not and cannot (from the SQL Editor) change them | `authenticator` has no table privileges of its own; it switches to anon, authenticated or service_role. The other roles are platform-managed. Inventory in section 4 |
| Predefined roles (`pg_read_all_data`, `pg_write_all_data`, …) | They act through **membership**, not ACL entries, so no ACL check can show them. `postgres` is a member of `pg_read_all_data` on Supabase | Inventory section 4 (memberships of the API roles) |
| Role memberships and attributes (who can become `anon` or `authenticated`; BYPASSRLS) | Not privileges on objects | Inventory section 4 |
| Schemas other than `public` (`auth`, `storage`, `extensions`, `graphql_public`, …) | Platform-managed; Stage D creates nothing there | Out of scope. D-OPT-1 affects them; see `STAGE_D_OPT1_IMPACT.md` |
| Other roles' default privileges (for example `supabase_admin`'s full defaults in `public`) | Stage D changes only `postgres`'s defaults | Risk F16; inventory section 4 |

## 4. All-grantees inventory

`supabase/reports/acl_inventory_all_grantees.sql` (new, read-only, parser-checked) lists **every**
entry, for **every** grantee. NULL ACLs are expanded to their implicit owner and PUBLIC entries. It
covers:
- every non-system schema;
- every relation, column and function in `public`, with owners;
- every default-privilege entry of every role, in each schema and role-wide;
- the memberships of `anon`, `authenticated`, `service_role`, `postgres` and `authenticator`;
- the superuser, BYPASSRLS, inherit and login attributes of the access-relevant roles.

**v4:** every entry held WITH GRANT OPTION is marked `grantable` (before v4 only relation entries
were). The role attributes are listed for **every** role except the built-in `pg_*` roles, so a role
left behind by a test, or created by anything else, shows up as a difference.

**Where it runs:**
- **Local rehearsal (in the plan, not yet run).** The harness saves it at four points:
  - after Stage C (`acl_c3.tsv`);
  - after each Stage D build (`acl_d.tsv`);
  - after each rollback (`acl_rb.tsv`);
  - after re-application (`acl_d2.tsv`).

  It also compares:
  - after-rollback with after-Stage-C: they must be identical, except the expected
    `default_privilege` rows of `postgres` in `public`, plus the role-wide row if D-OPT-1 = yes;
  - re-applied with first-applied: they must be identical.

  These comparisons cover **all** grantees, including `service_role`. They are the local evidence
  that a rollback restores every role's ACL, not only the browser roles'.
- **Hosted:** only with a separate approval. A read-only run at D1 (before) and D4 (after) would
  give the real hosted inventory. **No hosted inventory exists today**, so no statement about hosted
  `service_role` or platform-role privileges can be made.

**Not deliverable now:** an observed **hosted** inventory, because that needs a query run on
Development. The rehearsal produces local inventories only. Supabase's hosted defaults for
`service_role` may differ from the local images.

## 5. Additions ACL-1 to ACL-3 (approved; implemented in v3)

| ID | Proposal | Effect |
|---|---|---|
| ACL-1 | Add a check Q11 to part 30. On `admin_allowlist` and `admin_role_events`, `service_role` holds exactly SELECT. On `admin_role_events_id_seq`, it holds nothing. On `bootstrap_admin` and `revoke_admin`, it has no EXECUTE | Makes Phase 2's `service_role` hardening part of the fail-closed post-check. Independent of the unknown hosted defaults, because Phase 2 sets these explicitly |
| ACL-2 | Assert table ownership (`postgres`) for all 14 tables in P1/Q1 | Closes the ownership gap noted in section 3 |
| ACL-3 | Reword the success notices to "… for PUBLIC, anon and authenticated" | Wording only |

**Decision: YES (all three).** Implemented in v3 as follows:

| ID | Where | What exactly |
|---|---|---|
| ACL-1 | Part 30, **Q11** | Q11a: `service_role`'s **direct** ACL entries on `admin_allowlist`, `admin_role_events`, `admin_role_events_id_seq`, `bootstrap_admin(uuid)` and `revoke_admin(uuid, text)` must be exactly `admin_allowlist SELECT` and `admin_role_events SELECT`. Q11b: the **effective** privileges (`has_table_privilege`, `has_sequence_privilege`, `has_function_privilege`, which include membership and PUBLIC) must agree: SELECT only on the two tables, nothing on the sequence, no EXECUTE on the two functions. `service_role` is **not** checked on any other object |
| ACL-2 | Part 10, **P1b**; part 30, **Q1b** | Every relation in `public` (tables, views, sequences, …) must be owned by `postgres`: the 8 Stage C tables before Stage D, the 14 tables and the sequence after it |
| ACL-3 | Notices of parts 10 and 30 | They now name the roles: "exact privileges for PUBLIC, anon and authenticated (other roles not checked)" and "service_role on admin objects: … (service_role not checked elsewhere; other roles not checked)" |

A failure of Q1b or Q11 stops Stage D with `STOP (Stage D state check): …` and nothing is committed,
like every other check. The rollback file runs part 30 first, so the same checks also guard the
rollback. P1b runs in the Stage C check (part 10) of both files.

## 5a. Q11 in v4: column privileges and grant options

v3's Q11 looked only at table, sequence and function ACLs, and ignored the grant option. v4:

| Check | What it reads | Must be | Covers |
|---|---|---|---|
| Q11a | `service_role`'s **direct** ACL entries on the 2 admin tables, their sequence and the 2 admin functions, **with the grant option** (`aclexplode().is_grantable`) | Exactly `admin_allowlist SELECT` and `admin_role_events SELECT`, neither grantable. An entry held WITH GRANT OPTION appears as `… SELECT WITH GRANT OPTION` and fails | Direct table-level grants and grant options |
| Q11b | **Effective** privileges (`has_table_privilege`, `has_sequence_privilege`, `has_function_privilege`) | SELECT on the 2 tables; nothing else; **not `SELECT WITH GRANT OPTION`**; nothing on the sequence; no EXECUTE on the 2 functions | Table-level privileges from PUBLIC and inherited membership, including grant options |
| Q11c (new) | **Column ACLs** (`pg_attribute.attacl`) of every column of the 2 admin tables, every grantee that is PUBLIC, `service_role`, or a role `service_role` is a member of (`pg_has_role(…, 'MEMBER')`: direct or indirect, inherited or only through `SET ROLE`) | **None** (with or without grant option) | Direct column grants, column grants to PUBLIC, and column grants to roles that `service_role` can use, even ones it does not inherit |
| Q11d (new) | **Effective column privileges** (`has_column_privilege`) of `service_role` on every column of the 2 admin tables | SELECT on every column (from the table grant); **no** INSERT, UPDATE or REFERENCES; **no** WITH GRANT OPTION of any of the four | Column privileges from any source the server applies: table level, column level, PUBLIC, inherited membership |

Why both Q11c and Q11d: Q11d is what the database would actually allow `service_role` to do. Q11c
also catches a grant that is only reachable through `SET ROLE` (membership without inherit), which
`has_column_privilege` does not count. Negative tests D-T3n–s (`STAGE_D_TEST_PLAN.md`, section C)
show each one rejecting, with the database unchanged afterwards.

Still **not** checked (unchanged from v3):
- `service_role` on any object other than these 5, and in schemas other than `public`.
- Table-level privileges that `service_role` could reach only through `SET ROLE` to a role it does not
  inherit (Q11c covers this for columns only). Assumption, not verified on hosted: `service_role` is
  not a member of any role there. The all-grantees inventory lists its memberships.
- Grant options held by PUBLIC, anon or authenticated: Q2–Q5 compare privilege names only, and do
  not look at `is_grantable` (part 10's P3–P5 likewise). PUBLIC cannot hold a grant option. This was
  outside the v4 request; it is listed as an open observation in `STAGE_D_V4_CHANGELOG.md`.

## 5b. v4.4: grant options for PUBLIC, anon and authenticated, and Q11e (SET ROLE)

Approved 2026-12-12 as P-1 and P-2b (`STAGE_D_CLOSURE_PACKAGE.md` §2–3). This section supersedes two items of the "Still not checked" list in §5a: grant options of anon and authenticated, and table-level privileges through SET ROLE.

### Grant options (P-1)

| Check | v4.4 behaviour |
|---|---|
| P3 (part 10), Q2 (part 30): table privileges | An entry held WITH GRANT OPTION reads `<table> <grantee> <privilege> WITH GRANT OPTION`, so it no longer matches the expected list and the check fails |
| P5, Q5: function EXECUTE | Same: `<function>(<args>) <grantee> WITH GRANT OPTION` |
| Q3: column privileges | Same: `<table>.<column> <grantee> <privilege> WITH GRANT OPTION` |
| P4, Q4 | Unchanged. They already allow no entry at all |

The expected lists themselves are unchanged. PUBLIC cannot hold a grant option.

### Q11e: exact scope

| Dimension | Covered |
|---|---|
| **Objects** (exactly 5) | Tables `public.admin_allowlist` and `public.admin_role_events`; sequence `public.admin_role_events_id_seq`; functions `public.bootstrap_admin(uuid)` and `public.revoke_admin(uuid, text)` |
| **ACLs read** | The object-level ACL of each (`pg_class.relacl` or `pg_proc.proacl`). A NULL ACL is read as the built-in default (`acldefault`), so the owner's implicit entry is included, as in Q11a. Column ACLs are Q11c's |
| **Privileges** | Every privilege type in those ACLs, with or without grant option:<br>• tables: SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER, MAINTAIN;<br>• sequence: USAGE, SELECT, UPDATE;<br>• functions: EXECUTE |
| **Grantees that fail** | Any role R other than `service_role` itself for which `pg_has_role('service_role', R, 'MEMBER')` is true. That is every role `service_role` belongs to, directly or through a chain, **whatever the membership's INHERIT and SET options**. So it covers:<br>(a) roles reachable only through `SET ROLE` (inherit false, set true): the gap closed here;<br>(b) inherited roles (inherit true);<br>(c) memberships with neither option |
| **Not Q11e's** | `service_role`'s own entries (Q11a, exact). PUBLIC's entries (Q11b counts them through `has_*_privilege`; Q2 and Q5 check them exactly) |
| **Expected result** | No entry at all, so Stage D's own state never fails it. On both local images `service_role` is a member of no role (run 3 inventory) |

**Why case (b) also fails.** An inherited membership that grants only SELECT on an admin table would pass Q11b, because SELECT is allowed. Q11e still refuses it. This is deliberate: Phase 2 grants `service_role` its SELECT directly, and any other route to these objects is unexpected.

**Hosted assumption (fail-closed):**
- If the hosted platform made `service_role` a member of a role that holds any privilege on these objects, for example the owner `postgres`, Stage D would stop with a Q11e message and commit nothing.
- The D1 inventory (read-only, optional) lists `service_role`'s memberships beforehand.
- An entry for `authenticated` would also fail if `service_role` were a member of `authenticated`. This is not the case locally and not expected on hosted.

**What Q11e does not do:**
- It does not look at other objects or other schemas.
- It does not check what the roles `service_role` belongs to may do elsewhere.
- PUBLIC is not part of Q11e (see the "Not Q11e's" row).

**Tests** (`STAGE_D_TEST_PLAN.md` §C): D-T3x (table), D-T3x2 (indirect chain, with grant option), D-T3y (sequence), D-T3z (function).
- Each creates a membership usable only through SET ROLE.
- Each first checks the premise in the same transaction: SET is true, USAGE is false, the role holds the privilege, and `service_role` does not hold it effectively.
- Each requires the Q11e entry and requires the other checks named for that case not to fire. All four exclude Q11a and Q11b; D-T3x and D-T3x2 also exclude Q11c and Q11d; D-T3y excludes Q4 and D-T3z excludes Q5.
- Each has a `-x` unchanged-database case.

**Still not checked after v4.4:**
- `service_role` on any other object or schema;
- other roles' privileges, apart from PUBLIC, anon and authenticated exactly and the Q11e grantees on the 5 objects;
- what is actually configured on hosted Supabase. These are local results only, and run 4 is not yet run.

## 6. Wording corrected in the documents (v2.1)

The following now say "for PUBLIC, anon and authenticated" where they previously said only
"exact":
- `STAGE_D_SECURITY_DESIGN.md` §3b;
- `STAGE_C_FINAL_AUDIT.md` §9;
- `STAGE_D_V2_CHANGELOG.md` item 2;
- `supabase/stage-d/README.md`.

No SQL file was changed.
