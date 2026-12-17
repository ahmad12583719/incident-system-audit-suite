#!/bin/bash
# Member 2 - File and Directory Integrity Checker

run_file_checker() {
    local target_dir="$1"
    local common_patterns=("*.py" "*.js" "*.html" "*.php" "*.conf" "*.yaml" "*.yml" "*.json" "*.log" "*.tar.gz" "*.zip")
    local pattern
    local item
    local permissions
    local pattern_found

    module_header "2" "FILE AND DIRECTORY INTEGRITY"
    if ! check_directory "$target_dir"; then
        set_module_status 2 "FAILED"
        return 1
    fi

    echo "Common project file types detected:"
    for pattern in "${common_patterns[@]}"; do
        pattern_found=0
        for item in "$target_dir"/$pattern; do
            if [ -f "$item" ]; then
                echo "[FOUND] $(basename "$item")"
                pattern_found=1
            fi
        done
        if [ "$pattern_found" -eq 0 ]; then
            echo "[NONE] $pattern"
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
