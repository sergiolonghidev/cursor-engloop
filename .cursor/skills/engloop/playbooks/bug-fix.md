# Bug fix

**Be scientific. Every shipped line traces to evidence. Smallest justified fix.**

1. Restate the bug and the done check. Run `status.sh` with playbook `bug-fix` and the goal.
2. Reproduce (or synthesize the trigger) yourself. Ask the human only when the surface is unreachable.
3. Delegate `explorer` to binary-search the cause. Rule out hypotheses with evidence.
4. Confirm the surviving mechanism before editing.
5. Delegate `implementer` with root-cause fix scope only. No belt-and-suspenders.
6. Verify: original repro now passes. Paste failing-then-passing evidence when available.
7. Delegate `security-gate` → `record-gate.sh security`. Then `quality-reviewer` → `record-gate.sh quality`.
8. Run `status.sh`. If ready, load `open-pr`.

**Reply:** what was broken, root cause, fix, verification.
