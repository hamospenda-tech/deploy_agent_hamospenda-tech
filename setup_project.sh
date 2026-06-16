#!/bin/bash

# ============================================================
#  setup_project.sh — Student Attendance Tracker Factory
#  Automates workspace creation, config editing, and cleanup
# ============================================================

# ── 3. SIGNAL TRAP (Process Management) ─────────────────────
# Must be declared early so it catches interrupts at any point
cleanup_on_interrupt() {
    echo ""
    echo "[TRAP] SIGINT received! Cleaning up before exit..."

    # Bundle whatever exists into a tar archive
    if [ -d "attendance_tracker_${INPUT}" ]; then
        tar -czf "attendance_tracker_${INPUT}_archive.tar.gz" \
            "attendance_tracker_${INPUT}" 2>/dev/null
        echo "[TRAP] Project bundled → attendance_tracker_${INPUT}_archive.tar.gz"

        # Delete the incomplete directory
        rm -rf "attendance_tracker_${INPUT}"
        echo "[TRAP] Incomplete directory removed. Workspace is clean."
    fi

    echo "[TRAP] Exiting gracefully."
    exit 1
}

trap cleanup_on_interrupt SIGINT

# ── 1. DIRECTORY ARCHITECTURE ───────────────────────────────

# Prompt for the {input} suffix
echo "========================================"
echo "  Student Attendance Tracker — Setup"
echo "========================================"
echo ""
read -p "Enter a project name (used as directory suffix): " INPUT

# Validate: disallow empty input
if [ -z "$INPUT" ]; then
    echo "ERROR: Project name cannot be empty. Exiting."
    exit 1
fi

PROJECT_DIR="attendance_tracker_${INPUT}"

echo ""
echo "[1/4] Creating directory structure..."

# Create parent and sub-directories
mkdir -p "${PROJECT_DIR}/Helpers"
mkdir -p "${PROJECT_DIR}/reports"

# Copy source files into the correct locations
cp attendance_checker.py "${PROJECT_DIR}/attendance_checker.py"
cp assets.csv            "${PROJECT_DIR}/Helpers/assets.csv"
cp config.json           "${PROJECT_DIR}/Helpers/config.json"
cp reports.log           "${PROJECT_DIR}/reports/reports.log"

echo "       ✔ Directory structure created:"
echo "         ${PROJECT_DIR}/"
echo "         ├── attendance_checker.py"
echo "         ├── Helpers/"
echo "         │   ├── assets.csv"
echo "         │   └── config.json"
echo "         └── reports/"
echo "             └── reports.log"

# ── 2. DYNAMIC CONFIGURATION (Stream Editing) ───────────────

echo ""
echo "[2/4] Dynamic Configuration — Attendance Thresholds"
echo "       Current defaults → Warning: 75%  |  Failure: 50%"
echo ""
read -p "       Do you want to update the thresholds? (yes/no): " UPDATE_THRESH

if [[ "$UPDATE_THRESH" == "yes" || "$UPDATE_THRESH" == "y" ]]; then

    # Read new Warning threshold
    read -p "       Enter new WARNING threshold (default 75): " NEW_WARNING
    NEW_WARNING=${NEW_WARNING:-75}   # fall back to 75 if blank

    # Read new Failure threshold
    read -p "       Enter new FAILURE threshold (default 50): " NEW_FAILURE
    NEW_FAILURE=${NEW_FAILURE:-50}   # fall back to 50 if blank

    CONFIG_PATH="${PROJECT_DIR}/Helpers/config.json"

    # Use sed to perform in-place edits on config.json
    sed -i "s/\"warning\": [0-9]*/\"warning\": ${NEW_WARNING}/" "$CONFIG_PATH"
    sed -i "s/\"failure\": [0-9]*/\"failure\": ${NEW_FAILURE}/" "$CONFIG_PATH"

    echo "       ✔ config.json updated → Warning: ${NEW_WARNING}%  |  Failure: ${NEW_FAILURE}%"
else
    echo "       ✔ Keeping default thresholds (Warning: 75%, Failure: 50%)."
fi

# ── 4. ENVIRONMENT VALIDATION (Health Check) ────────────────

echo ""
echo "[3/4] Environment Validation — Health Check..."

# Check whether python3 is installed
if command -v python3 &>/dev/null; then
    PY_VERSION=$(python3 --version 2>&1)
    echo "       ✔ python3 found: ${PY_VERSION}"
else
    echo "       ⚠ WARNING: python3 is NOT installed on this system."
    echo "         The attendance_checker.py script will not run without it."
    echo "         Install it with: sudo apt install python3"
fi

# Verify the directory structure is in place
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

# ── FINAL STATUS ─────────────────────────────────────────────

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

