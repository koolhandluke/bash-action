#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "log_info outputs blue INFO tag" {
  run log_info "hello world"
  [[ "$output" == *"[INFO]"* ]]
  [[ "$output" == *"hello world"* ]]
  [[ "$status" -eq 0 ]]
}

@test "log_success outputs green OK tag" {
  run log_success "all good"
  [[ "$output" == *"[OK]"* ]]
  [[ "$output" == *"all good"* ]]
  [[ "$status" -eq 0 ]]
}

@test "log_warn outputs warning workflow command" {
  run log_warn "be careful"
  [[ "$output" == *"::warning::be careful"* ]]
  [[ "$status" -eq 0 ]]
}

@test "log_error outputs error workflow command" {
  run log_error "something broke"
  [[ "$output" == *"::error::something broke"* ]]
  [[ "$status" -eq 0 ]]
}

@test "log_debug is silent when debug is false" {
  _BASH_ACTION_DEBUG="false"
  run log_debug "secret debug info"
  [[ "$output" == "" ]]
  [[ "$status" -eq 0 ]]
}

@test "log_debug outputs when debug is true" {
  _BASH_ACTION_DEBUG="true"
  run log_debug "debug info"
  [[ "$output" == *"::debug::debug info"* ]]
  [[ "$status" -eq 0 ]]
}
