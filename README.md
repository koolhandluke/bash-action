# bash-action

A composite GitHub Action that wraps user-supplied bash scripts with a full-featured execution framework. Pass a script as input; the action provides logging, retry, assertions, timeouts, and more — all available as functions in your script.

## Quick Start

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      assert_var "GITHUB_TOKEN"
      timed_group "Building" make build
      retry 3 5 docker push myimage:latest
      log_success "Done"
```

## Inputs

| Input | Required | Default | Description |
|-------|----------|---------|-------------|
| `script` | yes | — | Bash script to execute |
| `timeout` | no | `0` | Timeout in seconds (0 = no timeout) |
| `debug` | no | `false` | Enable debug logging (also via `ACTIONS_STEP_DEBUG`) |
| `working-directory` | no | `.` | Working directory for execution |

## Outputs

| Output | Description |
|--------|-------------|
| `duration` | Total execution time in seconds |
| `exit-code` | Script exit code |

## Available Functions

### Logging

```bash
log_debug "only shown in debug mode"   # ::debug:: workflow command
log_info "informational message"        # blue [INFO]
log_warn "warning message"              # ::warning:: workflow command
log_error "error message"               # ::error:: workflow command
log_success "success message"           # green [OK]
```

### Groups

```bash
group "Section Title" command args...        # collapsible log group
timed_group "Build" make build               # group + elapsed time
```

### Retry

```bash
retry <max_attempts> <delay_seconds> command args...
```

Exponential backoff with jitter (0-30% random addition to delay). Delay doubles after each failed attempt.

```bash
retry 5 2 curl -f https://api.example.com/health
```

### Assertions

```bash
assert_var "DEPLOY_KEY"                          # fail if unset/empty
assert_var "TOKEN" "Auth token is required"      # custom message
assert_command "docker"                          # fail if not in PATH
assert_file_exists "config.yml"                  # fail if file missing
```

### Outputs and Environment

```bash
set_output "name" "value"                   # single-line GITHUB_OUTPUT
set_output_multiline "name" "$multi"        # multiline GITHUB_OUTPUT
set_env "MY_VAR" "value"                    # GITHUB_ENV + export
mask_value "secret123"                      # ::add-mask::
```

### Job Summary

```bash
add_summary "**Build passed** on \`main\`"
add_summary_heading "Results" 2
add_summary_table "Test|Status|Duration" "unit|pass|12s" "e2e|fail|45s"
```

### Cleanup

```bash
register_cleanup "docker rm -f mycontainer"
register_cleanup "rm -rf /tmp/build"
```

Cleanup commands run in LIFO order on exit, regardless of success or failure.

## Error Handling

The action runs with `set -euo pipefail`. On error:

- The ERR trap logs the failing command, line number, and exit code
- In debug mode, a full stack trace is printed
- The EXIT trap runs all registered cleanup commands
- `duration` and `exit-code` outputs are always set

## Timeout

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      long_running_build
    timeout: '300'  # 5 minutes
```

Uses GNU `timeout` on Linux, `gtimeout` on macOS (via coreutils), and a pure-bash fallback for environments where neither is available.

## Security

All inputs are passed via environment variables — never interpolated into `run:` blocks — preventing script injection.

## Local Development

```bash
# Lint
shellcheck lib/*.sh entrypoint.sh

# Test (requires bats-core)
bats tests/*.bats

# Run a script manually
INPUT_SCRIPT='log_info "hello"' bash entrypoint.sh
```
