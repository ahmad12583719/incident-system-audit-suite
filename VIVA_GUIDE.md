# Viva Guide: Incident & System Audit Suite

## Project pitch

Incident & System Audit Suite is a simple modular Bash program for basic Linux auditing. The main script displays a menu, and the user selects one of five modules. Each module is stored in its own file and is loaded with `source`. This gives every student one clear responsibility.

The project checks logs, files, system resources, processes, and creates a report. It uses standard Linux commands and does not require advanced software.

## Six-file architecture

- `audit_suite.sh`: main menu, shared helper functions, complete-audit flow, and Ctrl+C trap
- `modules/module_log_analyzer.sh`: Member 1
- `modules/module_file_checker.sh`: Member 2
- `modules/module_resource_monitor.sh`: Member 3
- `modules/module_process_checker.sh`: Member 4
- `modules/module_report_exporter.sh`: Member 5

The main script defines simple helper functions such as `check_file`, `check_directory`, `module_header`, and `show_progress`. Then it sources the five module files.

## Member responsibilities

### Member 1: Log Analyzer

The function checks that a log file exists and is readable. It counts lines with `wc -l`, counts `ERROR` with `grep -c`, searches for `unauthorized` with `grep -i`, and displays repeated entries using `sort | uniq -c | sort -nr`.

Questions: Why use `grep -i`? To ignore uppercase/lowercase differences. Why use `sort` before `uniq`? `uniq` counts adjacent matching lines. What does `wc -l` do? Counts lines.

### Member 2: File and Directory Checker

The function stores expected filenames in an array. A `for` loop checks each one with `-f`. Other loops use `*.exe` and `*.bat` to find suspicious files. Permission tests use `-r`, `-w`, and `-x`.

Questions: Why use an array? It stores several filenames together. Why use `-f`? It checks whether a regular file exists. What does `-x` check? Whether a file is executable.

### Member 3: Resource Monitor

The function uses `df -h` for disk information, `awk` and `sed` to extract the percentage, and compares it with 80 using `-gt`. It uses `free -m` for memory and a `while` loop with `sleep` for timed samples.

Questions: Why remove `%`? Numeric comparison needs only the number. What does `df` show? Disk space. What does `free` show? Memory usage.

### Member 4: Process Checker

The function uses `ps` to display the top CPU processes. It uses `awk` to find process state `Z`, which means zombie. It can search with `pgrep` and asks for confirmation before using `kill`. `$?` checks whether `pgrep` or `kill` succeeded.

Questions: What is a zombie process? A finished process waiting for its parent to collect its result. What is `$?`? The previous command's exit status. Why ask before `kill`? To avoid stopping a process by mistake.

### Member 5: Report Exporter

The function creates a timestamp, runs all modules inside a grouped block, writes output with `>`, and writes errors with `2>`. It prints a summary and saves both filenames. The main script handles Ctrl+C using `trap`.

Questions: What does `>` do? It overwrites a file. What does `>>` do? It appends to a file. What is `SIGINT`? The interrupt signal normally sent by Ctrl+C.

## Demo commands

```bash
cd /home/ubuntu/incident-system-audit-suite
chmod +x audit_suite.sh modules/*.sh testing/setup_test_env.sh
./testing/setup_test_env.sh
./audit_suite.sh
```

Run Module 1 and explain the counts:

```bash
./audit_suite.sh --module 1
```

Run Module 2 and show the missing and suspicious files:

```bash
./audit_suite.sh --module 2
```

Run the complete audit and show the simple progress counter:

```bash
./audit_suite.sh --auto
```

Run debug mode:

```bash
bash -x ./audit_suite.sh --module 1
```
