# Refactor

**Plan first. Zero behavior change. Structure only.**

1. Delegate `planner` with the structural goal and the behavior that must stay identical.
2. Restate goal + invariant behavior. Run `status.sh` with playbook `refactor` and the goal.
3. Delegate `explorer` to map callers and tests that lock behavior.
4. Delegate `implementer` with explicit "no behavior change" and the target structure (`hard-implementer` only if Sol fails).
5. Verify with the existing test suite or a behavior check you already have.
6. `security-gate` → `record-gate.sh security`. `quality-reviewer` → `record-gate.sh quality`.
7. `status.sh` then `open-pr` when ready.

**Reply:** what moved, what stayed the same, verification.
