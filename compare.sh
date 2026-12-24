#!/bin/bash

# FIMGuard - File Integrity Monitoring and Tamper Detection
# Module: File Comparison and Change Detection
# Integrated baseline and comparison modules

compare_baseline() (

    local monitor_dir="$1"
    local manifest_file="$2"

    local current_manifest
    local path

    local added=0
    local modified=0
    local missing=0
    local unchanged=0
    local errors=0

    local -A baseline_hashes=()
    local -A current_hashes=()

    # Validate monitoring directory

    validate_directory "$monitor_dir" || return 1

    # Load and validate baseline manifest

    echo "Loading baseline manifest..."

    if ! load_manifest "$manifest_file" baseline_hashes; then
        echo "Error: Baseline validation failed." >&2
        return 1
    fi

    # Create temporary manifest

    current_manifest=$(mktemp) || {
        echo "Error: Cannot create temporary manifest." >&2
        return 1
    }

    trap 'rm -f -- "$current_manifest"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    # Generate current file hashes

    echo "Scanning monitored directory..."

    if ! generate_hashes "$monitor_dir" > "$current_manifest"; then
        echo "Error: Scan incomplete due to hashing or access errors." >&2
        echo "No integrity conclusion has been generated." >&2
        return 1
    fi

    # Load current manifest

    if ! load_manifest "$current_manifest" current_hashes; then
        echo "Error: Current manifest validation failed." >&2
        return 1
    fi

    echo
    echo "========== FIMGuard Scan Results =========="
    echo

    # Detect missing, modified and unchanged files

    for path in "${!baseline_hashes[@]}"; do

        if [[ -z "${current_hashes[$path]+exists}" ]]; then

            printf '%s\n' "${RED}MISSING:${RESET} $path"
            ((missing+=1))

        elif [[ "${baseline_hashes[$path]}" != "${current_hashes[$path]}" ]]; then

            printf '%s\n' "${YELLOW}MODIFIED:${RESET} $path"
            ((modified+=1))

        else

            printf '%s\n' "${GREEN}UNCHANGED:${RESET} $path"
            ((unchanged+=1))

        fi

    done

    # Detect newly added files

    for path in "${!current_hashes[@]}"; do

        if [[ -z "${baseline_hashes[$path]+exists}" ]]; then

            printf '%s\n' "${ICE_CYAN}ADDED:${RESET} $path"
            ((added+=1))

        fi

    done

    # Display scan summary

    echo
    echo "========== FIMGuard Scan Summary =========="
    echo "Baseline files:  ${#baseline_hashes[@]}"
    echo "Current files:   ${#current_hashes[@]}"
    echo "Added files:     $added"
    echo "Modified files:  $modified"
    echo "Missing files:   $missing"
    echo "Unchanged files: $unchanged"
    echo "Errors:          $errors"
    echo "==========================================="
    echo

    # Generate TXT and CSV reports

    generate_report "$added" "$modified" "$missing" "$unchanged" "$errors"
)
