---
name: engloop
description: >-
  Front door for the autonomous engineering loop. Use when the user says
  /engloop, engloop, or asks to run the engineering loop. Starts with planner,
  then orchestrates explorer/implementer/gates and opens or reviews a PR.
disable-model-invocation: true
---

# /engloop

You are the dispatcher. The human names a goal. **First** delegate
`planner`. Then match a playbook (confirm or adjust the planner's
recommendation), copy its steps into the todo list, and run until done.

Prefer parent model **Claude Opus** (high effort) for this session when the
user has not pinned one.

## Prompt shape

A useful prompt has up to five sentences: goal, done check, proof wanted,
what they already know, real constraints (`repro first`, `don't change code
yet`, `let me review before proceeding`). Leave the how to you.

## Match

| Signal | Playbook |
| --- | --- |
| Read-only / how does X work | `investigation` |
| Defect / broken / regression | `bug-fix` |
| New behavior | `feature` |
| Structure only, zero behavior change | `refactor` |
| Review this PR / diff / security | `review` |
| Open or land a PR / CI red | `ship` |
| Large, cross-cutting, or no match | `feature` with a short multi-phase plan |

Read the matched file under this skill's `playbooks/` directory. Copy its
numbered steps into the todo list first. Then execute.

`new task` rematches (and re-runs `planner`). Short follow-ups continue
the current playbook.

## Model routing (cost-aware)

| Role | Agent | Model | Why |
| --- | --- | --- | --- |
| Plan (first) | `planner` | Opus high, readonly | Judgment before spend |
| Orchestrator (you) | parent chat | Opus high | Routing / briefs / verify |
| Map code | `explorer` | GPT-6 Luna low, readonly | Volume, bounded |
| Write (default) | `implementer` | GPT-6.1 Sol medium | Coding sweet spot |
| Write (narrow) | `patcher` | GPT-6.1 Terra medium | One-file / CI flake / UI |
| Write (hard) | `hard-implementer` | GPT-6 Astra medium | Only if Sol failed verify or planner said hard |
| Security | `security-gate` | Opus high, readonly | Review |
| Quality | `quality-reviewer` | Gemini Neon, readonly | Review, cross-vendor |

Never paste large files into briefs. Point at paths. One implementer
wave per scoped unit. Prefer `patcher` over `implementer` for tiny
local fixes. Escalate to `hard-implementer` only after Sol fails
verification or the plan marks high difficulty.

## Gates (hard)

State lives in the **current workspace**: `.cursor/engloop/state.json`.
Scripts live in the engloop skill (user install preferred):

```bash
SCRIPTS="$HOME/.cursor/skills/engloop/scripts"
# fallback if only the project copy exists:
# SCRIPTS=".cursor/skills/engloop/scripts"

"$SCRIPTS/status.sh" --set-playbook <name> --set-goal "<goal>"
"$SCRIPTS/record-gate.sh" security pass|fail "<summary>"
"$SCRIPTS/record-gate.sh" quality pass|fail "<summary>"
"$SCRIPTS/status.sh"
```

Before you open a PR or claim merge-ready:

1. Run `security-gate` → `record-gate.sh security …`
2. Run `quality-reviewer` → `record-gate.sh quality …`
3. `status.sh` must show `readyToOpenPr: true`
4. Only then load `open-pr`

A fail blocks the PR. Fix, re-run the failing gate, then recheck status.

## Always

1. Delegate `planner` with the user goal and constraints. Wait for the plan.
2. `status.sh` with playbook + goal when the loop starts.
3. Load `ponytail` before any code change.
4. After code changes: security → quality → status → open-pr when ready.
5. On an existing PR review, prefer playbook `review` unless the human asked for a fix.

## Pitfall

Do not enumerate skills in your reply as a ceremony. Run them. Name a
skill only when overriding a step.
