# Review

**Plan first. Security + quality on an existing diff or PR. No drive-by refactors.**

1. Delegate `planner` with the PR/goal (expect playbook `review`).
2. Run `status.sh` with playbook `review` and the PR/goal.
3. Prefer `git diff` against the base branch. Scope is added/modified code only.
4. Delegate `security-gate` on the diff. Run `record-gate.sh security …`.
5. Delegate `quality-reviewer` on the diff. Run `record-gate.sh quality …`.
6. Run `status.sh`.
7. On a GitHub PR, post one consolidated review comment (or `gh pr review`) with both gate outcomes and findings.
8. Do not approve merge when either gate failed. List blockers first.

**Reply:** verdict (CLEAN / FINDINGS), gate statuses, findings with severity.
