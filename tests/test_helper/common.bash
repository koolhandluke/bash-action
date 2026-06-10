#!/usr/bin/env bash
# common.bash — shared test setup for BATS tests

# Resolve the lib directory relative to this helper
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIB_DIR="$(cd "$TEST_DIR/../lib" && pwd)"

# Stub GitHub Actions environment files to temp files
setup_github_env() {
  export GITHUB_OUTPUT="$(mktemp)"
  export GITHUB_ENV="$(mktemp)"
  export GITHUB_STEP_SUMMARY="$(mktemp)"
  # Suppress color output in tests
  export CI=""
}

teardown_github_env() {
  rm -f "$GITHUB_OUTPUT" "$GITHUB_ENV" "$GITHUB_STEP_SUMMARY"
}

# Source all library modules in correct order
source_lib() {
  # Reset state for each test
  export INPUT_DEBUG="${INPUT_DEBUG:-false}"
  export ACTIONS_STEP_DEBUG="${ACTIONS_STEP_DEBUG:-false}"

  source "$LIB_DIR/init.sh"
  source "$LIB_DIR/logging.sh"
  source "$LIB_DIR/groups.sh"
  source "$LIB_DIR/retry.sh"
  source "$LIB_DIR/assertions.sh"
  source "$LIB_DIR/outputs.sh"
  source "$LIB_DIR/summary.sh"
  source "$LIB_DIR/timeout.sh"
  # traps.sh intentionally omitted — sourced explicitly when needed
}
