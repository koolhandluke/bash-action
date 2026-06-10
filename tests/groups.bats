#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "group wraps command in workflow group commands" {
  run group "My Group" echo "inside group"
  [[ "$output" == *"::group::My Group"* ]]
  [[ "$output" == *"inside group"* ]]
  [[ "$output" == *"::endgroup::"* ]]
  [[ "$status" -eq 0 ]]
}

@test "group propagates command failure" {
  run group "Failing Group" false
  [[ "$status" -ne 0 ]]
}

@test "timed_group wraps command and reports elapsed time" {
  run timed_group "Timed Section" echo "timed work"
  [[ "$output" == *"::group::Timed Section"* ]]
  [[ "$output" == *"timed work"* ]]
  [[ "$output" == *"::endgroup::"* ]]
  [[ "$output" == *"completed in"* ]]
  [[ "$status" -eq 0 ]]
}

@test "timed_group propagates command failure" {
  run timed_group "Failing Timed" false
  [[ "$status" -ne 0 ]]
}
