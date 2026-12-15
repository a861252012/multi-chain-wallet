#!/usr/bin/env bash
# Run the wallet's core recovery scenarios against local mock RPCs.
set -euo pipefail
cd "$(dirname "$0")/.."

# Select the repository's version even if a newer Go is installed.
version=$(awk '$1 == "go" { print $2; exit }' go.mod)
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Expected a Go patch version in go.mod" >&2
  exit 1
fi
export GOTOOLCHAIN="go$version"
tests=(
  TestConcurrentSendSignsExactQuoteOnce
  TestSendPersistsSignedTransactionBeforeBroadcast
  TestUnknownBroadcastRestartReusesRaw
)
pattern=$(IFS='|'; echo "${tests[*]}")
log=$(mktemp)
trap 'rm -f "$log"' EXIT

go test -race -count=1 -v -run "^($pattern)$" ./internal/wallet | tee "$log"

# go test can exit successfully when a test is renamed or skipped.
for name in "${tests[@]}"; do
  if ! grep -q "^--- PASS: $name " "$log"; then
    echo "Missing passing recovery check: $name" >&2
    exit 1
  fi
done
