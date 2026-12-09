#!/usr/bin/env bash
# After engloop gate agents finish, nudge the parent to record the gate.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STATE="$ROOT/.cursor/engloop/state.json"
input="$(cat)"
ENGLOOP_SUBAGENT_INPUT="$input" ENGLOOP_STATE="$STATE" python3 - <<'PY'
import json, os

raw = os.environ.get("ENGLOOP_SUBAGENT_INPUT") or ""
state_path = os.environ.get("ENGLOOP_STATE") or ""
try:
    data = json.loads(raw) if raw.strip() else {}
except json.JSONDecodeError:
    data = {}

status = data.get("status") or ""
name = (
    data.get("subagent_type")
    or data.get("subagent_name")
    or data.get("agent")
    or data.get("name")
    or ""
).lower().strip()

if status and status != "completed":
    print("{}")
    raise SystemExit(0)

# Only nudge during an active engloop run.
active = False
if state_path and os.path.exists(state_path):
    try:
        state = json.loads(open(state_path).read())
        active = bool(state.get("playbook"))
    except Exception:
        active = False
if not active:
    print("{}")
    raise SystemExit(0)

follow = None
if name in ("security-gate",):
    follow = (
        "Security-gate subagent finished. Run "
        ".cursor/skills/engloop/scripts/record-gate.sh security pass|fail \"<one-line summary>\" "
        "from its verdict, then continue the playbook."
    )
elif name in ("quality-reviewer",):
    follow = (
        "Quality-reviewer subagent finished. Run "
        ".cursor/skills/engloop/scripts/record-gate.sh quality pass|fail \"<one-line summary>\" "
        "from its verdict, then continue the playbook."
    )
elif name in ("implementer",):
    follow = (
        "Implementer finished. Spot-check the diff, verify the success check, "
        "then run security-gate and quality-reviewer before any PR."
    )
print(json.dumps({"followup_message": follow} if follow else {}))
PY
