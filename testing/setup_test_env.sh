#!/bin/bash
# Create realistic sample data for demonstrations and testing.

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_DIR="$SCRIPT_DIR/testing/test_env"
SAMPLE_DIR="$TEST_DIR/sample_files"

mkdir -p "$SAMPLE_DIR" "$SCRIPT_DIR/reports"

cat > "$TEST_DIR/sample_server.log" << 'LOGEOF'
2026-12-14 09:00:01 INFO Server started successfully
2026-12-14 09:02:14 INFO User alice logged in
2026-12-14 09:05:33 ERROR Database connection failed
2026-12-14 09:06:02 WARN unauthorized login attempt from 10.0.0.25
2026-12-14 09:07:18 WARN Unauthorized access attempt from 10.0.0.25
2026-12-14 09:08:44 INFO User bob logged in
2026-12-14 09:10:09 ERROR Failed password validation
2026-12-14 09:11:27 WARN unauthorized login attempt from 10.0.0.25
2026-12-14 09:12:56 INFO Backup completed
2026-12-14 09:13:40 ERROR Database connection failed
2026-12-14 09:15:12 INFO User alice logged out
LOGEOF

cat > "$SAMPLE_DIR/config.conf" << 'CONFEOF'
server_name=demo-server
max_login_attempts=3
CONFEOF

cat > "$SAMPLE_DIR/users_data.csv" << 'CSVEOF'
username,role,status
alice,admin,active
bob,analyst,active
bob,analyst,active
charlie,auditor,inactive
CSVEOF

cat > "$SAMPLE_DIR/README.txt" << 'TXTEOF'
This sample directory is used by the Incident & System Audit Suite.
TXTEOF

cat > "$SAMPLE_DIR/suspicious_tool.exe" << 'EXEEOF'
This is a harmless sample file with an executable-looking extension.
EXEEOF

cat > "$SAMPLE_DIR/windows_script.bat" << 'BATEOF'
@echo off
echo Sample batch file
BATEOF

cat > "$SAMPLE_DIR/maintenance.sh" << 'SHEOF'
#!/bin/bash
echo "Sample maintenance script"
SHEOF
chmod +x "$SAMPLE_DIR/maintenance.sh"

rm -f "$SAMPLE_DIR/backup.tar.gz"
echo "Test environment created under: $TEST_DIR"
