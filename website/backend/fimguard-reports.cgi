#!/bin/bash

printf 'Content-Type: text/plain\r\n'
printf 'Cache-Control: no-store\r\n'
printf 'X-Content-Type-Options: nosniff\r\n\r\n'

REPORT_DIR="/var/lib/fimguard/reports"

if [[ "$REQUEST_METHOD" != "GET" ]]; then
    echo "ERROR: Invalid request method."
    exit 0
fi

if [[ ! -d "$REPORT_DIR" || ! -r "$REPORT_DIR" ]]; then
    echo "ERROR: Report directory unavailable."
    exit 0
fi

shopt -s nullglob

for file in "$REPORT_DIR"/report_*.txt "$REPORT_DIR"/report_*.csv; do
    [[ -f "$file" && ! -L "$file" ]] || continue

    name="${file##*/}"

    if [[ "$name" =~ ^report_[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}_[a-zA-Z0-9]{6}\.(txt|csv)$ ]]; then
        printf '%s\n' "$name"
    fi
done | sort -r
