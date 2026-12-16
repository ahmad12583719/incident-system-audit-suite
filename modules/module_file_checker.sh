#!/bin/bash
# Member 2 - File and Directory Integrity Checker

run_file_checker() {
    local target_dir="$1"
    # Change this list to match the files expected in the directory being audited.
    local expected_files=("README.md" "config.conf" "access.log" "backup.tar.gz")
    local expected_file
    local item
    local permissions

    module_header "2" "FILE AND DIRECTORY INTEGRITY"
    if ! check_directory "$target_dir"; then
        set_module_status 2 "FAILED"
        return 1
    fi

    echo "Expected files:"
    for expected_file in "${expected_files[@]}"; do
        if [ -f "$target_dir/$expected_file" ]; then
            echo "[PRESENT] $expected_file"
        else
            echo "[MISSING] $expected_file"
        fi
    done

    echo
    echo "Suspicious or executable files:"
    for item in "$target_dir"/*.exe "$target_dir"/*.bat; do
        if [ -f "$item" ]; then
            echo "[REVIEW] $(basename "$item")"
        fi
    done
    for item in "$target_dir"/*; do
        if [ -f "$item" ] && [ -x "$item" ]; then
            echo "[EXECUTABLE] $(basename "$item")"
        fi
    done

    echo
    echo "Permissions (R=read, W=write, X=execute):"
    for item in "$target_dir"/*; do
        if [ -f "$item" ]; then
            permissions=""
            [ -r "$item" ] && permissions="${permissions}R"
            [ -w "$item" ] && permissions="${permissions}W"
            [ -x "$item" ] && permissions="${permissions}X"
            echo "$(basename "$item"): $permissions"
        fi
    done

    set_module_status 2 "DONE"
}
