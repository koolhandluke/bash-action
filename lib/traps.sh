#!/usr/bin/env bash
# traps.sh — ERR and EXIT traps for error reporting and cleanup

_bash_action_err_trap() {
  local rc=$?
  local cmd="${BASH_COMMAND:-unknown}"
  local line="${BASH_LINENO[0]:-unknown}"

  log_error "Command failed (exit code ${rc}): ${cmd}"
  log_error "  at line ${line}"

  # Stack trace in debug mode
  if [[ "$_BASH_ACTION_DEBUG" == "true" ]]; then
    local i=0
    log_debug "Stack trace:"
    while caller $i 2>/dev/null; do
      i=$(( i + 1 ))
    done | while read -r trace_line trace_func trace_file; do
      log_debug "  ${trace_file}:${trace_line} in ${trace_func}()"
    done
  fi
}

_bash_action_exit_trap() {
  local rc=$?

  # Run cleanup registry in LIFO order
  local i
  for (( i = ${#_BASH_ACTION_CLEANUP_REGISTRY[@]} - 1; i >= 0; i-- )); do
    log_debug "Cleanup: ${_BASH_ACTION_CLEANUP_REGISTRY[$i]}"
    eval "${_BASH_ACTION_CLEANUP_REGISTRY[$i]}" || true
  done

  # Calculate duration
  local end_time
  if [[ -n "${EPOCHSECONDS:-}" ]]; then
    end_time="$EPOCHSECONDS"
  else
    end_time="$(date +%s)"
  fi
  local duration=$(( end_time - _BASH_ACTION_START_TIME ))

  log_info "Total duration: ${duration}s"

  # Set outputs
  set_output "duration" "$duration"
  set_output "exit-code" "$rc"

  return $rc
}

trap '_bash_action_err_trap' ERR
trap '_bash_action_exit_trap' EXIT
