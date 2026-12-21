#!/usr/bin/env bash
# Fast, offline gates for the factory worker's pure helpers. Runs in CI on
# every scripts/ change and locally before shipping worker edits.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/scripts/worker.sh"
bash -n "$ROOT/scripts/worker_lib.sh"
# shellcheck source=scripts/worker_lib.sh
source "$ROOT/scripts/worker_lib.sh"

# Retry jitter stays inside ±20% of the requested backoff.
for seconds in 15 30 120; do
  for _ in 1 2 3; do
    got="$(jitter "$seconds")"
    low=$((seconds * 8 / 10))
    high=$((seconds * 12 / 10))
    if (( got < low || got > high )); then
      echo "FAIL: jitter($seconds) = $got outside [$low,$high]"
      exit 1
    fi
  done
done

# Only structural failures stop the retry ladder immediately.
log="$(mktemp)"
echo "fatal: couldn't find remote ref main" > "$log"
is_permanent_failure "$log" || { echo "FAIL: dead ref must be permanent"; exit 1; }
echo "secondary rate limit exceeded, retry later" > "$log"
if is_permanent_failure "$log"; then
  echo "FAIL: rate limit must remain retryable"
  exit 1
fi
rm -f "$log"

# Git-age prune: old app dir leaves the tree, freshly touched one survives.
repo="$(mktemp -d)"
(
  cd "$repo"
  git init -q .
  git config user.email smoke@local
  git config user.name smoke
  mkdir -p apps/old apps/fresh
  echo x > apps/old/pubspec.yaml
  echo x > apps/fresh/pubspec.yaml
  git add -A
  GIT_AUTHOR_DATE='2020-01-01T00:00:00Z' GIT_COMMITTER_DATE='2020-01-01T00:00:00Z' \
    git commit -qm seeded
  echo y > apps/fresh/main.dart
  git add -A
  git commit -qm fresh
)
prune_old_apps "$repo" 2
if [[ -d "$repo/apps/old" || ! -d "$repo/apps/fresh" ]]; then
  echo "FAIL: prune kept an old dir or removed a fresh one"
  exit 1
fi
rm -rf "$repo"

# OpenCode pool helpers: balance detection and per-account model normalization.
log="$(mktemp)"
echo "Error: This model is from OpenCode API, which is billed from your balance. Your balance is empty." > "$log"
is_opencode_balance_error "$log" || { echo "FAIL: balance error not detected"; exit 1; }
echo "compilation error: expected ';'" > "$log"
if is_opencode_balance_error "$log"; then
  echo "FAIL: ordinary code error must not trigger account rotation"; exit 1;
fi
echo "Unknown model: glm-5.3-flash is no longer available" > "$log"
is_opencode_model_error "$log" || { echo "FAIL: model-outage not detected"; exit 1; }
echo "compilation error: expected ';'" > "$log"
if is_opencode_model_error "$log"; then
  echo "FAIL: ordinary code error must not trigger model fallback"; exit 1;
fi
rm -f "$log"
[[ "$(opencode_model_for '' opencode/deepseek-v4.1-flash-free)" == "opencode/deepseek-v4.1-flash-free" ]] || {
  echo "FAIL: model fallback"; exit 1;
}
[[ "$(opencode_model_for 'deepseek-v4.1-flash-free' opencode/glm-5.3-flash)" == "opencode/deepseek-v4.1-flash-free" ]] || {
  echo "FAIL: account model override"; exit 1;
}

# Launcher-icon config: generated apps are Android-only. Requesting iOS icons
# makes flutter_launcher_icons crash on a missing ios/ scaffold and fail the
# build after Android icons were already written (live bug, 2026-12-15).
grep -A10 '^cat > flutter_launcher_icons.yaml' "$ROOT/scripts/worker.sh" \
  | grep -q 'ios: false' || {
    echo "FAIL: launcher-icons config must disable ios for Android-only apps"
    exit 1
  }
# The staging whitelist must keep the factory's icon files, not prune them.
grep -q "! -name 'tool'" "$ROOT/scripts/worker.sh" || {
  echo "FAIL: staging whitelist drops factory tool/"; exit 1;
}
grep -q "! -name 'assets'" "$ROOT/scripts/worker.sh" || {
  echo "FAIL: staging whitelist drops factory assets/"; exit 1;
}
# ASSET_OK must be initialized before the release-asset probe (set -u safety).
grep -q '^ASSET_OK=0$' "$ROOT/scripts/worker.sh" || {
  echo "FAIL: ASSET_OK is not initialized"; exit 1;
}
# Automatic free-model fallback must stay wired.
grep -q '^FREE_MODEL="opencode/deepseek-v4.1-flash-free"$' "$ROOT/scripts/worker.sh" || {
  echo "FAIL: free-model fallback constant missing"; exit 1;
}
grep -q 'persist_free_model_switch' "$ROOT/scripts/worker.sh" || {
  echo "FAIL: model switch is not persisted"; exit 1;
}

echo "worker smoke OK"
