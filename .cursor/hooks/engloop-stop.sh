#!/usr/bin/env bash
# If engloop gates are still open after a completed turn, nudge one follow-up.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STATE="$ROOT/.cursor/engloop/state.json"
input="$(cat)"
ENGLOOP_STOP_INPUT="$input" python3 - "$STATE" <<'PY'
import json, os, pathlib, sys

state_path = pathlib.Path(sys.argv[1])
raw = os.environ.get("ENGLOOP_STOP_INPUT") or ""
try:
    event = json.loads(raw) if raw.strip() else {}
except json.JSONDecodeError:
    event = {}

status = event.get("status")
if status and status != "completed":
    print("{}")
    raise SystemExit(0)

if not state_path.exists():
    print("{}")
    raise SystemExit(0)

try:
    state = json.loads(state_path.read_text())
except Exception:
    print("{}")
    raise SystemExit(0)

playbook = state.get("playbook")
if not playbook or playbook == "investigation":
    print("{}")
    raise SystemExit(0)

gates = state.get("gates") or {}
sec = (gates.get("security") or {}).get("status", "pending")
qual = (gates.get("quality") or {}).get("status", "pending")
if sec == "pass" and qual == "pass":
    print("{}")
    raise SystemExit(0)

parts = []
if sec != "pass":
    parts.append(f"security={sec}")
if qual != "pass":
    parts.append(f"quality={qual}")
msg = (
    f"engloop playbook `{playbook}` still has open gates ({', '.join(parts)}). "
    "Finish security-gate / quality-reviewer, record them with "
    ".cursor/skills/engloop/scripts/record-gate.sh, then run status.sh. "
    "Do not claim merge-ready or open a PR until readyToOpenPr is true."
)
print(json.dumps({"followup_message": msg}))
PY
