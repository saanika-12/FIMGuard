#!/bin/bash

# Project: FIMGuard
# Module: Report Generation
# Purpose: Generate timestamped TXT and CSV reports

generate_report() (

    local added="$1"
    local modified="$2"
    local missing="$3"
    local unchanged="$4"
    local errors="$5"

    local project_dir
    local report_dir
    local timestamp
    local report_file
    local csv_file

    project_dir=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || return 1

    report_dir="$project_dir/reports"

    umask 077

    if ! mkdir -p -- "$report_dir"; then
        echo "Error: Cannot create reports directory." >&2
        return 1
    fi

    timestamp=$(date +"%Y-%m-%d_%H-%M-%S") || return 1

    report_file=$(mktemp -- "$report_dir/report_${timestamp}_XXXXXX.txt") || {
        echo "Error: Cannot create TXT report." >&2
        return 1
    }

    csv_file="${report_file%.txt}.csv"

    if ! (set -o noclobber; : > "$csv_file"); then
        rm -f -- "$report_file"
        echo "Error: Cannot create CSV report." >&2
        return 1
    fi

    if ! printf '%s\n' \
        "==========================================" \
        "             FIMGuard Report" \
        "==========================================" \
        "Scan Date: $(date)" \
        "Algorithm: SHA-256" \
        "" \
        "------------- SCAN SUMMARY ---------------" \
        "ADDED FILES:     $added" \
        "MODIFIED FILES:  $modified" \
        "MISSING FILES:   $missing" \
        "UNCHANGED FILES: $unchanged" \
        "ERRORS:          $errors" \
        "" \
        "--------- SECURITY RECOMMENDATIONS -------" \
        "1. Investigate all modified files." \
        "2. Verify newly added files." \
        "3. Investigate missing files." \
        "4. Resolve all scanning errors." \
        "5. Protect the baseline manifest." \
        "==========================================" \
        > "$report_file"; then

        rm -f -- "$report_file" "$csv_file"
        echo "Error: Failed to write TXT report." >&2
        return 1

    fi

    if ! printf 'Category,Count\nAdded,%s\nModified,%s\nMissing,%s\nUnchanged,%s\nErrors,%s\n' \
        "$added" "$modified" "$missing" "$unchanged" "$errors" \
        > "$csv_file"; then

        rm -f -- "$report_file" "$csv_file"
        echo "Error: Failed to write CSV report." >&2
        return 1

    fi

    printf '%s\n' "${GREEN}[ SUCCESS ] Reports generated successfully.${RESET}"

    echo "TXT Report: $report_file"
    echo "CSV Report: $csv_file"

    return 0
)
