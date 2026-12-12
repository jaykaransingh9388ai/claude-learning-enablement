#!/usr/bin/env bash
# Stage D local rehearsal: run driver (R5). LOCAL ONLY: it starts scripts/tests/test-stage-d.sh, which
# uses throwaway Docker containers on 127.0.0.1. It never contacts a Supabase project.
#
# Usage: scripts/tests/run-stage-d-rehearsal.sh <run folder> [image ...]
#   <run folder>  a NEW, empty folder outside the repository, e.g. ../clh-stage-d-rehearsal/run3
#   images        default: 17.12.0.002 17.12.0.006 (supabase/postgres tags), run one after another
#
# For each image it:
#   - starts the harness directly (its own PID, not a guess), with stdout and stderr in separate files:
#       <image>.stdout.log   PASS/FAIL lines, RESULT line
#       <image>.stderr.log   SETUP FAILED, trap messages (terminated, cleanup: …, CLEANUP INCOMPLETE …)
#   - stops on the FIRST "FAIL " line: sends SIGTERM to the harness, so its own traps clean up;
#   - waits at most CLH_DRIVER_TERM_WAIT seconds (default 300) for the harness to exit after SIGTERM, and
#     at most CLH_DRIVER_RUN_LIMIT seconds (default 5400) for a whole image. If the harness is still running
#     then, it records the timeout, sends SIGKILL (forced termination, recorded), and removes exactly the
#     stacks listed in <results>/STACKS with the stack helper's `down` (the same command the harness's own
#     cleanup uses), recording each name;
#   - records the harness's own exit status in <image>.exit (not the status of a pipeline);
#   - verifies cleanup independently, by exact name, for every stack in <results>/STACKS
#     (<name>-db, <name>-auth containers; <name>-net network), and records the counts of all containers,
#     clh networks and volumes before and after, in <image>.cleanup-verification.txt;
#   - starts the next image only if this one passed: exit 0, no FAIL, a "RESULT: n passed, 0 failed" line,
#     the harness's "cleanup: no container or network of run … remains" line, and the exact-name check clean.
# Everything is written under <run folder>; driver.log records each step with UTC times.
# Exit: 0 all images passed; 1 an image failed or was stopped; 2 usage / setup problem; 3 cleanup not clean.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; root="$(cd "$here/../.." && pwd)"
HARNESS="${CLH_DRIVER_HARNESS:-$here/test-stage-d.sh}"     # override only for testing the driver itself
STACK="${CLH_DRIVER_STACK:-$here/local-supabase-stack.sh}"  # override only for testing the driver itself
DOCKER="${CLH_DRIVER_DOCKER:-docker}"                       # override only for testing the driver itself
TERM_WAIT="${CLH_DRIVER_TERM_WAIT:-300}"; RUN_LIMIT="${CLH_DRIVER_RUN_LIMIT:-5400}"

[[ $# -ge 1 ]] || { echo "usage: $0 <new run folder outside the repository> [image ...]" >&2; exit 2; }
RUN="$1"; shift
IMAGES=("$@"); [[ ${#IMAGES[@]} -gt 0 ]] || IMAGES=(17.12.0.002 17.12.0.006)
case "$TERM_WAIT$RUN_LIMIT" in *[!0-9]*) echo "CLH_DRIVER_TERM_WAIT and CLH_DRIVER_RUN_LIMIT must be whole seconds" >&2; exit 2;; esac
RUN="$(realpath -m -- "$RUN")"
case "$RUN/" in "$root"/*) echo "the run folder must be outside the repository" >&2; exit 2;; esac
mkdir -p "$RUN" || exit 2
[[ -z "$(ls -A "$RUN")" ]] || { echo "the run folder must be new and empty: $RUN" >&2; exit 2; }
LOG="$RUN/driver.log"
say() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }

counts() { # all containers, clh networks, volumes (a daemon that does not answer is recorded as such)
  if ! timeout 30 "$DOCKER" info >/dev/null 2>&1; then echo "docker daemon not answering: counts unavailable"; return; fi
  echo "containers=$("$DOCKER" ps -a -q | grep -c .) clh-networks=$("$DOCKER" network ls --format '{{.Name}}' | grep -c '^clh') volumes=$("$DOCKER" volume ls -q | grep -c .)"
}

verify_cleanup() { # verify_cleanup <results folder> <output file>; returns 0 only if every named resource is absent
  local res="$1" out="$2" n x bad=0
  {
    echo "# Exact-name cleanup verification, $(date -u +%FT%TZ)"
    if ! timeout 30 "$DOCKER" info >/dev/null 2>&1; then echo "UNVERIFIED: the Docker daemon does not answer"; return 1; fi
    if [[ ! -s "$res/STACKS" ]]; then echo "no STACKS file (no stack was created)"; fi
    [[ -s "$res/RUN_ID" ]] && echo "run id: $(cat "$res/RUN_ID")"
    while IFS= read -r n; do
      [[ -z "$n" ]] && continue
      [[ "$n" =~ ^clh-sdtd-s[1-5]-[0-9]+-[A-Za-z0-9]{8}$ ]] || { echo "REFUSED unexpected name in STACKS: $n"; bad=1; continue; }
      for x in "$n-db" "$n-auth"; do
        if "$DOCKER" container inspect "$x" >/dev/null 2>&1; then echo "PRESENT container $x"; bad=1; else echo "absent  container $x"; fi
      done
      if "$DOCKER" network inspect "$n-net" >/dev/null 2>&1; then echo "PRESENT network $n-net"; bad=1; else echo "absent  network $n-net"; fi
    done < <(cat "$res/STACKS" 2>/dev/null)
    echo "after: $(counts)"
    [[ $bad -eq 0 ]] && echo "CLEAN" || echo "NOT CLEAN"
  } > "$out" 2>&1
  return $bad
}

force_remove() { # after SIGKILL the harness traps cannot run: remove exactly the recorded stacks
  local res="$1" n
  while IFS= read -r n; do
    [[ "$n" =~ ^clh-sdtd-s[1-5]-[0-9]+-[A-Za-z0-9]{8}$ ]] || { say "force cleanup: REFUSED unexpected name $n"; continue; }
    say "force cleanup: $STACK down $n"
    "$STACK" down "$n" >>"$LOG" 2>&1 || say "force cleanup: down $n returned non-zero"
  done < <(cat "$res/STACKS" 2>/dev/null)
}

say "driver start; repository $(git -C "$root" rev-parse --short=12 HEAD); images: ${IMAGES[*]}; term wait ${TERM_WAIT}s; run limit ${RUN_LIMIT}s"
say "before: $(counts)"
overall=0
for img in "${IMAGES[@]}"; do
  res="$RUN/$img"; out="$RUN/$img.stdout.log"; err="$RUN/$img.stderr.log"
  say "=== image $img: start"
  PG_IMAGE="supabase/postgres:$img" CLH_STAGE_D_OUT="$res" "$HARNESS" >"$out" 2>"$err" </dev/null &
  hp=$!; say "harness pid $hp"
  start=$SECONDS; stopped=""; termed_at=""; killed=""
  while kill -0 "$hp" 2>/dev/null; do
    if [[ -z "$termed_at" ]] && grep -q '^FAIL ' "$out" 2>/dev/null; then
      stopped="first FAIL: $(grep -m1 '^FAIL ' "$out" | cut -c1-200)"
      say "$stopped"; say "SIGTERM to harness pid $hp"; kill -TERM "$hp" 2>/dev/null; termed_at=$SECONDS
    elif [[ -z "$termed_at" ]] && (( SECONDS - start > RUN_LIMIT )); then
      stopped="run limit of ${RUN_LIMIT}s exceeded"; say "TIMEOUT: $stopped; SIGTERM to harness pid $hp"
      kill -TERM "$hp" 2>/dev/null; termed_at=$SECONDS
    elif [[ -n "$termed_at" ]] && (( SECONDS - termed_at > TERM_WAIT )); then
      killed="yes"; say "TIMEOUT: harness still running ${TERM_WAIT}s after SIGTERM; FORCED TERMINATION (SIGKILL) of pid $hp"
      kill -KILL "$hp" 2>/dev/null; break
    fi
    sleep 1
  done
  wait "$hp"; rc=$?
  echo "$rc" > "$RUN/$img.exit"
  say "harness exit status $rc after $((SECONDS - start))s${termed_at:+ (SIGTERM sent)}${killed:+ (SIGKILL sent)}"
  [[ -n "$killed" ]] && force_remove "$res"
  if verify_cleanup "$res" "$RUN/$img.cleanup-verification.txt"; then say "exact-name cleanup check: CLEAN"; clean=1
  else say "exact-name cleanup check: NOT CLEAN or UNVERIFIED (see $img.cleanup-verification.txt)"; clean=0; fi
  harness_clean=$(grep -c '^cleanup: no container or network of run .* remains$' "$err")
  result=$(grep -m1 '^RESULT:' "$out" || true)
  fails=$(grep -c '^FAIL ' "$out")
  say "summary $img: ${result:-no RESULT line}; FAIL lines: $fails; harness cleanup line: $harness_clean; exit $rc"
  if [[ $rc -eq 0 && $fails -eq 0 && "$result" =~ ^RESULT:\ [0-9]+\ passed,\ 0\ failed$ && $harness_clean -eq 1 && $clean -eq 1 ]]; then
    say "=== image $img: PASSED"
  else
    say "=== image $img: NOT PASSED${stopped:+ ($stopped)}; later images are not started"
    [[ $clean -eq 1 ]] && overall=1 || overall=3
    break
  fi
done
say "after: $(counts)"
[[ $overall -eq 0 ]] && say "ALL IMAGES PASSED" || say "DRIVER END: not passed (exit $overall)"
exit $overall
