# Stage D parts (development only)

These files are **parts**, not runnable scripts. `scripts/build-dev-sql.sh` assembles them, with
the development guard, into **one** transaction (one `begin;`, one `commit;`). Never paste a part on
its own. Design: `supabase/review/STAGE_D_SECURITY_DESIGN.md`.

```
scripts/build-dev-sql.sh stage-d          <dev-ref> --opt1=yes|no --opt2=yes|no
scripts/build-dev-sql.sh stage-d-rollback <dev-ref> --opt1=yes|no --opt2=yes|no   # same options as the applied file
```

Both options are required; there is no default. The output is
`dev-run/<action>-opt1<yes|no>-opt2<yes|no>-<ref>.sql`.

| Part | Role | In `stage-d` | In `stage-d-rollback` |
|---|---|---|---|
| `10_preflight_stage_c_state.sql` | Exact Stage C state (refuses anything else) | Pre-flight | Final check |
| Phase 2 migration (`supabase/migrations/…_phase2_security_hardening.sql`) | Unchanged | Yes | — |
| `20_restrict_future_object_defaults.sql` | Defaults of `postgres` in `public`: nothing for anon/authenticated | Yes (mandatory) | — (kept) |
| `21_opt1_yes_apply.sql` / `21_opt1_no.sql` | D-OPT-1 statement / notice only | One of them | — |
| `22_opt2_yes_apply.sql` | D-OPT-2 statement | If D-OPT-2 = yes | — |
| `30_postcheck_stage_d_state.sql` | Exact Stage D state (v4.2: starts with Q0, all named objects must exist) | Final check | Pre-flight, first (v4.2) |
| `41_assert_opt1_applied.sql` | D-OPT-1 check | If D-OPT-1 = yes | If D-OPT-1 = yes (before and after) |
| `42_assert_opt2_applied.sql` / `42_assert_opt2_declined.sql` | D-OPT-2 check | One of them | One of them (pre-flight) |
| `50_rollback_refuse_if_data.sql` | Refuse if any account or row exists | — | Second, after part 30 (v4.2; first before v4.2) |
| Phase 2 rollback (`supabase/rollback/…_down.sql`) | Unchanged except its `begin;`/`commit;` lines | — | Yes |
| `supabase/dev/02_restrict_initial_schema_privileges.sql` | Unchanged C2 file: back to the 15 grants | — | Yes |
| `52_rollback_restore_c3_function_privileges.sql` | Trigger functions back to PUBLIC only | — | Yes |
| `53_rollback_reset_opt2.sql` | `set_updated_at()` back to its C3 definition | — | If D-OPT-2 = yes |
| `54_assert_future_defaults_restricted.sql` | Defaults kept after the rollback | — | Yes |

Privilege checks in parts 10 and 30 are exact for `PUBLIC`, `anon` and `authenticated`. v3 adds
(ACL-1 to ACL-3): table ownership by `postgres` (P1b, Q1b) and `service_role` on the 5 Phase 2 admin
objects (Q11; v4 adds their column privileges and rejects grant options; v4.4 adds Q11e, privileges
reachable through role membership including SET ROLE). v4.4 also rejects grant options held by `anon`
or `authenticated` (P3/P5, Q2/Q3/Q5). Other roles, and
`service_role` elsewhere, are not checked
(`supabase/review/STAGE_D_ACL_COVERAGE.md`).

`generated/` holds review copies of all 8 assembled files. `logs/` holds the file-level test logs.
No part has been executed against any database.
