#!/bin/bash

printf 'Content-Type: text/plain\r\n'
printf 'Cache-Control: no-store\r\n\r\n'

PROJECT="/var/lib/fimguard"
MONITOR_DIR="$PROJECT/demo_files"
MANIFEST="$PROJECT/manifests/web_baseline.sha256"

if [[ "$REQUEST_METHOD" != "POST" ]]; then
    echo "Integrity scanning requires a POST request."
    exit 0
fi

export NO_COLOR=1

source "$PROJECT/scripts/ui.sh" || exit 1
source "$PROJECT/scripts/baseline.sh" || exit 1
source "$PROJECT/scripts/manifest_reader.sh" || exit 1
source "$PROJECT/scripts/report.sh" || exit 1
source "$PROJECT/scripts/compare.sh" || exit 1

echo "FIMGuard - Integrity Scan"
echo "================================"

if [[ ! -f "$MANIFEST" ]]; then
    echo "ERROR: Create a baseline first."
    exit 0
fi

if compare_baseline "$MONITOR_DIR" "$MANIFEST" 2>&1; then
    echo "================================"
    echo "Backend Status: SUCCESS"
else
    echo "Backend Status: FAILED"
fi
