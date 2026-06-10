#!/usr/bin/env bash
# outputs.sh — GitHub Actions output, env, and masking helpers

set_output() {
  local name="$1"
  local value="$2"

  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    echo "${name}=${value}" >> "$GITHUB_OUTPUT"
  fi
  log_debug "Output set: ${name}=${value}"
}

set_output_multiline() {
  local name="$1"
  local value="$2"

  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    local delimiter
    # Try xxd first, fall back to od for generating a random delimiter
    if command -v xxd &>/dev/null; then
      delimiter="$(head -c 16 /dev/urandom | xxd -p)"
    else
      delimiter="$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')"
    fi
    {
      echo "${name}<<${delimiter}"
      echo "$value"
      echo "$delimiter"
    } >> "$GITHUB_OUTPUT"
  fi
  log_debug "Multiline output set: ${name}"
}

set_env() {
  local name="$1"
  local value="$2"

  # Export for the current script immediately
  export "$name"="$value"

  if [[ -n "${GITHUB_ENV:-}" ]]; then
    echo "${name}=${value}" >> "$GITHUB_ENV"
  fi
  log_debug "Env set: ${name}=${value}"
}

mask_value() {
  local value="$1"
  echo "::add-mask::${value}"
}
