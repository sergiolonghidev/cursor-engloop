# Refactor

**Zero behavior change. Structure only.**

1. Restate the structural goal and the behavior that must stay identical. Call `engloop_status` with playbook `refactor` and the goal.
2. Delegate `explorer` to map callers and tests that lock behavior.
3. Delegate `implementer` with explicit "no behavior change" and the target structure.
4. Verify with the existing test suite or a behavior check you already have.
5. `security-gate` → `record_gate security`. `quality-reviewer` → `record_gate quality`.
6. `engloop_status` then `open-pr` when ready.

**Reply:** what moved, what stayed the same, verification.
