#!/usr/bin/env bash
# groups.sh — collapsible log groups with optional timing

group() {
  local title="$1"
  shift
  echo "::group::${title}"
  "$@"
  local rc=$?
  echo "::endgroup::"
  return $rc
}

timed_group() {
  local title="$1"
  shift
  local start_time
  if [[ -n "${EPOCHSECONDS:-}" ]]; then
    start_time="$EPOCHSECONDS"
  else
    start_time="$(date +%s)"
  fi
  echo "::group::${title}"
  "$@"
  local rc=$?
  local end_time
  if [[ -n "${EPOCHSECONDS:-}" ]]; then
    end_time="$EPOCHSECONDS"
  else
    end_time="$(date +%s)"
  fi
  local elapsed=$(( end_time - start_time ))
  echo "::endgroup::"
  log_info "${title} completed in ${elapsed}s"
  return $rc
}
