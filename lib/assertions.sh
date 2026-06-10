#!/usr/bin/env bash
# assertions.sh — precondition checks that fail fast

assert_var() {
  local var_name="$1"
  local description="${2:-Variable '$var_name' is required but not set or empty}"

  if [[ -z "${!var_name:-}" ]]; then
    log_error "Assertion failed: ${description}"
    return 1
  fi
}

assert_command() {
  local cmd="$1"
  local description="${2:-Command '$cmd' is required but not found in PATH}"

  if ! command -v "$cmd" &>/dev/null; then
    log_error "Assertion failed: ${description}"
    return 1
  fi
}

assert_file_exists() {
  local path="$1"
  local description="${2:-File '$path' is required but does not exist}"

  if [[ ! -f "$path" ]]; then
    log_error "Assertion failed: ${description}"
    return 1
  fi
}
