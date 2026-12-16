#!/bin/bash
# Member 4 - Process and Zombie Process Checker

run_process_checker() {
    local process_name="${1:-}"
    local matching_pids
    local pid
    local answer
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

    if [ -n "$process_name" ]; then
        echo
        echo "Searching for: $process_name"
        matching_pids=$(pgrep -f "$process_name")
        if [ "$?" -eq 0 ]; then
            echo "Matching PID(s): $matching_pids"
            read -r -p "Terminate these processes? (y/N): " answer
            if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
                for pid in $matching_pids; do
                    kill "$pid"
                    if [ "$?" -eq 0 ]; then echo "Termination signal sent to PID $pid."; fi
                done
            else
                echo "No process was terminated."
            fi
        else
            echo "No matching process found."
        fi
    fi

    set_module_status 4 "DONE"
}
