#!/bin/bash

printf 'Content-Type: text/plain\r\n'
printf 'Cache-Control: no-store\r\n\r\n'

PROJECT="/var/lib/fimguard"
MONITOR_DIR="$PROJECT/demo_files"
MANIFEST="$PROJECT/manifests/web_baseline.sha256"

if [[ "$REQUEST_METHOD" != "POST" ]]; then
    echo "Baseline creation requires a POST request."
    exit 0
fi

source "$PROJECT/scripts/baseline.sh" || exit 1

echo "FIMGuard - Baseline Creation"
echo "================================"

if [[ -e "$MANIFEST" ]]; then
    echo "A baseline already exists."
    echo "Existing baseline preserved."
    exit 0
fi

if create_baseline "$MONITOR_DIR" "$MANIFEST" 2>&1; then
    echo "================================"
    echo "Backend Status: SUCCESS"
else
    echo "Backend Status: FAILED"
fi
