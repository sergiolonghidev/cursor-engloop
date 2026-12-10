#!/usr/bin/env bash
# Usage: record-gate.sh <security|quality> <pass|fail> [summary...]
# State is always per workspace: $PWD/.cursor/engloop/state.json
set -euo pipefail
STATE_DIR="${ENGLOOP_STATE_DIR:-$PWD/.cursor/engloop}"
STATE="$STATE_DIR/state.json"
GATE="${1:-}"
STATUS="${2:-}"
shift 2 || true
SUMMARY="${*:-}"

if [[ "$GATE" != "security" && "$GATE" != "quality" ]]; then
  echo "usage: record-gate.sh <security|quality> <pass|fail> [summary]" >&2
  exit 2
fi
if [[ "$STATUS" != "pass" && "$STATUS" != "fail" ]]; then
  echo "status must be pass or fail" >&2
  exit 2
fi

mkdir -p "$STATE_DIR"
python3 - "$STATE" "$GATE" "$STATUS" "$SUMMARY" <<'PY'
import json, pathlib, sys
path = pathlib.Path(sys.argv[1])
gate, status, summary = sys.argv[2], sys.argv[3], sys.argv[4]
data = {}
if path.exists():
    try:
        data = json.loads(path.read_text())
    except json.JSONDecodeError:
        data = {}
gates = data.setdefault("gates", {})
for g in ("security", "quality"):
    gates.setdefault(g, {"status": "pending", "summary": ""})
gates[gate] = {"status": status, "summary": summary}
sec = gates["security"].get("status", "pending")
qual = gates["quality"].get("status", "pending")
ready = sec == "pass" and qual == "pass"
data["readyToOpenPr"] = ready
path.write_text(json.dumps(data, indent=2) + "\n")
print(json.dumps({"ok": True, "gate": gate, "status": status, "readyToOpenPr": ready}))
PY
