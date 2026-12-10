# Feature

**Plan first. Then explore, implement, gate, ship.**

1. Delegate `planner` with the goal and constraints. Adopt or adjust its playbook recommendation.
2. Restate the goal and the smallest change that meets it. Run `status.sh` with playbook `feature` and the goal.
3. Delegate `explorer` to trace the affected subsystem and list touch points (callers, tests, fixtures, config).
4. Lock the data shape and success check. Name rejected extras in one line (ponytail).
5. Delegate `implementer` (or `patcher` if one-file; `hard-implementer` only if the plan says hard). Prefer one small unit.
6. Verify on the real surface (tests, repro, or assert). Inconclusive is not a pass. If Sol failed verify and scope is still hard, one `hard-implementer` retry.
7. Delegate `security-gate` on the diff. Run `record-gate.sh security …`.
8. Delegate `quality-reviewer` on the diff. Run `record-gate.sh quality …`.
9. Run `status.sh`. If `readyToOpenPr`, load `open-pr` and open the PR.

**Reply:** what you built, what you skipped, how you verified, PR link if any.
