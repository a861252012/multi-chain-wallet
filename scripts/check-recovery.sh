#!/usr/bin/env bash
# Run the wallet's core recovery scenarios against local mock RPCs.
set -euo pipefail
cd "$(dirname "$0")/.."

export GOTOOLCHAIN=go1.26.10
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
