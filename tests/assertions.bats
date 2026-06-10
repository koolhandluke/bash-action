#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "assert_var passes for set variable" {
  export MY_VAR="hello"
  run assert_var "MY_VAR"
  [[ "$status" -eq 0 ]]
}

@test "assert_var fails for unset variable" {
  unset MY_VAR 2>/dev/null || true
  run assert_var "MY_VAR"
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Assertion failed"* ]]
}

@test "assert_var fails for empty variable" {
  export MY_VAR=""
  run assert_var "MY_VAR"
  [[ "$status" -ne 0 ]]
}

@test "assert_var uses custom description" {
  unset MY_VAR 2>/dev/null || true
  run assert_var "MY_VAR" "Need MY_VAR to proceed"
  [[ "$output" == *"Need MY_VAR to proceed"* ]]
}

@test "assert_command passes for existing command" {
  run assert_command "bash"
  [[ "$status" -eq 0 ]]
}

@test "assert_command fails for missing command" {
  run assert_command "this_command_does_not_exist_xyz"
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Assertion failed"* ]]
}

@test "assert_file_exists passes for existing file" {
  local tmpfile
  tmpfile="$(mktemp)"
  run assert_file_exists "$tmpfile"
  [[ "$status" -eq 0 ]]
  rm -f "$tmpfile"
}

@test "assert_file_exists fails for missing file" {
  run assert_file_exists "/nonexistent/file/path"
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Assertion failed"* ]]
}
