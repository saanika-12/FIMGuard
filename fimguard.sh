#!/bin/bash

# Project: FIMGuard
# Developers: Saanika and Pruvi

PROJECT_DIR=$(CDPATH= cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1

source "$PROJECT_DIR/baseline.sh" || exit 1
source "$PROJECT_DIR/security.sh" || exit 1
source "$PROJECT_DIR/ui.sh" || exit 1
source "$PROJECT_DIR/report_viewer.sh" || exit 1
source "$PROJECT_DIR/manifest_reader.sh" || exit 1
source "$PROJECT_DIR/report.sh" || exit 1
source "$PROJECT_DIR/compare.sh" || exit 1

display_menu() {
    echo "================================================"
    echo "                    FIMGuard"
    echo " File Integrity Monitoring and Tamper Detection"
    echo "================================================"
    echo
    echo "  1. Create Baseline"
    echo "  2. Check File Integrity"
    echo "  3. View Reports"
    echo "  4. Security Recommendations"
    echo "  5. About FIMGuard"
    echo "  6. Exit"
    echo
    echo "================================================"
}

while true; do

    display_styled_menu

    IFS= read -r -p "Enter your choice: " choice || break

    case "$choice" in
        1|01)
            echo
            echo "----- Create Baseline -----"

            IFS= read -r -p "Enter monitored directory: " directory || break
            IFS= read -r -p "Enter manifest path: " manifest || break

            create_baseline "$directory" "$manifest"
            ;;

        2|02)
            echo
            echo "----- Check File Integrity -----"
            IFS= read -r -p "Enter monitored directory: " directory || break
            IFS= read -r -p "Enter baseline manifest path: " manifest || break
            if ! compare_baseline "$directory" "$manifest"; then
                printf "%s\n" "${RED}[ ERROR ] Integrity check could not be completed successfully.${RESET}"
            fi
            ;;

        3|03)
            view_reports "$PROJECT_DIR/reports"
            ;;

        4|04)
            show_security_recommendations
            ;;

        5|05)
            echo "FIMGuard - File Integrity Monitoring System"
            echo "Developed by Saanika and Pruvi."
            echo "Powered by Bash and SHA-256."
            ;;

        6|06)
            echo "Thank you for using FIMGuard!"
            break
            ;;

        *)
            echo "Invalid choice. Please enter a number from 1 to 6."
            ;;
    esac

    echo
    read -r -p "Press Enter to continue..." || break
    echo

done
