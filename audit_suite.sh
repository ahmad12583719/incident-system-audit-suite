#!/bin/bash
# Incident & System Audit Suite - Main Controller
# This file provides the menu and loads the five module libraries.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# Default paths can be changed from the menu with option C or supplied on the CLI.
TARGET_DIR="$SCRIPT_DIR"
LOG_FILE="/var/log/syslog"
REPORT_DIR="$SCRIPT_DIR/reports"

# Simple shared helper functions used by all modules.
log_message() {
    local level="$1"
    local message="$2"
    echo "[$level] $message"
}

check_file() {
    local file_path="$1"
    if [ -f "$file_path" ] && [ -r "$file_path" ]; then
        return 0
    fi
    log_message "ERROR" "File is missing or not readable: $file_path"
    return 1
}

check_directory() {
    local directory_path="$1"
    if [ -d "$directory_path" ]; then
        return 0
    fi
    log_message "ERROR" "Directory does not exist: $directory_path"
    return 1
}

print_banner() {
    clear
    echo "============================================================"
    echo "          INCIDENT & SYSTEM AUDIT SUITE"
    echo "============================================================"
    echo "Target directory: $TARGET_DIR"
    echo "Log file:         $LOG_FILE"
    echo "============================================================"
}

module_header() {
    local number="$1"
    local title="$2"
    echo
    echo "------------------------------------------------------------"
    echo "MODULE $number: $title"
    echo "------------------------------------------------------------"
}

show_progress() {
    local completed="$1"
    echo "Audit progress: $completed/5 modules completed"
}

set_module_status() {
    local module_number="$1"
    local status="$2"
    case "$module_number" in
        1) STATUS_1="$status" ;;
        2) STATUS_2="$status" ;;
        3) STATUS_3="$status" ;;
        4) STATUS_4="$status" ;;
        5) STATUS_5="$status" ;;
    esac
}

show_menu() {
    print_banner
    echo
    echo "Module status:"
    echo "1. Log analyzer                 [$STATUS_1]"
    echo "2. File and directory checker   [$STATUS_2]"
    echo "3. Disk and memory monitor      [$STATUS_3]"
    echo "4. Process and zombie checker   [$STATUS_4]"
    echo "5. Report exporter              [$STATUS_5]"
    echo
    echo "A. Run complete audit"
    echo "C. Change target paths"
    echo "R. Reset module status"
    echo "H. Help"
    echo "0. Exit"
}

run_complete_audit() {
    local completed=0
    clear
    print_banner
    echo "Starting complete audit..."
    show_progress "$completed"

    run_log_analyzer "$LOG_FILE"
    completed=1
    show_progress "$completed"

    run_file_checker "$TARGET_DIR"
    completed=2
    show_progress "$completed"

    run_resource_monitor "$TARGET_DIR" 1
    completed=3
    show_progress "$completed"

    run_process_checker
    completed=4
    show_progress "$completed"

    run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR"
    completed=5
    show_progress "$completed"
    echo
    echo "Complete audit finished successfully."
}

show_help() {
    echo
    echo "Choose 1 to 5 to run one module."
    echo "Choose A to run all modules and create a report."
    echo "Choose C to change the directory and log file."
    echo "Choose R to reset the status display."
    echo "Press Ctrl+C to exit safely."
}

interactive_menu() {
    local choice
    local process_name
    local samples

    STATUS_1="READY"
    STATUS_2="READY"
    STATUS_3="READY"
    STATUS_4="READY"
    STATUS_5="READY"

    while true; do
        show_menu
        read -r -p "Enter your choice: " choice
        case "$choice" in
            1)
                run_log_analyzer "$LOG_FILE"
                read -r -p "Press Enter to return to menu..." pause
                ;;
            2)
                run_file_checker "$TARGET_DIR"
                read -r -p "Press Enter to return to menu..." pause
                ;;
            3)
                read -r -p "Number of samples [2]: " samples
                run_resource_monitor "$TARGET_DIR" "${samples:-2}"
                read -r -p "Press Enter to return to menu..." pause
                ;;
            4)
                read -r -p "Process name, or press Enter to skip: " process_name
                run_process_checker "$process_name"
                read -r -p "Press Enter to return to menu..." pause
                ;;
            5)
                run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR"
                read -r -p "Press Enter to return to menu..." pause
                ;;
            A|a)
                run_complete_audit
                read -r -p "Press Enter to return to menu..." pause
                ;;
            C|c)
                read -r -p "Target directory [$TARGET_DIR]: " new_directory
                if [ -n "$new_directory" ]; then TARGET_DIR="$new_directory"; fi
                read -r -p "Log file [$LOG_FILE]: " new_log
                if [ -n "$new_log" ]; then LOG_FILE="$new_log"; fi
                ;;
            R|r)
                STATUS_1="READY"; STATUS_2="READY"; STATUS_3="READY"; STATUS_4="READY"; STATUS_5="READY"
                ;;
            H|h)
                show_help
                read -r -p "Press Enter to return to menu..." pause
                ;;
            0)
                echo "Exiting safely."
                break
                ;;
            *)
                log_message "WARN" "Invalid choice. Please select a menu option."
                sleep 1
                ;;
        esac
    done
}

handle_interrupt() {
    echo
    log_message "WARN" "Ctrl+C received. Exiting safely."
    exit 130
}
trap handle_interrupt SIGINT

source "$SCRIPT_DIR/modules/module_log_analyzer.sh"
source "$SCRIPT_DIR/modules/module_file_checker.sh"
source "$SCRIPT_DIR/modules/module_resource_monitor.sh"
source "$SCRIPT_DIR/modules/module_process_checker.sh"
source "$SCRIPT_DIR/modules/module_report_exporter.sh"

main() {
    local debug=0
    local argument
    for argument in "$@"; do
        if [ "$argument" = "--debug" ]; then debug=1; fi
    done
    if [ "$debug" -eq 1 ]; then set -x; fi
    if [ "${1:-}" = "--debug" ]; then shift; fi

    case "${1:-}" in
        --auto)
            if [ -n "${2:-}" ]; then TARGET_DIR="$2"; fi
            if [ -n "${3:-}" ]; then LOG_FILE="$3"; fi
            run_complete_audit
            ;;
        --module)
            if [ -n "${3:-}" ]; then TARGET_DIR="$3"; fi
            if [ -n "${4:-}" ]; then LOG_FILE="$4"; fi
            case "$2" in
                1) run_log_analyzer "$LOG_FILE" ;;
                2) run_file_checker "$TARGET_DIR" ;;
                3) run_resource_monitor "$TARGET_DIR" 2 ;;
                4) run_process_checker ;;
                5) run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR" ;;
                *) echo "Use --module with a number from 1 to 5."; return 1 ;;
            esac
            ;;
        --help|-h)
            echo "Usage: $0 | $0 --auto | $0 --module 1-5 | $0 --debug"
            ;;
        *) interactive_menu ;;
    esac
}

main "$@"
