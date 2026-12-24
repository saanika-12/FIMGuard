#!/bin/bash

# Project: FIMGuard
# Module: Manifest Reader
# Purpose: Validate and load SHA-256 manifests

load_manifest() {

    local manifest="$1"
    local -n hash_map="$2"

    local line
    local hash
    local path
    local line_number=0

    if [[ ! -f "$manifest" || ! -r "$manifest" ]]; then
        echo "Error: Cannot read manifest." >&2
        return 1
    fi

    hash_map=()

    while IFS= read -r line || [[ -n "$line" ]]; do

        ((line_number+=1))

        hash="${line:0:64}"
        path="${line:66}"

        if [[ ${#line} -lt 69 ||
              "${line:64:2}" != "  " ||
              ! "$hash" =~ ^[a-fA-F0-9]{64}$ ]]; then

            echo "Error: Invalid manifest entry at line $line_number." >&2
            return 1

        fi

        if [[ "$path" != ./* ||
              "$path" == "./" ||
              "$path" == *"/../"* ||
              "$path" == */.. ||
              "$path" == *"/./"* ||
              "$path" == */. ||
              "$path" == *//* ||
              "$path" == */ ||
              "$path" == *\\* ]]; then

            echo "Error: Unsupported or unsafe path at line $line_number." >&2
            return 1

        fi

        if [[ -n "${hash_map[$path]+exists}" ]]; then
            echo "Error: Duplicate path at line $line_number." >&2
            return 1
        fi

        hash_map["$path"]="${hash,,}"

    done < "$manifest" || return 1

    return 0
}
