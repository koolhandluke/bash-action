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

## Examples

### Docker Build & Push

Validates prerequisites, builds and pushes an image with retry logic, and posts a summary on completion.

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      assert_var "REGISTRY"
      assert_var "IMAGE_TAG"
      assert_command "docker"

      register_cleanup "docker logout $REGISTRY"
      mask_value "$DOCKER_PASSWORD"
      echo "$DOCKER_PASSWORD" | docker login "$REGISTRY" -u "$DOCKER_USER" --password-stdin

      timed_group "Build image" docker build -t "$REGISTRY/myapp:$IMAGE_TAG" .
      retry 3 5 docker push "$REGISTRY/myapp:$IMAGE_TAG"

      add_summary "**Image pushed:** \`$REGISTRY/myapp:$IMAGE_TAG\`"
  env:
    REGISTRY: ghcr.io/myorg
    IMAGE_TAG: ${{ github.sha }}
    DOCKER_USER: ${{ secrets.DOCKER_USER }}
    DOCKER_PASSWORD: ${{ secrets.DOCKER_PASSWORD }}
```

### Test Suite with Coverage

Runs tests inside a group, exports the coverage percentage as a step output, and writes a summary table.

```yaml
- uses: owner/bash-action@v1
  id: tests
  with:
    script: |
      group "Run unit tests" go test -coverprofile=coverage.out ./...

      coverage=$(go tool cover -func=coverage.out | grep total | awk '{print $3}')
      set_output "coverage" "$coverage"
      set_env "COVERAGE" "$coverage"

      add_summary_heading "Test Results" 2
      add_summary_table "Metric|Value" "Coverage|$coverage" "Status|passed"
      log_success "Tests passed with $coverage coverage"
```

### Deploy with Rollback

Uses a timeout to cap deployment time, masks secrets, and registers a rollback cleanup in case any step fails.

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      assert_command "kubectl"
      assert_var "KUBE_TOKEN"
      mask_value "$KUBE_TOKEN"

      register_cleanup "kubectl rollout undo deployment/myapp -n production"

      timed_group "Deploy" kubectl set image deployment/myapp \
        myapp="myregistry/myapp:$TAG" -n production

      timed_group "Wait for rollout" kubectl rollout status \
        deployment/myapp -n production --timeout=120s

      log_success "Deployment complete"
      add_summary "**Deployed** \`$TAG\` to production"
    timeout: '300'
  env:
    TAG: ${{ github.sha }}
    KUBE_TOKEN: ${{ secrets.KUBE_TOKEN }}
```

### Health Check — Wait for Service

Polls a health endpoint with retry. Useful after a deployment or when starting a dependent service.

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      log_info "Waiting for service to become healthy..."
      retry 10 5 curl -sf https://myapp.example.com/healthz
      log_success "Service is healthy"
```

### Multi-step CI Pipeline

Combines assertions, groups, retry, outputs, and summary in a single workflow step.

```yaml
- uses: owner/bash-action@v1
  id: ci
  with:
    script: |
      assert_var "GITHUB_TOKEN"
      assert_command "node"

      timed_group "Install dependencies" npm ci
      timed_group "Lint" npm run lint
      timed_group "Unit tests" npm test

      timed_group "Build" npm run build
      set_output "build_sha" "$(sha256sum dist/bundle.js | cut -d' ' -f1)"

      retry 3 10 npm publish --provenance
      log_success "Package published"

      add_summary_heading "CI Summary" 2
      add_summary_table "Step|Result" "Lint|passed" "Tests|passed" "Publish|done"
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

### Conditional Debug Diagnostics

Uses the `debug` input and `working-directory` to run diagnostic commands only when debug mode is enabled.

```yaml
- uses: owner/bash-action@v1
  with:
    script: |
      log_debug "Node version: $(node --version)"
      log_debug "npm cache: $(npm config get cache)"
      log_debug "Disk usage: $(df -h .)"

      log_info "Running build..."
      npm run build
    debug: 'true'
    working-directory: ./frontend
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
