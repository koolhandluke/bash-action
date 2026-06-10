#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "register_cleanup adds to registry" {
  register_cleanup "echo cleanup1"
  register_cleanup "echo cleanup2"
  [[ "${#_BASH_ACTION_CLEANUP_REGISTRY[@]}" -eq 2 ]]
  [[ "${_BASH_ACTION_CLEANUP_REGISTRY[0]}" == "echo cleanup1" ]]
  [[ "${_BASH_ACTION_CLEANUP_REGISTRY[1]}" == "echo cleanup2" ]]
}

@test "EXIT trap runs cleanup and sets outputs" {
  # Run in a subshell so trap fires on subshell exit, not test exit
  run bash -c "
    source '$LIB_DIR/init.sh'
    source '$LIB_DIR/logging.sh'
    source '$LIB_DIR/outputs.sh'
    source '$LIB_DIR/traps.sh'
    export GITHUB_OUTPUT='$GITHUB_OUTPUT'
    register_cleanup 'echo CLEANED_UP'
  "
  [[ "$output" == *"CLEANED_UP"* ]]
  local gh_output
  gh_output="$(cat "$GITHUB_OUTPUT")"
  [[ "$gh_output" == *"duration="* ]]
  [[ "$gh_output" == *"exit-code=0"* ]]
}

@test "ERR trap reports failing command" {
  run bash -c "
    source '$LIB_DIR/init.sh'
    source '$LIB_DIR/logging.sh'
    source '$LIB_DIR/outputs.sh'
    source '$LIB_DIR/traps.sh'
    export GITHUB_OUTPUT='$GITHUB_OUTPUT'
    false
  "
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Command failed"* ]]
}
