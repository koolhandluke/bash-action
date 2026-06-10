#!/usr/bin/env bats

load test_helper/common

setup() {
  setup_github_env
  source_lib
}

teardown() {
  teardown_github_env
}

@test "add_summary appends markdown to GITHUB_STEP_SUMMARY" {
  add_summary "Hello **world**"
  run cat "$GITHUB_STEP_SUMMARY"
  [[ "$output" == *"Hello **world**"* ]]
}

@test "add_summary_heading creates h2 by default" {
  add_summary_heading "My Heading"
  run cat "$GITHUB_STEP_SUMMARY"
  [[ "$output" == *"## My Heading"* ]]
}

@test "add_summary_heading respects custom level" {
  add_summary_heading "Title" 1
  run cat "$GITHUB_STEP_SUMMARY"
  [[ "$output" == *"# Title"* ]]
}

@test "add_summary_table generates markdown table" {
  add_summary_table "Name|Status" "test1|pass" "test2|fail"
  local content
  content="$(cat "$GITHUB_STEP_SUMMARY")"
  [[ "$content" == *"| Name | Status |"* ]]
  [[ "$content" == *"| --- | --- |"* ]]
  [[ "$content" == *"| test1 | pass |"* ]]
  [[ "$content" == *"| test2 | fail |"* ]]
}

@test "add_summary is a no-op when GITHUB_STEP_SUMMARY is unset" {
  unset GITHUB_STEP_SUMMARY
  run add_summary "noop"
  [[ "$status" -eq 0 ]]
}
