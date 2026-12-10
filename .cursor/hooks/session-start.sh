#!/usr/bin/env bash
# Inject engloop orientation when the skill is installed (user or project).
set -euo pipefail
cat >/dev/null
HOME_SKILL="${HOME}/.cursor/skills/engloop/SKILL.md"
PROJECT_SKILL="$(pwd)/.cursor/skills/engloop/SKILL.md"
if [[ -f "$HOME_SKILL" || -f "$PROJECT_SKILL" ]]; then
  python3 -c 'import json
print(json.dumps({
  "additional_context": (
    "engloop is available as /engloop (user skill ~/.cursor/skills/engloop "
    "and/or project .cursor/skills/engloop). When the user says /engloop or "
    "asks for the engineering loop, load that skill, match a playbook, "
    "delegate to explorer / implementer / security-gate / quality-reviewer, "
    "and record gates via $HOME/.cursor/skills/engloop/scripts/ "
    "(state in the workspace .cursor/engloop/state.json). "
    "Prefer Opus high for the parent orchestrator."
  )
}))'
else
  echo '{}'
fi
