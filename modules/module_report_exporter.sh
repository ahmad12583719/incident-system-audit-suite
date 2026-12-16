#!/bin/bash
# Member 5 - Report Exporter and Summary

run_report_exporter() {
    local target_dir="$1"
    local log_file="$2"
    local report_dir="$3"
    local timestamp
    local report_file
    local error_file

    module_header "5" "REPORT EXPORTER AND SUMMARY"
    mkdir -p "$report_dir"
    timestamp=$(date '+%Y%m%d_%H%M%S')
    report_file="$report_dir/audit_report_$timestamp.txt"
    error_file="$report_dir/audit_errors_$timestamp.log"

    {
        echo "Incident & System Audit Suite"
        echo "Generated: $(date)"
        echo "========================================"
        run_log_analyzer "$log_file"
        run_file_checker "$target_dir"
        run_resource_monitor "$target_dir" 1
        run_process_checker
        echo
        echo "SUMMARY"
        echo "ERROR entries: $(grep -c 'ERROR' "$log_file" 2>/dev/null || echo 0)"
        echo "Unauthorized entries: $(grep -i -c 'unauthorized' "$log_file" 2>/dev/null || echo 0)"
        echo "Report status: COMPLETE"
    } > "$report_file" 2> "$error_file"

    echo "Report saved to: $report_file"
    echo "Error log saved to: $error_file"
    set_module_status 5 "DONE"
}
