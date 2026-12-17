#!/bin/bash
# Member 1 - Log and Intrusion Pattern Analyzer

run_log_analyzer() {
    local log_file="$1"
    local total_lines
    local error_count
    local unauthorized_count
    local matching_lines
    local recurring_lines

    module_header "1" "LOG AND INTRUSION ANALYZER"
    if ! check_file "$log_file"; then
        set_module_status 1 "FAILED"
        return 1
    fi

    total_lines=$(wc -l < "$log_file")
    echo "Log file: $log_file"
    echo "Text lines: $total_lines"

    if [ "$total_lines" -eq 0 ]; then
        echo "[INFO] No text lines were found in this file."
        echo "[INFO] Choose a text-based log, such as an .log file, for useful analysis."
        set_module_status 1 "DONE"
        return 0
    fi

    error_count=$(grep -c "ERROR" "$log_file")
    unauthorized_count=$(grep -i -c "unauthorized" "$log_file")

    echo "ERROR lines: $error_count"
    echo "Unauthorized lines: $unauthorized_count"
    echo
    echo "Recent ERROR and unauthorized entries:"
    matching_lines=$(grep -i -E "ERROR|unauthorized" "$log_file" | tail -n 5)
    if [ -n "$matching_lines" ]; then
        echo "$matching_lines"
    else
        echo "[NONE] No matching entries found."
    fi

    echo
    echo "Top recurring complete lines:"
    recurring_lines=$(sort "$log_file" | uniq -c | sort -nr | head -n 5)
    if [ -n "$recurring_lines" ]; then
        echo "$recurring_lines"
    else
        echo "[NONE] No recurring lines found."
    fi

    set_module_status 1 "DONE"
}
