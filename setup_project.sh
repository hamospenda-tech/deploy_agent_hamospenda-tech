#!/bin/bash

# ============================================================
#  setup_project.sh — Student Attendance Tracker Factory
#  All source files are embedded inside this script.
# ============================================================

# ── SIGNAL TRAP ─────────────────────────────────────────────
cleanup_on_interrupt() {
    echo ""
    echo "[TRAP] SIGINT received! Cleaning up before exit..."

    if [ -d "attendance_tracker_${INPUT}" ]; then
        tar -czf "attendance_tracker_${INPUT}_archive.tar.gz" \
            "attendance_tracker_${INPUT}" 2>/dev/null
        echo "[TRAP] Project bundled → attendance_tracker_${INPUT}_archive.tar.gz"
        rm -rf "attendance_tracker_${INPUT}"
        echo "[TRAP] Incomplete directory removed. Workspace is clean."
    fi

    echo "[TRAP] Exiting gracefully."
    exit 1
}

trap cleanup_on_interrupt SIGINT

# ── 1. DIRECTORY ARCHITECTURE ───────────────────────────────

echo "========================================"
echo "  Student Attendance Tracker — Setup"
echo "========================================"
echo ""
read -p "Enter a project name (used as directory suffix): " INPUT

if [ -z "$INPUT" ]; then
    echo "ERROR: Project name cannot be empty. Exiting."
    exit 1
fi

PROJECT_DIR="attendance_tracker_${INPUT}"

echo ""
echo "[1/4] Creating directory structure..."

mkdir -p "${PROJECT_DIR}/Helpers"
mkdir -p "${PROJECT_DIR}/reports"

# ── Generate attendance_checker.py ──────────────────────────
cat > "${PROJECT_DIR}/attendance_checker.py" << 'EOF'
import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    # 1. Load Config
    with open('Helpers/config.json', 'r') as f:
        config = json.load(f)
    
    # 2. Archive old reports.log if it exists
    if os.path.exists('reports/reports.log'):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename('reports/reports.log', f'reports/reports_{timestamp}.log.archive')

    # 3. Process Data
    with open('Helpers/assets.csv', mode='r') as f, open('reports/reports.log', 'w') as log:
        reader = csv.DictReader(f)
        total_sessions = config['total_sessions']
        
        log.write(f"--- Attendance Report Run: {datetime.now()} ---\n")
        
        for row in reader:
            name = row['Names']
            email = row['Email']
            attended = int(row['Attendance Count'])
            
            attendance_pct = (attended / total_sessions) * 100
            
            message = ""
            if attendance_pct < config['thresholds']['failure']:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < config['thresholds']['warning']:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."
            
            if message:
                if config['run_mode'] == "live":
                    log.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

if __name__ == "__main__":
    run_attendance_check()
EOF

# ── Generate assets.csv ──────────────────────────────────────
cat > "${PROJECT_DIR}/Helpers/assets.csv" << 'EOF'
Email,Names,Attendance Count,Absence Count
alice@example.com,Alice Johnson,14,1
bob@example.com,Bob Smith,7,8
charlie@example.com,Charlie Davis,4,11
diana@example.com,Diana Prince,15,0
EOF

# ── Generate config.json ─────────────────────────────────────
cat > "${PROJECT_DIR}/Helpers/config.json" << 'EOF'
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
EOF

# ── Generate reports.log ─────────────────────────────────────
cat > "${PROJECT_DIR}/reports/reports.log" << 'EOF'
--- Attendance Report Run: 2026-02-06 18:10:01.468726 ---
[2026-02-06 18:10:01.469363] ALERT SENT TO bob@example.com: URGENT: Bob Smith, your attendance is 46.7%. You will fail this class.
[2026-02-06 18:10:01.469424] ALERT SENT TO charlie@example.com: URGENT: Charlie Davis, your attendance is 26.7%. You will fail this class.
EOF

echo "       ✔ Directory structure created:"
echo "         ${PROJECT_DIR}/"
echo "         ├── attendance_checker.py"
echo "         ├── Helpers/"
echo "         │   ├── assets.csv"
echo "         │   └── config.json"
echo "         └── reports/"
echo "             └── reports.log"

# ── 2. DYNAMIC CONFIGURATION ────────────────────────────────

echo ""
echo "[2/4] Dynamic Configuration — Attendance Thresholds"
echo "       Current defaults → Warning: 75%  |  Failure: 50%"
echo ""
read -p "       Do you want to update the thresholds? (yes/no): " UPDATE_THRESH

if [[ "$UPDATE_THRESH" == "yes" || "$UPDATE_THRESH" == "y" ]]; then

    read -p "       Enter new WARNING threshold (default 75): " NEW_WARNING
    NEW_WARNING=${NEW_WARNING:-75}

    read -p "       Enter new FAILURE threshold (default 50): " NEW_FAILURE
    NEW_FAILURE=${NEW_FAILURE:-50}

    CONFIG_PATH="${PROJECT_DIR}/Helpers/config.json"

    sed -i "s/\"warning\": [0-9]*/\"warning\": ${NEW_WARNING}/" "$CONFIG_PATH"
    sed -i "s/\"failure\": [0-9]*/\"failure\": ${NEW_FAILURE}/" "$CONFIG_PATH"

    echo "       ✔ config.json updated → Warning: ${NEW_WARNING}%  |  Failure: ${NEW_FAILURE}%"
else
    echo "       ✔ Keeping default thresholds (Warning: 75%, Failure: 50%)."
fi

# ── 3. ENVIRONMENT VALIDATION ────────────────────────────────

echo ""
echo "[3/4] Environment Validation — Health Check..."

if command -v python3 &>/dev/null; then
    PY_VERSION=$(python3 --version 2>&1)
    echo "       ✔ python3 found: ${PY_VERSION}"
else
    echo "       ⚠ WARNING: python3 is NOT installed on this system."
    echo "         Install it with: sudo apt install python3"
fi

# ── 4. STRUCTURE VERIFICATION ────────────────────────────────

echo ""
echo "[4/4] Verifying application directory structure..."

ALL_OK=true
for PATH_CHECK in \
    "${PROJECT_DIR}/attendance_checker.py" \
    "${PROJECT_DIR}/Helpers/assets.csv" \
    "${PROJECT_DIR}/Helpers/config.json" \
    "${PROJECT_DIR}/reports/reports.log"
do
    if [ -f "$PATH_CHECK" ]; then
        echo "       ✔ Found: $PATH_CHECK"
    else
        echo "       ✗ MISSING: $PATH_CHECK"
        ALL_OK=false
    fi
done

echo ""
echo "========================================"
if $ALL_OK; then
    echo "  ✔ Setup COMPLETE — ${PROJECT_DIR} is ready!"
    echo ""
    echo "  To run the tracker:"
    echo "    cd ${PROJECT_DIR}"
    echo "    python3 attendance_checker.py"
else
    echo "  ⚠ Setup finished with WARNINGS — check missing files above."
fi
echo "========================================"
