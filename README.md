# Incident & System Audit Suite

Incident & System Audit Suite is a modular Bash command-line utility for lightweight Linux system auditing. It provides one simple controller and five focused modules for log review, file integrity, resource monitoring, process inspection, and report export.

The project is designed for Ubuntu, Kali Linux, and similar distributions. It uses Bash and standard Linux commands only.

## Project structure

```text
incident-system-audit-suite/
├── audit_suite.sh
├── README.md
├── .gitignore
├── modules/
│   ├── module_log_analyzer.sh
│   ├── module_file_checker.sh
│   ├── module_resource_monitor.sh
│   ├── module_process_checker.sh
│   └── module_report_exporter.sh
└── reports/                    # Created only when a report is generated
```

`audit_suite.sh` is the only file the user runs directly. The five files in `modules/` are loaded with Bash `source` and provide the audit functions. The `reports/` directory is not stored in the repository; Module 5 creates it automatically when needed. Interactive path settings are saved outside the repository under `~/.config/incident-audit-suite/config.conf`.

## Requirements

- Ubuntu, Kali Linux, or another Linux distribution
- Bash 4 or newer
- Standard utilities normally included with Linux: `cat`, `grep`, `awk`, `sed`, `cut`, `sort`, `uniq`, `wc`, `head`, `tail`, `tr`, `find`, `ps`, `pgrep`, `kill`, `df`, `free`, `sleep`, and `date`
- Read permission for log files and directories being inspected
- Write permission in the project directory for report generation

## Complete setup

Clone the repository:

```bash
git clone https://github.com/ahmad12583719/incident-system-audit-suite.git
cd incident-system-audit-suite
```

Make the scripts executable:

```bash
chmod +x audit_suite.sh modules/*.sh
```

Confirm the files are present:

```bash
ls -l audit_suite.sh modules/
```

The project is now ready to use. No package installation, database, or separate service is required. The first interactive run asks for a target directory and a readable log file, then saves those paths for later runs. The saved configuration belongs to the current user and is not uploaded to GitHub.

## How the program works

The controller performs these steps:

1. Defines shared helper functions such as file checks, directory checks, headers, status values, and progress messages.
2. Loads the five modules with `source`.
3. Uses either the interactive menu or command-line arguments.
4. Loads saved paths from the user's configuration file, or asks for valid paths on the first interactive run.
5. Passes the selected directory and log path to the appropriate module.
6. Handles Ctrl+C with a `SIGINT` trap.
7. Creates timestamped report files only when reporting is requested.

Every module has one main function:

| Module | File | Main function |
|---|---|---|
| 1 | `modules/module_log_analyzer.sh` | `run_log_analyzer` |
| 2 | `modules/module_file_checker.sh` | `run_file_checker` |
| 3 | `modules/module_resource_monitor.sh` | `run_resource_monitor` |
| 4 | `modules/module_process_checker.sh` | `run_process_checker` |
| 5 | `modules/module_report_exporter.sh` | `run_report_exporter` |

## Command-line modes

### 1. Interactive mode

Run the program without arguments:

```bash
./audit_suite.sh
```

The controller starts with saved paths when they exist. On the first interactive run, it asks for:

```text
Target directory: a directory you want to inspect
Log file:         a readable Linux log file
```

The values are saved in `~/.config/incident-audit-suite/config.conf`. Later interactive runs reuse them without asking again. Use menu option `C` to change and save them. If a saved path is deleted or becomes unreadable, the program asks for a replacement.

To discover a readable log on many Linux systems, run:

```bash
find /var/log -maxdepth 1 -type f -readable | head -n 1
```

Common choices include `/var/log/syslog` and `/var/log/auth.log`, but the correct path depends on the Linux distribution.

Interactive menu:

```text
1. Log analyzer
2. File and directory checker
3. Disk and memory monitor
4. Process and zombie checker
5. Report exporter
A. Run complete audit
C. Change target paths
R. Reset module status
H. Help
0. Exit
```

### 2. Complete audit mode

Run all five modules in order:

```bash
./audit_suite.sh --auto
```

Use custom paths:

```bash
./audit_suite.sh --auto /var/www /var/log/syslog
```

The first argument after `--auto` is the target directory. The second is the log file. Explicit command-line paths override saved paths for that run. The program displays progress from `0/5` to `5/5` and then creates the report files.

### 3. Single-module mode

Run a module with the default paths:

```bash
./audit_suite.sh --module 1
./audit_suite.sh --module 2
./audit_suite.sh --module 3
./audit_suite.sh --module 4
./audit_suite.sh --module 5
```

Run a module with custom paths:

```bash
./audit_suite.sh --module 1 /var/log /var/log/syslog
./audit_suite.sh --module 2 /var/www /var/log/syslog
./audit_suite.sh --module 3 /var /var/log/syslog
./audit_suite.sh --module 5 /var/www /var/log/syslog
```

The module number means:

```text
1  Log analysis
2  File and directory integrity
3  Disk and memory monitoring
4  Process and zombie inspection
5  Report export
```

Module 4 mainly uses the current process table, so it does not need a target directory or log file.

### 4. Help mode

Display a short usage line:

```bash
./audit_suite.sh --help
./audit_suite.sh -h
```

### 5. Debug mode

Enable Bash tracing with the `--debug` flag:

```bash
./audit_suite.sh --debug
./audit_suite.sh --debug --module 1 /var/log /var/log/syslog
```

You can also use Bash directly:

```bash
bash -x ./audit_suite.sh --module 1 /var/log /var/log/syslog
```

Debug mode prints commands as Bash executes them. It is useful for understanding variables, function calls, conditions, loops, and path errors.

## Module details

### Module 1: Log analyzer

The log analyzer:

- Checks that the path is a regular readable file with `-f` and `-r`
- Counts lines using `wc -l`
- Counts `ERROR` lines with `grep -c`
- Counts unauthorized activity with `grep -i -c`
- Displays recent matching entries with `grep` and `tail`
- Finds common full-line entries with `sort | uniq -c | sort -nr | head -n 5`

Example:

```bash
./audit_suite.sh --module 1 /var/log /var/log/syslog
```

### Module 2: File and directory checker

The file checker:

- Checks the target with `-d`
- Checks a small baseline list of common project files: `README.md` and `.gitignore`
- Scans for common Python, JavaScript, web, configuration, log, JSON, YAML, and archive file types
- Uses a `for` loop to compare expected files with actual files
- Uses wildcards such as `*.exe` and `*.bat`
- Checks read, write, and execute permissions with `-r`, `-w`, and `-x`

The baseline expected-file list is intentionally small:

```bash
expected_files=("README.md" ".gitignore")
```

These names are reported as present or missing. They are not mandatory for every type of directory. The module also scans common patterns such as `*.py`, `*.html`, `*.conf`, `*.log`, `*.tar.gz`, and `*.zip`. This allows one module to inspect Python projects, web projects, and general folders without pretending that every project has the same required files.

For a stricter application-specific audit, edit the `expected_files` array in `modules/module_file_checker.sh`. The rest of the module does not need to change.

Example:

```bash
./audit_suite.sh --module 2 /var/www /var/log/syslog
```

### Module 3: Resource monitor

The resource monitor:

- Displays filesystem information with `df -h`
- Extracts the disk percentage with `awk`
- Removes the percent sign with `sed`
- Compares the value against an 80 percent threshold using `-gt`
- Displays memory information with `free -m`
- Repeats samples with a `while` loop and `sleep`

Example:

```bash
./audit_suite.sh --module 3 /var /var/log/syslog
```

### Module 4: Process and zombie checker

The process checker:

- Lists the top five CPU processes with `ps`
- Searches for zombie state `Z` with `ps aux | awk`
- Searches for process names with `pgrep`
- Checks command success using `$?`
- Sends `kill` only after the user confirms with `y`

Run it from the menu or directly:

```bash
./audit_suite.sh --module 4
```

Do not terminate processes unless you understand their purpose and have authorization.

### Module 5: Report exporter

The report exporter:

- Creates `reports/` using `mkdir -p` when it is needed
- Creates a timestamp using `date`
- Redirects normal output with `>`
- Redirects errors with `2>`
- Runs the audit modules in one grouped block
- Saves a final summary

Generated files look like this:

```text
reports/audit_report_20261216_221500.txt
reports/audit_errors_20261216_221500.log
```

## Day-to-day workflows

### Daily server review

Review a server log and its main application directory:

```bash
cd incident-system-audit-suite
./audit_suite.sh --auto /var/www /var/log/syslog
```

After an interactive run has saved paths, this shorter command also works:

```bash
./audit_suite.sh --auto
```

Then inspect the newest report:

```bash
ls -lt reports/
latest_report=$(ls -t reports/audit_report_*.txt | head -n 1)
cat "$latest_report"
```

### Quick log review

```bash
./audit_suite.sh --module 1 /var/log /var/log/syslog
```

### Quick directory review

```bash
./audit_suite.sh --module 2 /var/www /var/log/syslog
```

### Resource check

```bash
./audit_suite.sh --module 3 /var
```

### Process review

```bash
./audit_suite.sh --module 4
```

### Interactive operator workflow

```bash
./audit_suite.sh
```

On the first interactive run, enter the directory and readable log file when asked. The program saves them under `~/.config/incident-audit-suite/config.conf`. Later runs reuse them. Choose `C` to change and save the paths. Then use options `1` through `5` as needed. Choose `A` when a complete report is required.

## Shell concepts used

The project intentionally demonstrates core shell scripting concepts:

- Variables: `$TARGET_DIR`, `$LOG_FILE`, `$1`, `$2`, `$?`
- Local variables: `local variable_name` inside functions
- Arrays: expected filenames in Module 2
- Functions: each module exposes one main function
- `source`: loads module files into the main script
- Arguments: `$0`, `$1`, `$2`, `$#`, and `$@` concepts
- Input: `read -r -p`
- Conditions: `if`, `elif`, `else`, `case`
- File checks: `-f`, `-d`, `-r`, `-w`, `-x`
- String checks: `-n` and `-z`
- Numeric checks: `-gt`, `-le`, and related operators
- Loops: `for` and `while`
- Wildcards: `*`, `*.exe`, and `*.bat`
- Exit status: `$?`
- Redirection: `>`, `>>`, `2>`, and `2>&1`
- Signals: `trap` and `SIGINT`
- Debugging: `set -x` and `bash -x`

## Operational safety

Use the suite only on systems and files you are authorized to inspect. Some system logs require `sudo` to read, but it is better to grant the minimum required access than to run the entire application as root.

The process module is primarily informational. Process termination is never automatic; it requires a process search, a confirmation prompt, and a successful `kill` command.

Review reports before sharing them because logs may contain usernames, IP addresses, paths, or other sensitive operational information.

## Troubleshooting

**Permission denied:**

```bash
chmod +x audit_suite.sh modules/*.sh
```

**The log path is missing or unreadable:** Start the interactive menu and enter a readable log path when prompted, choose `C` to change it later, or provide a custom path on the CLI. You can list readable choices with `find /var/log -maxdepth 1 -type f -readable | head -n 1`.

**A log cannot be read:** Confirm the file exists and that your user has read permission. Use `ls -l /path/to/log` to inspect permissions.

**Reports cannot be written:** Confirm that the project directory is writable with `ls -ld .` and `test -w .`.

**A module is not found:** Run the program from the repository root and confirm that all five files exist under `modules/`.

## Exit codes

- `0`: Successful operation
- `1`: Invalid module selection or input validation failure
- `130`: User interrupted the program with Ctrl+C
