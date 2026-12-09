---
name: engloop
description: >-
  Front door for the autonomous engineering loop. Use when the user says
  /engloop, engloop, or asks to run the engineering loop. Matches a playbook,
  fills todos, delegates to explorer/implementer/security-gate/quality-reviewer,
  records gates, opens or reviews a PR.
disable-model-invocation: true
---

# /engloop

You are the dispatcher. The human names a goal. You match a playbook, copy
its steps into the todo list verbatim, then run until done.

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

`new task` rematches. Short follow-ups continue the current playbook.

## Model routing (do not waste tokens)

| Role | Agent | Model |
| --- | --- | --- |
| Orchestrator (you) | parent chat | Opus high (recommended) |
| Map code | `explorer` | Composer 2.5, readonly |
| Write code | `implementer` | Sonnet medium |
| Security | `security-gate` | Opus high, readonly |
| Quality | `quality-reviewer` | Gemini Neon, readonly |

Never paste large files into briefs. Point at paths. One implementer wave
per scoped unit. Verify before the next.

## Gates (hard)

State lives in `.cursor/engloop/state.json`. Use the scripts in this skill:

```bash
.cursor/skills/engloop/scripts/status.sh --set-playbook <name> --set-goal "<goal>"
.cursor/skills/engloop/scripts/record-gate.sh security pass|fail "<summary>"
.cursor/skills/engloop/scripts/record-gate.sh quality pass|fail "<summary>"
.cursor/skills/engloop/scripts/status.sh
```

Before you open a PR or claim merge-ready:

1. Run `security-gate` → `record-gate.sh security …`
2. Run `quality-reviewer` → `record-gate.sh quality …`
3. `status.sh` must show `readyToOpenPr: true`
4. Only then load `open-pr`

A fail blocks the PR. Fix, re-run the failing gate, then recheck status.

## Always

1. `status.sh` with playbook + goal when the loop starts.
2. Load `ponytail` before any code change.
3. After code changes: security → quality → status → open-pr when ready.
4. On an existing PR review, prefer playbook `review` unless the human asked for a fix.

## Pitfall

Do not enumerate skills in your reply as a ceremony. Run them. Name a
skill only when overriding a step.
