#!/usr/bin/env bash
# init.sh — strict mode, color detection, debug flag, cleanup registry, start time

set -euo pipefail

# Capture start time (EPOCHSECONDS is bash 5+, fall back to date)
if [[ -n "${EPOCHSECONDS:-}" ]]; then
  _BASH_ACTION_START_TIME="$EPOCHSECONDS"
else
  _BASH_ACTION_START_TIME="$(date +%s)"
fi

# Debug mode: explicit input or GitHub's step debug
_BASH_ACTION_DEBUG="false"
if [[ "${INPUT_DEBUG:-false}" == "true" ]] || [[ "${ACTIONS_STEP_DEBUG:-false}" == "true" ]]; then
  _BASH_ACTION_DEBUG="true"
fi

# Color detection
_BASH_ACTION_COLOR="false"
if [[ "${CI:-}" == "true" ]] || [[ -t 1 ]]; then
  _BASH_ACTION_COLOR="true"
fi

if [[ "$_BASH_ACTION_COLOR" == "true" ]]; then
  _COLOR_RED=$'\033[0;31m'
  _COLOR_GREEN=$'\033[0;32m'
  _COLOR_YELLOW=$'\033[0;33m'
  _COLOR_BLUE=$'\033[0;34m'
  _COLOR_RESET=$'\033[0m'
else
  _COLOR_RED=""
  _COLOR_GREEN=""
  _COLOR_YELLOW=""
  _COLOR_BLUE=""
  _COLOR_RESET=""
fi

# Cleanup registry — commands run in LIFO order on EXIT
_BASH_ACTION_CLEANUP_REGISTRY=()

register_cleanup() {
  _BASH_ACTION_CLEANUP_REGISTRY+=("$1")
}
