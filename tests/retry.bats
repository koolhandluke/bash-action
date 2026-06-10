#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "retry succeeds on first attempt" {
  run retry 3 1 true
  [[ "$status" -eq 0 ]]
}

@test "retry fails after max attempts" {
  run retry 2 0 false
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"failed after 2 attempts"* ]]
}

@test "retry succeeds after initial failures" {
  # Create a counter file that tracks attempts
  local counter_file
  counter_file="$(mktemp)"
  echo "0" > "$counter_file"

  succeed_on_third() {
    local count
    count=$(cat "$counter_file")
    count=$((count + 1))
    echo "$count" > "$counter_file"
    [[ "$count" -ge 3 ]]
  }

  run retry 5 0 succeed_on_third
  [[ "$status" -eq 0 ]]
  rm -f "$counter_file"
}
