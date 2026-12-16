#!/bin/bash
# Member 1 - Log and Intrusion Pattern Analyzer

run_log_analyzer() {
    local log_file="$1"
    local total_lines
    local error_count
    local unauthorized_count

    module_header "1" "LOG AND INTRUSION ANALYZER"
    if ! check_file "$log_file"; then
        set_module_status 1 "FAILED"
        return 1
    fi

    total_lines=$(wc -l < "$log_file")
    error_count=$(grep -c "ERROR" "$log_file")
    unauthorized_count=$(grep -i -c "unauthorized" "$log_file")

    echo "Log file: $log_file"
    echo "Total lines: $total_lines"
    echo "ERROR entries: $error_count"
    echo "Unauthorized entries: $unauthorized_count"
    echo
    echo "Recent ERROR and unauthorized entries:"
    grep -E "ERROR|unauthorized" "$log_file" | tail -n 5
    echo
    echo "Top recurring entries:"
    sort "$log_file" | uniq -c | sort -nr | head -n 5

    set_module_status 1 "DONE"
}
