#!/usr/bin/env bash
# Inject engloop orientation for this workspace.
set -euo pipefail
cat >/dev/null
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
if [[ -f "$ROOT/.cursor/skills/engloop/SKILL.md" ]]; then
  python3 -c 'import json
print(json.dumps({
  "additional_context": (
    "This workspace includes engloop (Cursor skills + agents). "
    "When the user says /engloop or asks for the engineering loop, "
    "load the engloop skill, match a playbook, delegate to "
    "explorer / implementer / security-gate / quality-reviewer, "
    "and record gates via .cursor/skills/engloop/scripts/. "
    "Prefer Opus high for the parent orchestrator. "
    "Treat .cursor/engloop/state.json as session gate state."
  )
}))'
else
  echo '{}'
fi
