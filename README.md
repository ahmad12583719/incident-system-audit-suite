# Incident & System Audit Suite

A modular Bash command-line utility for lightweight Linux system and security auditing. The suite combines log analysis, file-integrity checks, resource monitoring, process inspection, and report generation behind one simple controller.

The project is intentionally implemented with standard Bash and common Linux utilities. It has no external runtime dependencies, database, or framework.

## Features

- Interactive menu and non-interactive CLI modes
- Five focused audit modules
- Shared validation and display helpers in the main controller
- Log pattern detection for errors and unauthorized activity
- Expected-file, suspicious-extension, and permission checks
- Disk and memory monitoring with repeated samples
- CPU process listing and zombie-process detection
- Optional process search with confirmation before termination
- Timestamped report and error-log export
- `SIGINT` handling for a clean Ctrl+C exit
- Bash tracing support through `--debug`
- Safe sample environment for demonstrations and development

## Repository layout

```text
incident-system-audit-suite/
├── audit_suite.sh
├── README.md
├── modules/
│   ├── module_log_analyzer.sh
│   ├── module_file_checker.sh
│   ├── module_resource_monitor.sh
│   ├── module_process_checker.sh
│   └── module_report_exporter.sh
└── testing/
    ├── setup_test_env.sh
    └── test_env/
        ├── sample_server.log
        └── sample_files/
```

The main controller is kept at the repository root. Module implementations are grouped under `modules/`. Safe sample data and its setup script are grouped under `testing/`. The `reports/` directory is deliberately not stored in the repository; it is created automatically when a report is generated.

## Requirements

- Linux: Ubuntu, Kali Linux, or another standard Linux distribution
- Bash 4 or newer
- Standard utilities: `grep`, `awk`, `sed`, `sort`, `uniq`, `wc`, `head`, `tail`, `df`, `free`, `ps`, `pgrep`, and `kill`
- Git for cloning and version control

## Installation

Clone the repository and enter the project directory:

```bash
git clone https://github.com/ahmad12583719/incident-system-audit-suite.git
cd incident-system-audit-suite
```

Make the scripts executable:

```bash
chmod +x audit_suite.sh modules/*.sh testing/setup_test_env.sh
```

Create the safe sample environment:

```bash
./testing/setup_test_env.sh
```

The setup script creates a sample server log and a sample directory containing expected files, a duplicate CSV row, harmless `.exe` and `.bat` examples, and an executable shell script. The expected `backup.tar.gz` file is intentionally absent so the integrity module has a visible finding.

## Usage

### Interactive mode

Start the main controller from the repository root:

```bash
./audit_suite.sh
```

The menu provides these actions:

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

The menu uses the sample directory and sample log by default. Select `C` to provide another directory and log file that you are authorized to inspect.

### Command-line mode

Run the complete workflow:

```bash
./audit_suite.sh --auto
```

Run a single module using the default sample paths:

```bash
./audit_suite.sh --module 1
./audit_suite.sh --module 2
./audit_suite.sh --module 3
./audit_suite.sh --module 4
./audit_suite.sh --module 5
```

Provide custom paths when needed:

```bash
./audit_suite.sh --module 1 /path/to/directory /path/to/log
./audit_suite.sh --module 2 /path/to/directory /path/to/log
./audit_suite.sh --module 5 /path/to/directory /path/to/log
```

The module number selects the operation. Module 1 and Module 5 use the log-file argument; Module 2 and Module 3 use the directory argument. Module 4 inspects the current process table.

### Debug mode

Enable Bash command tracing while using the interactive controller or CLI:

```bash
./audit_suite.sh --debug
./audit_suite.sh --debug --module 1
```

Equivalent direct tracing is also available:

```bash
bash -x ./audit_suite.sh --module 1
```

## Reports

Reports are generated only when Module 5 or the complete audit is run. The exporter creates the `reports/` directory at runtime and writes:

```text
reports/audit_report_YYYYMMDD_HHMMSS.txt
reports/audit_errors_YYYYMMDD_HHMMSS.log
```

The report contains the combined output of the audit modules and a final summary. The error log receives error output separately through shell redirection. Generated reports are ignored by Git and should be reviewed or archived according to the operator's requirements.

## Module responsibilities

### Module 1 — Log analyzer

File: `modules/module_log_analyzer.sh`

Checks that the selected log is a readable file, counts total lines, finds `ERROR` entries, searches for `unauthorized` case-insensitively, and displays recurring log entries.

### Module 2 — File and directory checker

File: `modules/module_file_checker.sh`

Compares an array of expected filenames against a target directory, scans wildcard patterns such as `*.exe` and `*.bat`, identifies executable files, and reports read, write, and execute permissions.

### Module 3 — Resource monitor

File: `modules/module_resource_monitor.sh`

Reads filesystem usage with `df`, parses the percentage with `awk` and `sed`, compares it to an 80 percent threshold, displays memory information with `free -m`, and performs timed samples.

### Module 4 — Process checker

File: `modules/module_process_checker.sh`

Displays the five highest CPU processes, searches for zombie processes using `ps` and `awk`, and optionally searches for a named process with `pgrep`. Termination requires explicit confirmation.

### Module 5 — Report exporter

File: `modules/module_report_exporter.sh`

Runs the audit modules inside a redirected output block, creates timestamped report paths, separates errors, and writes a summary of important findings.

## Development and verification

Run shell syntax checks:

```bash
bash -n audit_suite.sh modules/*.sh testing/setup_test_env.sh
```

Rebuild the sample environment:

```bash
./testing/setup_test_env.sh
```

Run representative checks:

```bash
./audit_suite.sh --module 1
./audit_suite.sh --module 2
./audit_suite.sh --auto
```

The sample data should produce three `ERROR` entries, three unauthorized entries, one missing expected file, suspicious extension findings, and an executable sample script.

## Security and operational notes

Use the suite only on systems, directories, and log files for which you have authorization. The supplied testing environment is safe and self-contained. The process module is read-only unless a process name is provided and the user confirms termination with `y`. Review generated reports for sensitive information before sharing them.

## Exit behavior

- `0`: Successful execution
- `1`: Invalid arguments or an input validation failure
- `130`: User interrupted the program with Ctrl+C

## License

No license has been selected for this academic project yet. Add an appropriate license file before distributing the repository publicly.
