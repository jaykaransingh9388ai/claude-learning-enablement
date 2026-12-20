# Stage D v4.1: focused clarification

> 2026-12-12. Sources commit **`9b17448`**; generated files **`1f76b39`**. Supersedes v4 (`8a5670b`).
> **Nothing was executed.** No rehearsal, no Docker, no database. The Phase 2 migration (`c23133c0…`)
> and rollback (`0ddbf2ce…`) are unchanged.

## 1. Q11c: PUBLIC and `pg_has_role()`

**v4 condition:** `x.grantee = 0 or pg_has_role('service_role', x.grantee, 'MEMBER')`.

SQL does not guarantee that the left side of `OR` is evaluated first. The planner may evaluate the
conditions in any order. In v4, `pg_has_role()` could therefore receive OID 0 (PUBLIC), which is not
a role. Whether that raises an error or returns false is not documented, so v4 relied on undocumented
behaviour.

**v4.1 condition** (part 30, line 213):

```sql
and case when x.grantee = 0 then true else pg_has_role('service_role', x.grantee, 'MEMBER') end
```

CASE evaluates its branches in order, so only real role OIDs reach `pg_has_role()`. OID 0 takes the
`then true` branch. This is a documented PostgreSQL guarantee for non-constant arguments. The result
is unchanged: PUBLIC entries are reported, and role entries are reported when `service_role` is a
member. ACL entries cannot name a dropped role, because PostgreSQL refuses to drop a role that still
holds privileges.

## 2. D-T3s exercises the PUBLIC path

D-T3s inserts `grant references (reason) on public.admin_role_events to public`. That creates a column
ACL entry with grantee OID 0.

| Path | Why it fires | Required text in the STOP message |
|---|---|---|
| Q11d (effective) | PUBLIC privileges apply to every role, so `has_column_privilege('service_role', …, 'REFERENCES')` is true | `Q11d service_role effective column privileges`, `admin_role_events.reason REFERENCES` |
| Q11c, PUBLIC branch of the CASE (new requirement in v4.1) | Grantee OID 0, shown as `PUBLIC` | `Q11c service_role column privileges`, `admin_role_events.reason PUBLIC REFERENCES` |

`admin_role_events.reason REFERENCES` appears only in the Q11d message. Q11c and Q3 write
`… reason PUBLIC REFERENCES`, which does not contain that text. So the Q11d rejection is captured on
its own. After the case, D-T3s-x confirms the database is unchanged.

## 3. Outside Q11 coverage: table-level privileges reachable only through SET ROLE

This is documented in three places:
- part 30, Q11 header comment (new in v4.1);
- `STAGE_D_ACL_COVERAGE.md` §5a, "Still not checked";
- `STAGE_D_V4_CHANGELOG.md` §7, item 3.

Q11a reads direct entries only. Q11b counts inherited privileges only. Q11c covers the SET-ROLE-only
route for **columns** only.

## 4. Revised files

| File | SHA-256 | Change |
|---|---|---|
| `supabase/stage-d/30_postcheck_stage_d_state.sql` | `c0bc9f0c…90c7` | CASE in Q11c; scope comment |
| `scripts/tests/test-stage-d.sh` | `0770c1e3…41c6` | D-T3s also requires the Q11c label |
| 8 generated files | `STAGE_D_HASH_REGISTER.md` v4.1 | Only line 1 and the 6 changed part-30 lines differ from v4 |
| `STAGE_D_HASH_REGISTER.md` | — | v4.1; v4 hashes superseded |
| `STAGE_D_TEST_PLAN.md` | — | D-T3s row |
| `supabase/stage-d/logs/v4.1-*.log` | — | New |

The v4.1 static-check results were:
- builder tests: 147 passed;
- parser: 24 of 24 files;
- `bash -n` and shellcheck: clean;
- generated files: 8/8 equal a fresh build, and only part 30 changed;
- the Phase 2 migration and rollback: unchanged.

One correction in the log: the first version of my `pg_has_role` check also counted the 2 new comment
lines and reported FAIL. The log was corrected to count code lines only, and records this.
