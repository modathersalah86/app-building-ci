#!/usr/bin/env bash
# Pure helpers from scripts/worker.sh, kept sourceable by the CI smoke test.
# No side effects on source: all functions only act when called.

jitter() { # jitter <seconds> → ±20% — desynchronizes parallel retry ladders.
  awk -v s="$1" -v seed="$((RANDOM * $$ % 100000))" \
    'BEGIN { srand(seed); printf "%d", s * (0.8 + rand() * 0.4) }'
}

is_permanent_failure() { # is_permanent_failure <logfile> — 0 = never retryable.
  local log="$1"
  tail -c 4000 "$log" 2>/dev/null | grep -qiE \
    "couldn.?t find remote ref|repository not found|authentication failed|bad credentials|terminal prompts disabled|refusing to allow .*token to create or update workflow|permission to .* denied|resource not accessible"
}

# --- OpenCode account pool helpers -------------------------------------------
# A drained balance is a property of the ACCOUNT, not the prompt. Detect it
# from the CLI log so the worker can quarantine that row and rotate.
is_opencode_balance_error() { # is_opencode_balance_error <logfile>
  grep -qiE \
    'balance is empty|billed from your balance|free usage limit reached|FreeUsageLimitError|insufficient (credits|balance)|payment required|status 402|HTTP 402' \
    "$1" 2>/dev/null
}

# The configured model can disappear from the free tier or be renamed. Treat
# that like a quota failure: retry once on the known-free model, then persist
# the switch so no manual edit is needed for every subsequent build.
is_opencode_model_error() { # is_opencode_model_error <logfile>
  grep -qiE \
    'model .*(not found|unavailable|unknown|does not exist|no longer)|unknown model|invalid model|not a valid model|status 404|HTTP 404' \
    "$1" 2>/dev/null
}

opencode_model_for() { # opencode_model_for <account-model> <fallback-model>
  local model="${1:-}"
  if [[ -z "$model" ]]; then
    printf '%s' "$2"
    return
  fi
  case "$model" in
    opencode/*) printf '%s' "$model" ;;
    *) printf 'opencode/%s' "$model" ;;
  esac
}

# --- B2 artifact upload ------------------------------------------------------
# Generated code is untrusted, so these credentials are only ever read by the
# worker process (worker.sh strips them from smoke-test environments).
# The existing GitHub secret stores the endpoint without a scheme; the S3 CLI
# requires one. Normalize at the point of use, never rewrite the secret.
b2_endpoint() {
  local endpoint="${B2_S3_ENDPOINT:-}"
  if [[ ! "$endpoint" =~ ^https?:// ]]; then
    endpoint="https://${endpoint}"
  fi
  printf '%s' "${endpoint%/}"
}

artifact_key_for() { # artifact_key_for <project_id> <run_tag> [filename]
  printf 'apps/%s/%s/%s' "$1" "$2" "${3:-app-release.apk}"
}

upload_b2_artifact() { # upload_b2_artifact <local-file> <object-key>
  local file="$1" key="$2"
  command -v aws >/dev/null 2>&1 || return 1
  [[ -n "${B2_ARTIFACT_KEY_ID:-}" && -n "${B2_ARTIFACT_APP_KEY:-}" && \
     -n "${B2_BUCKET:-}" && -n "${B2_S3_ENDPOINT:-}" ]] || return 1
  AWS_ACCESS_KEY_ID="$B2_ARTIFACT_KEY_ID" \
    AWS_SECRET_ACCESS_KEY="$B2_ARTIFACT_APP_KEY" \
    aws s3 cp "$file" "s3://${B2_BUCKET}/${key}" \
      --endpoint-url "$(b2_endpoint)" \
      --content-type 'application/vnd.android.package-archive' \
      --content-disposition "attachment; filename=\"$(basename "$file")\"" \
      --only-show-errors
}

head_b2_artifact() { # head_b2_artifact <object-key>
  local key="$1"
  AWS_ACCESS_KEY_ID="$B2_ARTIFACT_KEY_ID" \
    AWS_SECRET_ACCESS_KEY="$B2_ARTIFACT_APP_KEY" \
    aws s3api head-object --bucket "$B2_BUCKET" --key "$key" \
      --endpoint-url "$(b2_endpoint)" >/dev/null 2>&1
}

prune_old_apps() { # prune_old_apps <monorepo-dir> <days>
  # Age is git's: the last commit touching apps/<id> is its last build.
  # Orphan-proof (dirs whose DB rows were cleaned still age out) and retry-
  # aware (a retry push refreshes the path date). Deletions ride the
  # worker's own commit, so no extra push/race.
  local mono="$1" days="$2" app_dir app_rel last_ts epoch
  [[ "$days" =~ ^[0-9]+$ ]] || return 0
  epoch=$(( $(date -u +%s) - days * 86400 ))
  for app_dir in "${mono}"/apps/*; do
    [[ -d "$app_dir" ]] || continue
    app_rel="${app_dir#"${mono}/"}"
    last_ts=$(git -C "$mono" log -1 --format=%ct -- "$app_rel" 2>/dev/null || echo "")
    if [[ "$last_ts" =~ ^[0-9]+$ && "$last_ts" -lt "$epoch" ]]; then
      rm -rf "$app_dir"
      echo "pruned shipped app sources: ${app_rel} (untouched for ${days}d)"
    fi
  done
}
