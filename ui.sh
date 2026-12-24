#!/bin/bash

# Project: FIMGuard
# Module: User Interface

# Custom RGB colour palette

ELECTRIC_BLUE=$'\033[1;38;2;0;191;255m'
ICE_CYAN=$'\033[1;38;2;0;245;255m'
SILVER=$'\033[1;38;2;226;232;240m'
GREEN=$'\033[1;38;2;57;255;136m'
RED=$'\033[1;38;2;255;71;87m'
YELLOW=$'\033[1;38;2;255;214;10m'
BLUE=$'\033[1;38;2;56;189;248m'
GREY=$'\033[38;2;148;163;184m'
RESET=$'\033[0m'

# Disable colours when output is redirected
# or when the terminal does not support them

if [[ ! -t 1 || "$TERM" == "dumb" || -n "${NO_COLOR:-}" ]]; then
    ELECTRIC_BLUE=''
    ICE_CYAN=''
    SILVER=''
    GREEN=''
    RED=''
    YELLOW=''
    BLUE=''
    GREY=''
    RESET=''
fi


display_styled_menu() {

    printf '%s\n' "${ELECTRIC_BLUE}"
    cat <<'BANNER'
  _____ ___ __  __  ____                     _
 |  ___|_ _|  \/  |/ ___|_   _  __ _ _ __ __| |
 | |_   | || |\/| | |  _| | | |/ _` | '__/ _` |
 |  _|  | || |  | | |_| | |_| | (_| | | | (_| |
 |_|   |___|_|  |_|\____|\__,_|\__,_|_|  \__,_|
BANNER

    printf '%s\n' "${RESET}"
    printf '%s\n' "${SILVER}====================================================${RESET}"
    printf '%s\n' "${SILVER}    FILE INTEGRITY MONITORING & TAMPER DETECTION${RESET}"
    printf '%s\n' "${GREY}              BASH / SHA-256 / LINUX${RESET}"
    printf '%s\n' "${SILVER}====================================================${RESET}"

    echo

    printf '%s\n' "${GREEN}[ ONLINE ]${RESET} Application ready"

    echo

    printf '%s\n' "${ICE_CYAN}[01]${RESET} Create Baseline"
    printf '%s\n' "${ICE_CYAN}[02]${RESET} Check File Integrity"
    printf '%s\n' "${ICE_CYAN}[03]${RESET} View Reports"
    printf '%s\n' "${ICE_CYAN}[04]${RESET} Security Recommendations"
    printf '%s\n' "${ICE_CYAN}[05]${RESET} About FIMGuard"
    printf '%s\n' "${ICE_CYAN}[06]${RESET} Exit"

    echo

    printf '%s\n' "${SILVER}====================================================${RESET}"
}
