#!/usr/bin/env bash
# timeout.sh — cross-platform timeout with GNU timeout → gtimeout → pure-bash fallback

_run_with_timeout() {
  local seconds="$1"
  shift

  # Try GNU timeout (Linux)
  if command -v timeout &>/dev/null; then
    timeout "$seconds" "$@"
    return $?
  fi

  # Try gtimeout (macOS via coreutils)
  if command -v gtimeout &>/dev/null; then
    gtimeout "$seconds" "$@"
    return $?
  fi

  # Pure-bash fallback for macOS self-hosted runners and Windows/Git Bash
  # Disable errexit for background process management
  local rc=0

  "$@" &
  local cmd_pid=$!

  (
    sleep "$seconds"
    kill -TERM "$cmd_pid" 2>/dev/null || true
    sleep 2
    kill -KILL "$cmd_pid" 2>/dev/null || true
  ) &
  local watchdog_pid=$!

  wait "$cmd_pid" 2>/dev/null || rc=$?

  # Kill the watchdog if the command finished before the timeout
  kill "$watchdog_pid" 2>/dev/null || true
  wait "$watchdog_pid" 2>/dev/null || true

  # 128+15(SIGTERM)=143 means the timeout watchdog killed the process
  if (( rc == 143 || rc == 137 )); then
    log_error "Command timed out after ${seconds}s"
  fi

  return $rc
}
