# Incident & System Audit Suite

A simple, modular Bash application for basic Linux system and security auditing. It is designed as a five-student university project and uses beginner to slightly-above-beginner Bash concepts.

The program has one main file in the repository root, five modules in a separate `modules/` section, and all safe demonstration files in a separate `testing/` section.

## Repository layout

```text
incident-system-audit-suite/
├── audit_suite.sh                 # Main program to run
├── README.md                      # This guide
├── VIVA_GUIDE.md                  # Presentation and viva preparation
├── PROJECT_MANIFEST.txt
├── modules/
│   ├── module_log_analyzer.sh
│   ├── module_file_checker.sh
│   ├── module_resource_monitor.sh
│   ├── module_process_checker.sh
│   └── module_report_exporter.sh
├── testing/
│   ├── setup_test_env.sh          # Creates safe sample data
│   └── test_env/
│       ├── sample_server.log
│       └── sample_files/
└── reports/                       # Generated reports appear here
```

## What the project does

The main script provides a command-line interface. It loads the five module files with `source`, displays a menu, and calls the selected module function.

- **Module 1:** Counts log lines, `ERROR` entries, and unauthorized entries.
- **Module 2:** Checks expected files, suspicious extensions, and permissions.
- **Module 3:** Checks disk usage, memory, and timed resource samples.
- **Module 4:** Shows top CPU processes and checks for zombies.
- **Module 5:** Runs the audit modules and saves a timestamped report and error log.

The program only reads the sample data by default. Process termination is optional and requires a separate confirmation.

## Requirements

- Linux, such as Ubuntu or Kali Linux
- Bash 4 or newer
- Standard utilities: `grep`, `awk`, `sed`, `sort`, `uniq`, `wc`, `head`, `tail`, `df`, `free`, `ps`, `pgrep`, and `kill`
- Git, if cloning this repository

No Python package, database, or external framework is required.

## Installation from GitHub

Clone the repository and enter its directory:

```bash
git clone https://github.com/ahmad12583719/incident-system-audit-suite.git
cd incident-system-audit-suite
```

Make the scripts executable:

```bash
chmod +x audit_suite.sh modules/*.sh testing/setup_test_env.sh
```

Create the safe testing data:

```bash
./testing/setup_test_env.sh
```

The setup script creates:

- `testing/test_env/sample_server.log`
- `testing/test_env/sample_files/config.conf`
- `testing/test_env/sample_files/users_data.csv`
- `testing/test_env/sample_files/README.txt`
- A harmless `.exe` sample
- A harmless `.bat` sample
- An executable sample shell script
- An intentionally missing `backup.tar.gz` file for the integrity demonstration

## Daily use

From the repository root, start the interactive menu:

```bash
./audit_suite.sh
```

The menu options are:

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

### Run one module

Use the menu or run a module directly:

```bash
./audit_suite.sh --module 1
./audit_suite.sh --module 2
./audit_suite.sh --module 3
./audit_suite.sh --module 4
./audit_suite.sh --module 5
```

### Run the complete audit

```bash
./audit_suite.sh --auto
```

This runs the five stages in order and displays progress from `0/5` to `5/5`. A report and error log are saved under `reports/`.

### Use different files or directories

Start the menu and choose `C`, then enter the target directory and log-file path. The paths can point to another test folder or to files you are authorized to audit.

The direct CLI form also accepts paths for some modules:

```bash
./audit_suite.sh --module 2 /path/to/directory /path/to/log
./audit_suite.sh --module 1 /path/to/directory /path/to/log
```

### Debugging

To see each Bash command as it runs:

```bash
./audit_suite.sh --debug
bash -x ./audit_suite.sh --module 1
```

Use this when explaining variable values, functions, `case`, loops, or path problems during development.

## Testing before submission

Run these commands before a demo or submission:

```bash
bash -n audit_suite.sh modules/*.sh testing/setup_test_env.sh
./testing/setup_test_env.sh
./audit_suite.sh --module 1
./audit_suite.sh --module 2
./audit_suite.sh --auto
```

Expected sample findings include three `ERROR` entries, three unauthorized entries, one missing expected file, suspicious `.exe` and `.bat` names, and one executable sample script.

## Reports

Generated files are stored in `reports/`:

```text
reports/audit_report_YYYYMMDD_HHMMSS.txt
reports/audit_errors_YYYYMMDD_HHMMSS.log
```

The report contains the combined output from the modules. The error log stores errors separately using shell redirection.

## Team responsibilities

| Member | File | Main Bash concepts |
|---|---|---|
| 1 | `modules/module_log_analyzer.sh` | `grep`, `wc`, `awk`, `sort`, `uniq` |
| 2 | `modules/module_file_checker.sh` | Arrays, `for`, wildcards, `-f`, `-r`, `-w`, `-x` |
| 3 | `modules/module_resource_monitor.sh` | `df`, `free`, `awk`, `sed`, `while`, `sleep` |
| 4 | `modules/module_process_checker.sh` | `ps`, `awk`, `pgrep`, `kill`, `$?` |
| 5 | `modules/module_report_exporter.sh` | Redirection, timestamps, summaries, report files |

The main integration work is in `audit_suite.sh`: functions, `source`, `case`, menu input, CLI arguments, progress, and `trap` for Ctrl+C.

## Safety notes

Only audit files and directories you are authorized to inspect. The default demonstration uses files under `testing/test_env/`. Module 4 does not terminate a process unless a process name is supplied and the user confirms with `y`.

## Troubleshooting

**Permission denied:** Run `chmod +x audit_suite.sh modules/*.sh testing/setup_test_env.sh`.

**Sample files missing:** Run `./testing/setup_test_env.sh` from the repository root.

**Menu paths are wrong:** Start the program from the repository root, or use option `C` to set paths manually.

**A command is missing:** Install the standard Linux utility named in the error message using your distribution's package manager.

## Viva explanation

A simple explanation is:

> The main script is the controller. It defines shared helper functions, loads five module libraries using `source`, and uses a menu to call one module at a time. Each module performs one focused Linux audit task. This keeps the project easy to test, divide among five students, and explain during a viva.

See [VIVA_GUIDE.md](VIVA_GUIDE.md) for questions, answers, and a live demonstration checklist.
