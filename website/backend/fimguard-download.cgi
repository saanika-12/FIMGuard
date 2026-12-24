#!/bin/bash

REPORT_DIR="/var/lib/fimguard/reports"

send_error() {
    printf 'Status: %s\r\n' "$1"
    printf 'Content-Type: text/plain\r\n\r\n'
    printf '%s\n' "$2"
    exit 0
}

if [[ "$REQUEST_METHOD" != "GET" ]]; then
    send_error "405 Method Not Allowed" "Invalid request."
fi

filename="${QUERY_STRING#file=}"

if [[ ! "$filename" =~ ^report_[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}_[a-zA-Z0-9]{6}\.(txt|csv)$ ]]; then
    send_error "400 Bad Request" "Invalid report filename."
fi

file="$REPORT_DIR/$filename"

if [[ ! -f "$file" || -L "$file" || ! -r "$file" ]]; then
    send_error "404 Not Found" "Report not found."
fi

if [[ "$filename" == *.csv ]]; then
    printf 'Content-Type: text/csv\r\n'
else
    printf 'Content-Type: text/plain\r\n'
fi

printf 'Content-Disposition: attachment; filename="%s"\r\n' "$filename"
printf 'Cache-Control: no-store\r\n'
printf 'X-Content-Type-Options: nosniff\r\n\r\n'

cat -- "$file"
