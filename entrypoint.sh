#!/usr/bin/env bash
# entrypoint.sh — sources library modules and executes the user script

# Resolve the action directory (set by action.yml, or derive from this script's location)
_ACTION_DIR="${BASH_ACTION_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

# Source library modules in dependency order (init first, traps last)
source "$_ACTION_DIR/lib/init.sh"
source "$_ACTION_DIR/lib/logging.sh"
source "$_ACTION_DIR/lib/groups.sh"
source "$_ACTION_DIR/lib/retry.sh"
source "$_ACTION_DIR/lib/assertions.sh"
source "$_ACTION_DIR/lib/outputs.sh"
source "$_ACTION_DIR/lib/summary.sh"
source "$_ACTION_DIR/lib/timeout.sh"
source "$_ACTION_DIR/lib/traps.sh"

# Validate required input
if [[ -z "${INPUT_SCRIPT:-}" ]]; then
  log_error "No script provided. Set the 'script' input."
  exit 1
fi

# Write user script to a temp file for meaningful line numbers in errors
_script_file="$(mktemp "${TMPDIR:-/tmp}/bash-action-XXXXXX")"
register_cleanup "rm -f '$_script_file'"
echo "$INPUT_SCRIPT" > "$_script_file"
chmod +x "$_script_file"

log_debug "Script written to: $_script_file"

# Execute
_timeout="${INPUT_TIMEOUT:-0}"

if (( _timeout > 0 )); then
  # For timeout mode, build a self-contained script that sources the library
  # and runs the user code in a subprocess
  _wrapped_file="$(mktemp "${TMPDIR:-/tmp}/bash-action-wrapped-XXXXXX")"
  register_cleanup "rm -f '$_wrapped_file'"

  {
    echo '#!/usr/bin/env bash'
    echo "source '$_ACTION_DIR/lib/init.sh'"
    echo "source '$_ACTION_DIR/lib/logging.sh'"
    echo "source '$_ACTION_DIR/lib/groups.sh'"
    echo "source '$_ACTION_DIR/lib/retry.sh'"
    echo "source '$_ACTION_DIR/lib/assertions.sh'"
    echo "source '$_ACTION_DIR/lib/outputs.sh'"
    echo "source '$_ACTION_DIR/lib/summary.sh'"
    echo "source '$_ACTION_DIR/lib/timeout.sh'"
    echo "# User script follows:"
    cat "$_script_file"
  } > "$_wrapped_file"
  chmod +x "$_wrapped_file"

  log_info "Running with ${_timeout}s timeout"
  _run_with_timeout "$_timeout" bash "$_wrapped_file"
else
  # Source directly — same process, full access to everything
  source "$_script_file"
fi
