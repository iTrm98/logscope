#!/usr/bin/env bats
# Tests for logscope.sh - run with: bats tests/
# LOGSCOPE=/path/to/script bats tests/ runs the suite against another copy.

bats_require_minimum_version 1.5.0

setup() {
  LS="${LOGSCOPE:-$BATS_TEST_DIRNAME/../logscope.sh}"
  SAMPLE="$BATS_TEST_DIRNAME/sample.log"
}

entries() {  # count list entry lines ("  count  value") in $output
  grep -cE '^ +[0-9]+  [^ ]' <<< "$output" || true
}

@test "counts valid requests and skips the malformed line" {
  run "$LS" "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"Requests: 10   Unique IPs: 4"* ]]
  [[ $output == *"skipped 1 malformed line(s)"* ]]
}

@test "-s filters by status code" {
  run "$LS" -s 404 "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"Requests: 2 "* ]]
  [[ $output == *"192.0.2.44"* ]]
}

@test "-n limits each list" {
  run "$LS" -n 1 "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"Top 1 client IPs"* ]]
  [ "$(entries)" -eq 3 ]  # one entry per list
}

@test "reads standard input" {
  run bash -c "\"$LS\" < \"$SAMPLE\""
  [ "$status" -eq 0 ]
  [[ $output == *"Requests: 10"* ]]
}

@test "reads gzip-compressed logs" {
  gzip -c "$SAMPLE" > "$BATS_TEST_TMPDIR/sample.log.gz"
  run "$LS" "$BATS_TEST_TMPDIR/sample.log.gz"
  [[ $output == *"Requests: 10"* ]]
}

@test "rejects bad -n and -s values with exit 1" {
  run "$LS" -n abc "$SAMPLE"
  [ "$status" -eq 1 ]
  run "$LS" -n 0 "$SAMPLE"
  [ "$status" -eq 1 ]
  run "$LS" -s 999 "$SAMPLE"
  [ "$status" -eq 1 ]
  run "$LS" -s abc "$SAMPLE"
  [ "$status" -eq 1 ]
}

@test "missing file exits 2" {
  run "$LS" /no/such/file.log
  [ "$status" -eq 2 ]
}

@test "no matching requests exits 3" {
  run "$LS" -s 418 "$SAMPLE"
  [ "$status" -eq 3 ]
}

@test "-h prints usage and exits 0" {
  run "$LS" -h
  [ "$status" -eq 0 ]
  [[ ${lines[0]} == "Usage: "*" [-n N] [-s STATUS] [FILE...]" ]]
}

@test "unknown option -x exits 1 with a message on stderr" {
  run --separate-stderr "$LS" -x "$SAMPLE"
  [ "$status" -eq 1 ]
  [ -z "$output" ]
  [[ $stderr == *"unknown option -x"* ]]
}

@test "-n without a value exits 1 with a message on stderr" {
  run --separate-stderr "$LS" -n
  [ "$status" -eq 1 ]
  [ -z "$output" ]
  [[ $stderr == *"option -n needs a value"* ]]
}

@test "an explicit - reads standard input" {
  run bash -c '"$1" - < "$2"' _ "$LS" "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"logscope report: -"$'\n'"Requests: 10   Unique IPs: 4"* ]]
}

@test "two files are combined and the counts add up" {
  printf '%s\n' '192.0.2.99 - - [14/Dec/2026:11:00:00 +0300] "GET /new HTTP/1.1" 500 1000 "-" "curl/8.5.0"' \
    > "$BATS_TEST_TMPDIR/extra.log"
  run "$LS" "$SAMPLE" "$BATS_TEST_TMPDIR/extra.log"
  [ "$status" -eq 0 ]
  [[ $output == *"Requests: 11   Unique IPs: 5   Data sent: 14.6 KB"* ]]
  [[ $output == *"  5xx         2   18.2%"* ]]
}

@test "a 304 with size - is a request of 0 bytes" {
  run "$LS" -s 304 "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"Requests: 1   Unique IPs: 1   Data sent: 0.0 KB"* ]]
  [[ $output == *"  3xx         1  100.0%"* ]]
}

@test "a file of only malformed lines exits 3 and reports the skipped count" {
  printf 'not a log line\nanother bad line\n' > "$BATS_TEST_TMPDIR/bad.log"
  run --separate-stderr "$LS" "$BATS_TEST_TMPDIR/bad.log"
  [ "$status" -eq 3 ]
  [ -z "$output" ]
  [[ $stderr == *"skipped 2 malformed line(s)"* ]]
  [[ $stderr == *"no matching requests found"* ]]
}

@test "-n larger than the number of values prints all of them" {
  run "$LS" -n 50 "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $output == *"Top 50 status codes"* ]]
  [ "$(entries)" -eq 15 ]  # 4 IPs + 6 paths + 5 status codes
}

@test "a huge -n prints the full report and exits 0" {
  run "$LS" -n 99999999999999999999 "$SAMPLE"
  [ "$status" -eq 0 ]
  [ "$(entries)" -eq 15 ]
}

@test "summary is the same under LC_ALL=C and C.UTF-8" {
  run --separate-stderr env LC_ALL=C "$LS" "$SAMPLE"
  [ "$status" -eq 0 ]
  local c_summary=${output%%Top*} c_full=$output
  run --separate-stderr env LC_ALL=C.UTF-8 "$LS" "$SAMPLE"
  [ "$status" -eq 0 ]
  [[ $c_summary == *"Requests: 10   Unique IPs: 4   Data sent: 13.6 KB"* ]]
  [ "${output%%Top*}" = "$c_summary" ]
  [ "$output" = "$c_full" ]
}

@test "a directory argument exits 2" {
  run "$LS" "$BATS_TEST_TMPDIR"
  [ "$status" -eq 2 ]
}

@test "a corrupt .gz file exits 2" {
  printf 'not gzip data\n' > "$BATS_TEST_TMPDIR/bad.log.gz"
  run "$LS" "$BATS_TEST_TMPDIR/bad.log.gz"
  [ "$status" -eq 2 ]
}

@test "100k lines with -n 3 print all three lists" {
  # guards against head ending a pipefail pipeline: sort gets SIGPIPE and the script exits 141
  "$BATS_TEST_DIRNAME/gen_log.sh" 100000 > "$BATS_TEST_TMPDIR/big.log"
  run "$LS" -n 3 "$BATS_TEST_TMPDIR/big.log"
  [ "$status" -eq 0 ]
  [[ $output == *"Top 3 client IPs"*"Top 3 paths"*"Top 3 status codes"* ]]
  [ "$(entries)" -eq 9 ]
}
