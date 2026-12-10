#!/usr/bin/env bash
# Usage: status.sh [--set-playbook NAME] [--set-goal TEXT]
# State is always per workspace: $PWD/.cursor/engloop/state.json
set -euo pipefail
STATE_DIR="${ENGLOOP_STATE_DIR:-$PWD/.cursor/engloop}"
STATE="$STATE_DIR/state.json"
mkdir -p "$STATE_DIR"

PLAYBOOK=""
GOAL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --set-playbook) PLAYBOOK="$2"; shift 2 ;;
    --set-goal) GOAL="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

python3 - "$STATE" "$PLAYBOOK" "$GOAL" <<'PY'
import json, pathlib, sys
path = pathlib.Path(sys.argv[1])
playbook, goal = sys.argv[2], sys.argv[3]
data = {}
if path.exists():
    try:
        data = json.loads(path.read_text())
    except json.JSONDecodeError:
        data = {}

starting = bool(playbook or goal)
prev_playbook = data.get("playbook")
prev_goal = data.get("goal")
changed = (playbook and playbook != prev_playbook) or (goal and goal != prev_goal)

if playbook:
    data["playbook"] = playbook
if goal:
    data["goal"] = goal

gates = data.setdefault("gates", {})
if starting and changed:
    for g in ("security", "quality"):
        gates[g] = {"status": "pending", "summary": ""}
else:
    for g in ("security", "quality"):
        gates.setdefault(g, {"status": "pending", "summary": ""})

sec = gates["security"].get("status", "pending")
qual = gates["quality"].get("status", "pending")
data["readyToOpenPr"] = sec == "pass" and qual == "pass"
path.write_text(json.dumps(data, indent=2) + "\n")
print(json.dumps(data, indent=2))
PY
