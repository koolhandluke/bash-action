#!/usr/bin/env bash
# summary.sh — GitHub Actions job summary helpers

add_summary() {
  local markdown="$1"

  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    echo "$markdown" >> "$GITHUB_STEP_SUMMARY"
  fi
}

add_summary_heading() {
  local text="$1"
  local level="${2:-2}"

  local prefix=""
  local i
  for (( i = 0; i < level; i++ )); do
    prefix="${prefix}#"
  done

  add_summary "${prefix} ${text}"
}

add_summary_table() {
  # Each argument is a pipe-delimited row; first arg is the header row
  if [[ $# -lt 1 ]]; then
    log_error "add_summary_table requires at least a header row"
    return 1
  fi

  local header="$1"
  shift

  # Build header row
  local md_line="| ${header//|/ | } |"
  add_summary "$md_line"

  # Build separator row
  local separator="|"
  IFS='|' read -ra cols <<< "$header"
  local col
  for col in "${cols[@]}"; do
    separator="${separator} --- |"
  done
  add_summary "$separator"

  # Build data rows
  local row
  for row in "$@"; do
    add_summary "| ${row//|/ | } |"
  done
}
