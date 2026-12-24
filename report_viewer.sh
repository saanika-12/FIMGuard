#!/bin/bash

# Project: FIMGuard
# Module: Report Viewer

view_reports() (

    local report_dir="$1"
    local choice
    local file
    local index
    local i
    local -a reports=()

    echo
    printf '%s\n' "${SILVER}====================================================${RESET}"
    printf '%s\n' "${ICE_CYAN}                 FIMGUARD REPORTS${RESET}"
    printf '%s\n' "${SILVER}====================================================${RESET}"
    echo

    if [[ ! -d "$report_dir" ]]; then
        printf '%s\n' "${RED}[ ERROR ] Reports directory not found.${RESET}"
        return 1
    fi

    if [[ ! -r "$report_dir" || ! -x "$report_dir" ]]; then
        printf '%s\n' "${RED}[ ERROR ] Cannot access reports directory.${RESET}"
        return 1
    fi

    shopt -s nullglob

    for file in "$report_dir"/*.txt "$report_dir"/*.csv; do
        if [[ -f "$file" && ! -L "$file" ]]; then
            reports+=("$file")
        fi
    done

    if [[ ${#reports[@]} -eq 0 ]]; then
        printf '%s\n' "${YELLOW}[ INFO ] No reports available.${RESET}"
        return 0
    fi

    for ((i=0; i<${#reports[@]}; i++)); do
        printf '  %s[%02d]%s %s\n' \
            "$ICE_CYAN" "$((i+1))" "$RESET" \
            "$(basename -- "${reports[i]}")"
    done

    echo
    printf '%s\n' "${ICE_CYAN}[0]${RESET} Return to Main Menu"
    echo

    IFS= read -r -p "Select a report: " choice || return 1

    if [[ "$choice" == "0" ]]; then
        return 0
    fi

    if [[ ! "$choice" =~ ^[1-9][0-9]{0,8}$ ]]; then
        printf '%s\n' "${RED}[ ERROR ] Invalid selection.${RESET}"
        return 1
    fi

    if (( choice > ${#reports[@]} )); then
        printf '%s\n' "${RED}[ ERROR ] Report does not exist.${RESET}"
        return 1
    fi

    index=$((choice-1))
    file="${reports[index]}"

    if [[ ! -f "$file" || -L "$file" || ! -r "$file" ]]; then
        printf '%s\n' "${RED}[ ERROR ] Cannot read selected report.${RESET}"
        return 1
    fi

    echo
    printf '%s\n' "${ICE_CYAN}Viewing: $(basename -- "$file")${RESET}"
    echo

    cat -- "$file"
)
