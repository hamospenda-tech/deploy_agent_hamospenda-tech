# deploy_agent_hamospenda-tech

A **shell script "Project Factory"** that automates the setup of a Student Attendance Tracker workspace.

---

## Files Included

| File | Purpose |
|---|---|
| `setup_project.sh` | Master setup script (run this) |
| `attendance_checker.py` | Core Python attendance logic |
| `Helpers/assets.csv` | Student attendance data |
| `Helpers/config.json` | Thresholds & run mode config |
| `reports/reports.log` | Output log of alerts sent |

---

## How to Run

### 1. Clone the repository
```bash
git clone https://github.com/hamospenda-tech/deploy_agent_hamospenda-tech.git
cd deploy_agent_hamospenda-tech
```

### 2. Make the script executable
```bash
chmod +x setup_project.sh
```

### 3. Run the setup script
```bash
./setup_project.sh
```

You will be prompted to:
- Enter a **project name** (e.g. `v1`) → creates `attendance_tracker_v1/`
- Choose whether to **update attendance thresholds** (Warning / Failure %)

---

## How to Trigger the Archive Feature (SIGINT / Ctrl+C)

The script has a **Signal Trap** built in. If you press **Ctrl+C** at any point during execution:

1. The trap catches the `SIGINT` signal
2. It **bundles** the incomplete project directory into a `.tar.gz` archive
3. It **deletes** the incomplete directory to keep the workspace clean
4. It exits gracefully

**To test it:**
```bash
./setup_project.sh
# Enter a project name, then press Ctrl+C before it finishes
```

---

## Environment Requirements

- Bash (Linux / macOS / WSL)
- `python3` (for running `attendance_checker.py` after setup)
