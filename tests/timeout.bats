#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "timeout runs command that finishes in time" {
  run _run_with_timeout 10 echo "fast command"
  [[ "$status" -eq 0 ]]
  [[ "$output" == *"fast command"* ]]
}

@test "timeout kills command that exceeds limit" {
  run _run_with_timeout 1 sleep 30
  [[ "$status" -ne 0 ]]
}

@test "timeout preserves exit code of successful command" {
  run _run_with_timeout 10 true
  [[ "$status" -eq 0 ]]
}

@test "timeout preserves exit code of failing command" {
  run _run_with_timeout 10 false
  [[ "$status" -ne 0 ]]
}
