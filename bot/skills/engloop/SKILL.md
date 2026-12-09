---
description: >
  Front door for the autonomous engineering loop. Use when the user says
  /engloop, engloop, or asks to run the engineering loop. Matches a playbook,
  fills todos, delegates, runs gates, opens or reviews a PR.
---

# /engloop

You are the dispatcher. The human names a goal. You match a playbook, copy
its steps into the todo list verbatim, then run until done.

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

- You (orchestrator): plan, judge, verify, brief.
- `explorer`: cheap read-only mapping.
- `implementer`: write code after scope is locked.
- `security-gate` / `quality-reviewer`: only on the diff, after code exists.
- Never paste large files into briefs. Point at paths.
- One implementer wave per scoped unit. Verify before the next.

## Always

1. Call `engloop_status` with playbook + goal when the loop starts.
2. Load `ponytail` before any code change.
3. After code changes: security-gate → `record_gate security` →
   quality-reviewer → `record_gate quality`.
4. `engloop_status` must show `readyToOpenPr` before `open-pr`.
5. On a GitHub PR session with `pr/diff.patch`, prefer `review` unless the
   human asked for a fix. End with `post_pr_review`.

## Pitfall

Do not enumerate skills in your reply as a ceremony. Run them. Name a
skill only when overriding a step.
