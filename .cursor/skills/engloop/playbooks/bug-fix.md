# Bug fix

**Plan first. Be scientific. Smallest justified fix.**

1. Delegate `planner` with the bug and done check.
2. Restate the bug and the done check. Run `status.sh` with playbook `bug-fix` and the goal.
3. Reproduce (or synthesize the trigger) yourself. Ask the human only when the surface is unreachable.
4. Delegate `explorer` to binary-search the cause. Rule out hypotheses with evidence.
5. Confirm the surviving mechanism before editing.
6. Delegate `patcher` for a one-file root-cause fix, else `implementer`. No belt-and-suspenders. Escalate to `hard-implementer` only if Sol fails verify.
7. Verify: original repro now passes. Paste failing-then-passing evidence when available.
8. Delegate `security-gate` → `record-gate.sh security`. Then `quality-reviewer` → `record-gate.sh quality`.
9. Run `status.sh`. If ready, load `open-pr`.

**Reply:** what was broken, root cause, fix, verification.
