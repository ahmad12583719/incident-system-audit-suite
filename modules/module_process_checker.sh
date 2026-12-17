#!/bin/bash
# Member 4 - Process and Zombie Process Checker

run_process_checker() {
    local zombies

    module_header "4" "PROCESS AND ZOMBIE CHECKER"
    echo "Top five CPU-consuming processes:"
    ps -eo pid,%cpu,%mem,cmd --sort=-%cpu | head -n 6

    echo
    echo "Zombie processes:"
    zombies=$(ps aux | awk '$8 ~ /Z/ {print $2, $11}')
    if [ -n "$zombies" ]; then
        echo "$zombies"
    else
        echo "No zombie processes detected."
    fi

    set_module_status 4 "DONE"
}
