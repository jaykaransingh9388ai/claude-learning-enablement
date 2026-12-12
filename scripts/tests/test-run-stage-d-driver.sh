#!/usr/bin/env bash
# Tests of the run driver scripts/tests/run-stage-d-rehearsal.sh, with STUBS only: a stub harness, a stub
# `docker` and a stub stack helper. No Docker daemon, no container, no database is used.
# Usage: scripts/tests/test-run-stage-d-driver.sh   (exit 0 = all passed)
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; DRV="$here/run-stage-d-rehearsal.sh"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
pass=0; fail=0
check() { local d="$1"; shift; if "$@"; then pass=$((pass+1)); echo "PASS  $d"; else fail=$((fail+1)); echo "FAIL  $d"; fi; }
has() { grep -q -- "$2" "$1"; }

# --- stubs --------------------------------------------------------------------------------------------
mkdir -p "$W/bin" "$W/state"
cat > "$W/bin/docker" <<'EOF'
#!/usr/bin/env bash
# stub docker: a resource "exists" while a file of its name exists in $STUB_STATE
case "$1" in
  info) exit 0 ;;
  ps|volume) exit 0 ;;
  network) [[ "$2" == ls ]] && exit 0; [[ -e "$STUB_STATE/$3" ]] ;;
  container) [[ -e "$STUB_STATE/$3" ]] ;;
  *) exit 1 ;;
esac
EOF
cat > "$W/bin/stack" <<'EOF'
#!/usr/bin/env bash
# stub stack helper: `down <name>` removes that stack's resources
[[ "$1" == down ]] && rm -f "$STUB_STATE/$2-db" "$STUB_STATE/$2-auth" "$STUB_STATE/$2-net" && echo "stub down $2"
EOF
# stub harness, behaviour chosen by STUB_MODE: pass | fail | stubborn | setupfail | leak | slow
cat > "$W/bin/harness" <<'EOF'
#!/usr/bin/env bash
out="$CLH_STAGE_D_OUT"; mkdir -p "$out"; id="$$-abcdefgh"; echo "$id" > "$out/RUN_ID"
n="clh-sdtd-s1-$id"; echo "$n" > "$out/STACKS"; touch "$STUB_STATE/$n-db" "$STUB_STATE/$n-auth" "$STUB_STATE/$n-net"
cleanup() { [[ "$STUB_MODE" == leak ]] || rm -f "$STUB_STATE/$n-db" "$STUB_STATE/$n-auth" "$STUB_STATE/$n-net"
  echo "cleanup: no container or network of run $id remains" >&2; }
trap cleanup EXIT
[[ "$STUB_MODE" == stubborn ]] && trap '' TERM || trap 'echo "terminated" >&2; exit 143' TERM
echo "PASS  L0  stub"
case "$STUB_MODE" in
  pass|leak) echo "PASS  A  stub"; echo "RESULT: 2 passed, 0 failed"; exit 0 ;;
  setupfail) echo "SETUP FAILED: stub" >&2; exit 1 ;;
  slow) for _ in $(seq 1 60); do sleep 1; done; echo "RESULT: 1 passed, 0 failed"; exit 0 ;;
  fail|stubborn) echo "FAIL  B  stub failure"; for _ in $(seq 1 60); do echo "PASS  later  should not be reached"; sleep 1; done; exit 0 ;;
esac
EOF
chmod +x "$W/bin/"*
export STUB_STATE="$W/state" CLH_DRIVER_HARNESS="$W/bin/harness" CLH_DRIVER_STACK="$W/bin/stack" CLH_DRIVER_DOCKER="$W/bin/docker"
run() { local mode="$1" dir="$2"; shift 2; STUB_MODE="$mode" "$DRV" "$dir" "$@" >"$dir.console" 2>&1; echo $? > "$dir.rc"; }

# 1. both images pass
run pass "$W/r1" img1 img2
check "1 pass: driver exit 0" test "$(cat "$W/r1.rc")" = 0
check "1 pass: both images ran" bash -c "[[ -s '$W/r1/img1.stdout.log' && -s '$W/r1/img2.stdout.log' ]]"
check "1 pass: harness exit status recorded separately (0)" test "$(cat "$W/r1/img1.exit")" = 0
check "1 pass: stderr captured separately (cleanup line)" has "$W/r1/img1.stderr.log" '^cleanup: no container'
check "1 pass: stdout has no stderr lines" bash -c "! grep -q cleanup '$W/r1/img1.stdout.log'"
check "1 pass: exact-name verification CLEAN" has "$W/r1/img1.cleanup-verification.txt" '^CLEAN$'
check "1 pass: driver log says ALL IMAGES PASSED" has "$W/r1/driver.log" 'ALL IMAGES PASSED'

# 2. first FAIL: SIGTERM, the harness cleans up, the next image is not started
run fail "$W/r2" img1 img2
check "2 fail: driver exit 1" test "$(cat "$W/r2.rc")" = 1
check "2 fail: SIGTERM recorded" has "$W/r2/driver.log" 'SIGTERM to harness pid'
check "2 fail: harness exit status 143 recorded" test "$(cat "$W/r2/img1.exit")" = 143
check "2 fail: trap messages kept in stderr" bash -c "grep -q '^terminated' '$W/r2/img1.stderr.log' && grep -q '^cleanup: no container' '$W/r2/img1.stderr.log'"
check "2 fail: stopped before later cases" bash -c "! grep -q 'should not be reached' '$W/r2/img1.stdout.log' || [[ \$(grep -c 'should not be reached' '$W/r2/img1.stdout.log') -le 2 ]]"
check "2 fail: exact-name verification CLEAN" has "$W/r2/img1.cleanup-verification.txt" '^CLEAN$'
check "2 fail: image 2 not started" test ! -e "$W/r2/img2.stdout.log"
check "2 fail: no SIGKILL" bash -c "! grep -q SIGKILL '$W/r2/driver.log'"

# 3. harness ignores SIGTERM: bounded wait, SIGKILL, forced exact-name cleanup, all recorded
CLH_DRIVER_TERM_WAIT=3 run stubborn "$W/r3" img1
check "3 stubborn: driver exit 1" test "$(cat "$W/r3.rc")" = 1
check "3 stubborn: timeout and FORCED TERMINATION recorded" bash -c "grep -q 'TIMEOUT: harness still running 3s after SIGTERM; FORCED TERMINATION (SIGKILL)' '$W/r3/driver.log'"
check "3 stubborn: harness exit status 137 recorded" test "$(cat "$W/r3/img1.exit")" = 137
check "3 stubborn: forced cleanup by exact name recorded" has "$W/r3/driver.log" 'force cleanup: .* down clh-sdtd-s1-'
check "3 stubborn: exact-name verification CLEAN after forced cleanup" has "$W/r3/img1.cleanup-verification.txt" '^CLEAN$'

# 4. run limit exceeded without any FAIL: SIGTERM, recorded as TIMEOUT, not passed
CLH_DRIVER_RUN_LIMIT=2 run slow "$W/r4" img1 img2
check "4 run limit: TIMEOUT recorded" has "$W/r4/driver.log" 'TIMEOUT: run limit of 2s exceeded; SIGTERM'
check "4 run limit: harness exit status 143, driver exit 1" bash -c "[[ \$(cat '$W/r4/img1.exit') == 143 && \$(cat '$W/r4.rc') == 1 ]]"
check "4 run limit: image 2 not started" test ! -e "$W/r4/img2.stdout.log"

# 5. setup failure: not passed, next image not started
run setupfail "$W/r5" img1 img2
check "5 setup failure: driver exit 1, status 1 recorded" bash -c "[[ \$(cat '$W/r5.rc') == 1 && \$(cat '$W/r5/img1.exit') == 1 ]]"
check "5 setup failure: SETUP FAILED kept in stderr" has "$W/r5/img1.stderr.log" '^SETUP FAILED'
check "5 setup failure: image 2 not started" test ! -e "$W/r5/img2.stdout.log"

# 6. harness claims cleanup but leaves resources: the independent check catches it (exit 3)
run leak "$W/r6" img1 img2
check "6 leak: driver exit 3" test "$(cat "$W/r6.rc")" = 3
check "6 leak: PRESENT resources listed, NOT CLEAN" bash -c "grep -q '^PRESENT container clh-sdtd-s1-' '$W/r6/img1.cleanup-verification.txt' && grep -q '^NOT CLEAN' '$W/r6/img1.cleanup-verification.txt'"
check "6 leak: image 2 not started" test ! -e "$W/r6/img2.stdout.log"
rm -f "$STUB_STATE"/*

# 7. refusals: run folder inside the repository, non-empty run folder
mkdir -p "$W/r7"; touch "$W/r7/x"
STUB_MODE=pass "$DRV" "$W/r7" img1 >/dev/null 2>&1; check "7 non-empty run folder refused (exit 2)" test $? = 2
STUB_MODE=pass "$DRV" "$here/../../.driver-test-must-not-exist" img1 >/dev/null 2>&1; rc=$?
check "7 run folder inside the repository refused (exit 2)" test $rc = 2
check "7 nothing created inside the repository" test ! -e "$here/../../.driver-test-must-not-exist"

echo "RESULT: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
