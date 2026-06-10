#!/usr/bin/env bash
# logging.sh — structured logging with GitHub workflow commands and color

log_debug() {
  if [[ "$_BASH_ACTION_DEBUG" == "true" ]]; then
    echo "::debug::$*"
    echo "${_COLOR_BLUE}[DEBUG]${_COLOR_RESET} $*" >&2
  fi
}

log_info() {
  echo "${_COLOR_BLUE}[INFO]${_COLOR_RESET} $*"
}

log_warn() {
  echo "::warning::$*"
  echo "${_COLOR_YELLOW}[WARN]${_COLOR_RESET} $*" >&2
}

log_error() {
  echo "::error::$*"
  echo "${_COLOR_RED}[ERROR]${_COLOR_RESET} $*" >&2
}

log_success() {
  echo "${_COLOR_GREEN}[OK]${_COLOR_RESET} $*"
}
