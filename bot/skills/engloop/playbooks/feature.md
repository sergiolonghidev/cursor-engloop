# Feature

**You own the design. Plan, review, verify. Delegate implementation.**

1. Restate the goal and the smallest change that meets it. Call `engloop_status` with playbook `feature` and the goal.
2. Delegate `explorer` to trace the affected subsystem and list touch points (callers, tests, fixtures, config).
3. Lock the data shape and success check. Name rejected extras in one line (ponytail).
4. Delegate `implementer` with paths, shape, success check, and what not to build. Prefer one small unit.
5. Verify on the real surface (tests, repro, or assert). Inconclusive is not a pass.
6. Delegate `security-gate` on the diff. Call `record_gate` for `security`.
7. Delegate `quality-reviewer` on the diff. Call `record_gate` for `quality`.
8. Call `engloop_status`. If `readyToOpenPr`, load `open-pr` and open the PR.

**Reply:** what you built, what you skipped, how you verified, PR link if any.
