#!/bin/bash
# Incident & System Audit Suite - simple controller

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR=""
LOG_FILE=""
REPORT_DIR="$SCRIPT_DIR/reports"

log_message() {
    if [ "$1" = "ERROR" ]; then
        echo "[$1] $2" >&2
    else
        echo "[$1] $2"
    fi
}

check_file() {
    if [ -f "$1" ] && [ -r "$1" ]; then
        return 0
    fi
    log_message "ERROR" "File is missing or not readable: $1"
    return 1
}

check_directory() {
    if [ -d "$1" ]; then
        return 0
    fi
    log_message "ERROR" "Directory does not exist: $1"
    return 1
}

module_header() {
    echo
    echo "------------------------------------------------------------"
    echo "MODULE $1: $2"
    echo "------------------------------------------------------------"
}

# Modules call this after finishing. The simple controller does not need a status table.
set_module_status() {
    :
}

show_banner() {
    echo "============================================================"
    echo "          INCIDENT & SYSTEM AUDIT SUITE"
    echo "============================================================"
    echo "Target directory: ${TARGET_DIR:-not set; enter one when prompted}"
    echo "Log file:         ${LOG_FILE:-not set; enter one when prompted}"
    echo "============================================================"
}

run_complete_audit() {
    echo "Starting complete audit..."
    echo "Audit progress: 0/5 modules completed"
    run_log_analyzer "$LOG_FILE"
    echo "Audit progress: 1/5 modules completed"
    run_file_checker "$TARGET_DIR"
    echo "Audit progress: 2/5 modules completed"
    run_resource_monitor "$TARGET_DIR"
    echo "Audit progress: 3/5 modules completed"
    run_process_checker
    echo "Audit progress: 4/5 modules completed"
    run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR"
    echo "Audit progress: 5/5 modules completed"
    echo
    echo "Complete audit finished successfully."
}

show_help() {
    echo "Usage:"
    echo "  ./audit_suite.sh                         Interactive menu"
    echo "  ./audit_suite.sh --auto DIR LOG          Complete audit"
    echo "  ./audit_suite.sh --module N DIR LOG      Run one module"
    echo "  ./audit_suite.sh --debug --module N DIR LOG"
    echo
    echo "Modules: 1=logs  2=files  3=resources  4=processes  5=report"
}

show_operations_guide() {
    echo
    echo "OPERATIONS GUIDE"
    echo "1. Target directory: enter the folder you want to inspect."
    echo "   Examples: /var/www, /home/user/project, or the project folder."
    echo "2. Log file: enter a readable log file when prompted."
    echo "   Find one with: find /var/log -maxdepth 1 -type f -readable | head -n 1"
    echo "3. Choose 1-5 for one module, or A for a complete audit."
    echo "4. After an operation, press Enter to return to this menu."
    echo "5. Choose 0 when you want to exit."
    echo
    echo "The suite reads information only, except that Module 5 creates reports/."
}

get_interactive_paths() {
    local answer

    read -r -p "Target directory: " answer
    [ -n "$answer" ] && TARGET_DIR="$answer"
    if [ -z "$TARGET_DIR" ]; then
        log_message "ERROR" "A target directory path is required."
        return 1
    fi
    if ! check_directory "$TARGET_DIR"; then
        return 1
    fi

    read -r -p "Readable log file: " answer
    [ -n "$answer" ] && LOG_FILE="$answer"
    if [ -z "$LOG_FILE" ]; then
        log_message "ERROR" "A readable log file path is required."
        return 1
    fi
    check_file "$LOG_FILE"
}

interactive_menu() {
    local choice

    show_banner
    if ! get_interactive_paths; then
        log_message "ERROR" "Interactive setup failed. Run again with valid paths."
        return 1
    fi

    while true; do
        echo
        echo "1. Log analyzer"
        echo "2. File and directory checker"
        echo "3. Disk and memory monitor"
        echo "4. Process and zombie checker"
        echo "5. Report exporter"
        echo "A. Complete audit"
        echo "G. Operations guide"
        echo "H. Help"
        echo "0. Exit"
        read -r -p "Choose an option: " choice

        case "$choice" in
            1) run_log_analyzer "$LOG_FILE" ;;
            2) run_file_checker "$TARGET_DIR" ;;
            3) run_resource_monitor "$TARGET_DIR" ;;
            4) run_process_checker ;;
            5) run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR" ;;
            A|a) run_complete_audit ;;
            G|g) show_operations_guide ;;
            H|h) show_help ;;
            0) echo "Exiting safely."; return 0 ;;
            *) log_message "WARN" "Invalid choice." ;;
        esac

        read -r -p "Press Enter to continue..." pause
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
    if [ "${1:-}" = "--debug" ]; then
        shift
        set -x
    fi

    case "${1:-}" in
        --auto)
            TARGET_DIR="${2:-$TARGET_DIR}"
            LOG_FILE="${3:-$LOG_FILE}"
            run_complete_audit
            ;;
        --module)
            TARGET_DIR="${3:-$TARGET_DIR}"
            LOG_FILE="${4:-$LOG_FILE}"
            case "${2:-}" in
                1) run_log_analyzer "$LOG_FILE" ;;
                2) run_file_checker "$TARGET_DIR" ;;
                3) run_resource_monitor "$TARGET_DIR" ;;
                4) run_process_checker ;;
                5) run_report_exporter "$TARGET_DIR" "$LOG_FILE" "$REPORT_DIR" ;;
                *) echo "Choose a module number from 1 to 5."; return 1 ;;
            esac
            ;;
        --help|-h) show_help ;;
        *) interactive_menu ;;
    esac
}

main "$@"
