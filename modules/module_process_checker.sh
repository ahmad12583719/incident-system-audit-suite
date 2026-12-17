#!/bin/bash
# Member 4 - Process and Zombie Process Checker

run_process_checker() {
    local zombies

    module_header "4" "PROCESS AND ZOMBIE CHECKER"
    echo "Top five CPU-consuming processes:"
    echo "PID      NAME                  CPU       MEMORY"
    ps -eo pid=,comm=,%cpu=,%mem= --sort=-%cpu | \
        awk '$2 != "ps" && count < 5 {
            printf "%-8s %-21s %6s%%   %6s%%\n", $1, $2, $3, $4
            count++
        }'

    echo
    echo "Zombie processes:"
    zombies=$(ps aux | awk '$8 ~ /Z/ {print "PID: " $2 "  Name: " $11}')
    if [ -n "$zombies" ]; then
        echo "$zombies"
    else
        echo "[NONE] No zombie processes detected."
    fi

    echo
    echo "This module only reads process information. No process is changed or stopped."
    set_module_status 4 "DONE"
}
