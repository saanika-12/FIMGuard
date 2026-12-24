#!/bin/bash

# Project: FIMGuard
# Module: Baseline Creation and Management
# Developer: Saanika

# Function to validate the selected directory

validate_directory() {
    local directory="$1"

    if [[ -z "$directory" ]]; then
        echo "Error: Directory path cannot be empty." >&2
        return 1
    fi

    if [[ ! -e "$directory" ]]; then
        echo "Error: Path does not exist or cannot be accessed." >&2
        return 1
    fi

    if [[ ! -d "$directory" ]]; then
        echo "Error: Selected path is not a directory." >&2
        return 1
    fi

    if [[ ! -r "$directory" || ! -x "$directory" ]]; then
        echo "Error: Insufficient directory permissions." >&2
        return 1
    fi

    echo "Directory validation successful."
    return 0
}

# Function to recursively generate SHA-256 hashes

generate_hashes() {
    local directory="$1"

    validate_directory "$directory" >&2 || return 1

    (
        CDPATH= cd -P -- "$directory" &&
        find . -type f -exec sha256sum {} +
    )
}

# Function to validate the destination manifest path

validate_manifest_path() {
    local directory="$1"
    local manifest="$2"
    local parent_dir
    local absolute_directory
    local absolute_parent

    if [[ -z "$manifest" ]]; then
        echo "Error: Manifest path cannot be empty." >&2
        return 1
    fi

    if [[ -d "$manifest" || "$manifest" == */ ]]; then
        echo "Error: Manifest must be a file path." >&2
        return 1
    fi

    if [[ -L "$manifest" ]]; then
        echo "Error: Symbolic link destinations are not allowed." >&2
        return 1
    fi

    if [[ -e "$manifest" && ! -f "$manifest" ]]; then
        echo "Error: Invalid manifest destination." >&2
        return 1
    fi

    parent_dir=$(dirname -- "$manifest") || return 1

    if [[ ! -d "$parent_dir" ]]; then
        echo "Error: Manifest directory does not exist." >&2
        return 1
    fi

    if [[ ! -w "$parent_dir" || ! -x "$parent_dir" ]]; then
        echo "Error: Insufficient destination permissions." >&2
        return 1
    fi

    absolute_directory=$(realpath -e -- "$directory") || return 1
    absolute_parent=$(realpath -e -- "$parent_dir") || return 1

    if [[ "$absolute_directory" == "/" ||
          "$absolute_parent" == "$absolute_directory" ||
          "$absolute_parent" == "$absolute_directory/"* ]]; then
        echo "Error: Manifest cannot be stored inside the monitored directory." >&2
        return 1
    fi

    echo "Manifest path validation successful."
    return 0
}

# Function to safely create a baseline manifest

create_baseline() {
    local directory="$1"
    local manifest="$2"
    local parent_dir
    local temp_file
    local choice
    local file_count
    local replace_existing=0

    # Validate the selected directory
    validate_directory "$directory" || return 1

    # Validate the manifest destination
    validate_manifest_path "$directory" "$manifest" || return 1

    # Request confirmation before replacing a baseline
    if [[ -e "$manifest" ]]; then
        echo "Warning: A baseline already exists."

        read -r -p "Replace existing baseline? (y/n): " choice || return 1

        if [[ "$choice" != "y" && "$choice" != "Y" ]]; then
            echo "Baseline replacement cancelled."
            return 1
        fi

        replace_existing=1
    fi

    # Find the destination directory
    parent_dir=$(dirname -- "$manifest") || return 1

    # Create a temporary file in the destination directory
    temp_file=$(mktemp -- "$parent_dir/.fimguard.XXXXXX") || {
        echo "Error: Could not create temporary file." >&2
        return 1
    }

    echo "Generating SHA-256 hashes..."

    # Generate hashes and check for failures
    if ! generate_hashes "$directory" > "$temp_file"; then
        echo "Error: Hash generation failed." >&2
        rm -f -- "$temp_file"
        return 1
    fi

    # Count the recorded entries
    file_count=$(wc -l < "$temp_file") || {
        rm -f -- "$temp_file"
        return 1
    }

    # Revalidate the destination before publishing
    if ! validate_manifest_path "$directory" "$manifest"; then
        rm -f -- "$temp_file"
        return 1
    fi

    # Publish the completed manifest
    if [[ "$replace_existing" == 1 ]]; then
        if ! mv -fT -- "$temp_file" "$manifest"; then
            echo "Error: Could not replace baseline." >&2
            rm -f -- "$temp_file"
            return 1
        fi
    else
        if ! ln -T -- "$temp_file" "$manifest"; then
            echo "Error: Could not save new baseline." >&2
            rm -f -- "$temp_file"
            return 1
        fi

        rm -f -- "$temp_file"
    fi

    # Display the result
    echo "========================================"
    echo "Baseline created successfully!"
    echo "Monitored directory: $directory"
    echo "Manifest location: $manifest"
    echo "Files recorded: $file_count"
    echo "Created on: $(date)"
    echo "========================================"

    return 0
}
