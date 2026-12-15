#!/usr/bin/env bash
# demo.sh - paced logscope demo for a screen recording (helper, not in the appendix).
# Shows each command in bold, waits for Enter, then runs it. Temporary files are removed on exit.
# Usage: tools/demo.sh      Non-interactive check: yes '' | tools/demo.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT TERM

step() {  # step COMMAND... - print the command in bold, wait for Enter, run it, show the exit status
  local rc=0
  printf '\n\033[1m$ %s\033[0m ' "$*"
  read -r _ || true
  "$@" < /dev/null || rc=$?
  printf '[exit status %d]\n' "$rc"
}

timed() {  # timed COMMAND... - run a command with its output discarded and print the real time
  local TIMEFORMAT='real %Rs'
  time "$@" > /dev/null
}

main() {
  local log=$tmp/access_1m.log head_copy=$tmp/logscope_head.sh
  step logscope/logscope.sh -h
  step logscope/logscope.sh -n 3 logscope/tests/sample.log
  step logscope/logscope.sh -s 404 logscope/tests/sample.log
  step bats logscope/tests/
  step shellcheck logscope/logscope.sh

  echo; echo "Generating a 1,000,000-line log in $tmp ..."
  logscope/tests/gen_log.sh 1000000 > "$log"
  step timed logscope/logscope.sh "$log"
  step timed logscope/tests/naive_top_ips.sh "$log"

  # copy of logscope with head instead of awk at the end of top(): the pipefail bug
  awk -v repl="    head -n \"\$top_n\"" '/NR <= n/ { print repl; next } 1' logscope/logscope.sh > "$head_copy"
  step diff logscope/logscope.sh "$head_copy"
  step bash "$head_copy" "$log"
  step logscope/logscope.sh "$log"
  echo; echo "Done. Temporary files are removed on exit."
}

main "$@"
