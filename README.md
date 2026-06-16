Project Name: deploy_agent_hamospenda-tech


Files Included


| `setup_project.sh` | Master setup script (run this) |
| `attendance_checker.py` | Core Python attendance logic |
| `Helpers/assets.csv` | Student attendance data |
| `Helpers/config.json` | Thresholds & run mode config |
| 'reports/reports.log` | Output log of alerts sent |


## How to Run

### 1. Clone the repository

git clone https://github.com/hamospenda-tech/deploy_agent_hamospenda-tech.git
cd deploy_agent_hamospenda-tech


### 2. Run the setup script
./setup_project.sh or bash setup_project.sh

You will be prompted to:
- Enter a **project name** (e.g. `class2`) → creates `attendance_tracker_class2/`
- Choose whether to **update attendance thresholds** (Warning / Failure %)


## How to Trigger the Archive Feature (SIGINT / Ctrl+C)

The script has a **Signal Trap** built in. If you press **Ctrl+C** at any point during execution:

1. The trap catches the `SIGINT` signal
2. It **bundles** the incomplete project directory into a `.tar.gz` archive
3. It **deletes** the incomplete directory to keep the workspace clean
4. It exits gracefully


## Environment Requirements

- Bash (Linux / macOS / WSL)
- `python3` (for running `attendance_checker.py` after setup)
