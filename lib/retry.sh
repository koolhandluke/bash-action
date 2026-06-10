#!/usr/bin/env bash
# retry.sh — retry with exponential backoff and jitter

retry() {
  local max_attempts="$1"
  local delay="$2"
  shift 2

  local attempt=1
  local current_delay="$delay"

  while true; do
    if "$@"; then
      return 0
    fi

    if (( attempt >= max_attempts )); then
      log_error "Command failed after ${max_attempts} attempts: $*"
      return 1
    fi

    # Jitter: add 0-30% random delay
    local jitter=$(( (RANDOM % 30) * current_delay / 100 ))
    local sleep_time=$(( current_delay + jitter ))

    log_warn "Attempt ${attempt}/${max_attempts} failed. Retrying in ${sleep_time}s..."
    sleep "$sleep_time"

    # Exponential backoff
    current_delay=$(( current_delay * 2 ))
    attempt=$(( attempt + 1 ))
  done
}
