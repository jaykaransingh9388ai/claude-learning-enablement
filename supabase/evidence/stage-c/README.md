# Stage C evidence archive (development project `efvgqmkjscwwmosathan`)

This folder holds the C3 files the owner **already has**. **Do not run C3 again or any other
hosted query to fill it.** Each slot is filled only by copying an existing file. A file that cannot
be found stays listed as missing; it is never recreated.

| Slot | File to place here | What it is | Status |
|---|---|---|---|
| G1 | `c3_snapshot.csv` | The C3 environment-snapshot export from the SQL Editor (`supabase/reports/environment_snapshot.sql`, run after C2) | **Not available: accepted evidence limitation** (owner decision 2026-12-12, `BACKUP_RESTORE_EVIDENCE.md` 9.11b). May still be archived if found |
| G2 | `c3_checker_output.txt` | The full console output of `scripts/check-stage-c-snapshots.py c3 <C1 export> <C3 export>`, including the two SHA-256 lines it prints first and the final `C3 OK (permissions: variant dxtm-defaults)` | **Not available: accepted evidence limitation** (owner decision 2026-12-12, `BACKUP_RESTORE_EVIDENCE.md` 9.11b). May still be archived if found |
| G3 | `c1_c3_schema_comparison.txt` (and, if kept, `c3_schema_report.csv`) | The output of the C1 → C3 schema comparison, and the C3 schema report export | **Not available: accepted evidence limitation** (owner decision 2026-12-12, `BACKUP_RESTORE_EVIDENCE.md` 9.11b). May still be archived if found |
| (C1) | `c1_snapshot.csv` (optional) | The C1 export already reviewed (`c767c4f94b1788b34541c517f7d33c0cf739714f7624fe537cf93f5502bfea74`) | Optional |
| G4 | — | A record of the C3 approval, in `BACKUP_RESTORE_EVIDENCE.md` 9.11 | **Recorded 2026-12-12**: the owner's confirmation, verbatim, in 9.11a |

## How to archive (no database involved)

1. Copy the files you already have into this folder under the names above. Do not edit them.
2. Record their hashes, and paste the output into `BACKUP_RESTORE_EVIDENCE.md` 9.11:

   ```bash
   sha256sum supabase/evidence/stage-c/*.csv supabase/evidence/stage-c/*.txt
   ```

3. Optional offline cross-check. This reads the two CSV files only; it does not touch any
   database:

   ```bash
   python3 -I scripts/check-stage-c-snapshots.py c3 supabase/evidence/stage-c/c1_snapshot.csv supabase/evidence/stage-c/c3_snapshot.csv
   ```

   It must print `C3 OK (permissions: variant dxtm-defaults)`, the same as G2.

## What reconciles Stage C (`STAGE_C_FINAL_AUDIT.md` §5)

- **G1/G2:** the checker output shows `C3 OK (permissions: variant dxtm-defaults)`. Its printed
  SHA-256 of the C3 export equals the hash of `c3_snapshot.csv`.
- **G3:** the three `function` rows of the C3 schema report carry these md5 values:
  - `current_user_is_admin()`: `21c0492037f8bb0c165b6e9bcd32d6fe`
  - `handle_new_user()`: `cec40ff59fbbe6ec1e2cdd09ca3575a7`
  - `set_updated_at()`: `4d6804d5850641a33867814c9e76a714`

  Every C1 → C3 difference is "only in B" (created by Stage C).
- **G4:** the owner confirms the 9.11 entry.

When all four hold, Stage C can be recorded as closed (PASS WITH OBSERVATIONS).
