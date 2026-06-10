#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "set_output writes name=value to GITHUB_OUTPUT" {
  set_output "my_key" "my_value"
  run cat "$GITHUB_OUTPUT"
  [[ "$output" == *"my_key=my_value"* ]]
}

@test "set_output_multiline writes delimited block to GITHUB_OUTPUT" {
  set_output_multiline "my_key" "line1
line2
line3"
  local content
  content="$(cat "$GITHUB_OUTPUT")"
  # Should contain the key and all lines
  [[ "$content" == *"my_key<<"* ]]
  [[ "$content" == *"line1"* ]]
  [[ "$content" == *"line2"* ]]
  [[ "$content" == *"line3"* ]]
}

@test "set_env writes to GITHUB_ENV and exports" {
  set_env "MY_TEST_ENV" "test_value"
  [[ "$MY_TEST_ENV" == "test_value" ]]
  run cat "$GITHUB_ENV"
  [[ "$output" == *"MY_TEST_ENV=test_value"* ]]
}

@test "mask_value emits add-mask command" {
  run mask_value "secret123"
  [[ "$output" == "::add-mask::secret123" ]]
}

@test "set_output is a no-op when GITHUB_OUTPUT is unset" {
  unset GITHUB_OUTPUT
  run set_output "key" "val"
  [[ "$status" -eq 0 ]]
}
