#!/bin/bash
# Member 3 - Disk and Memory Resource Monitor

run_resource_monitor() {
    local check_path="$1"
    local disk_line
    local usage_percent
    local threshold=80

    module_header "3" "DISK AND MEMORY MONITOR"
    if ! check_directory "$check_path"; then
        set_module_status 3 "FAILED"
        return 1
    fi

    echo "Disk information:"
    df -h "$check_path"
    disk_line=$(df "$check_path" | tail -n 1)
    usage_percent=$(echo "$disk_line" | awk '{print $5}' | sed 's/%//')

    if [ "$usage_percent" -gt "$threshold" ]; then
        echo "[WARNING] Disk usage is above $threshold percent."
    else
        echo "[OK] Disk usage is $usage_percent percent."
    fi

    echo
    echo "Memory information:"
    free -m

    set_module_status 3 "DONE"
}
