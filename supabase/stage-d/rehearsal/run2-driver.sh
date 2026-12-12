#!/bin/bash
# Run 2: the runbook command per image; stop the harness on its first FAIL line; image 2 only if image 1 exits 0.
cd /home/user/claude-learning-enablement || exit 9
R=/home/user/clh-stage-d-rehearsal/run2
for img in 17.12.0.002 17.12.0.006; do
  echo "=== image $img start $(date -u +%FT%TZ)" >> "$R/run2-driver.log"
  : > "$R/$img.log"
  ( set -o pipefail; PG_IMAGE=supabase/postgres:$img CLH_STAGE_D_OUT="$R/$img" scripts/tests/test-stage-d.sh 2>&1 | tee "$R/$img.log" ) &
  wp=$!
  # watcher: on the first FAIL line, SIGTERM the harness process (its trap cleans up)
  ( tail -n +1 -F "$R/$img.log" 2>/dev/null | grep -m1 --line-buffered -E '^FAIL ' >/dev/null && \
      { hp=$(pgrep -f '^bash scripts/tests/test-stage-d.sh$|scripts/tests/test-stage-d.sh$' | head -1); \
        echo "first FAIL seen; SIGTERM to harness pid $hp at $(date -u +%FT%TZ)" >> "$R/run2-driver.log"; [ -n "$hp" ] && kill -TERM "$hp"; } ) &
  wt=$!
  wait $wp; rc=$?
  kill $wt 2>/dev/null; pkill -f "tail -n \+1 -F $R/$img.log" 2>/dev/null
  echo "exit code: $rc" | tee "$R/$img.exit" >> "$R/run2-driver.log"
  echo "=== image $img end $(date -u +%FT%TZ) exit $rc" >> "$R/run2-driver.log"
  [ "$rc" -eq 0 ] || { echo "STOPPED: image $img did not pass; image 2 not started" >> "$R/run2-driver.log"; exit "$rc"; }
done
echo "BOTH IMAGES PASSED" >> "$R/run2-driver.log"
