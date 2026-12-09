# Refactor

**Zero behavior change. Structure only.**

1. Restate the structural goal and the behavior that must stay identical. Run `status.sh` with playbook `refactor` and the goal.
2. Delegate `explorer` to map callers and tests that lock behavior.
3. Delegate `implementer` with explicit "no behavior change" and the target structure.
4. Verify with the existing test suite or a behavior check you already have.
5. `security-gate` → `record-gate.sh security`. `quality-reviewer` → `record-gate.sh quality`.
6. `status.sh` then `open-pr` when ready.

**Reply:** what moved, what stayed the same, verification.
