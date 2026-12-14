#!/usr/bin/env bats
# Tests for logscope.sh - run with: bats tests/

setup() {
  LS="$BATS_TEST_DIRNAME/../logscope.sh"
  SAMPLE="$BATS_TEST_DIRNAME/sample.log"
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
  run "$LS" -n 1 -s 401 "$SAMPLE"
  [[ $output == *"Top 1 client IPs"* ]]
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

@test "rejects a bad -n value with exit 1" {
  run "$LS" -n abc "$SAMPLE"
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
