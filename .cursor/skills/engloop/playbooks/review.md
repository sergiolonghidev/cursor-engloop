# Review

**Security + quality gates on an existing diff or PR. No drive-by refactors.**

1. Run `status.sh` with playbook `review` and the PR/goal.
2. Prefer `git diff` against the base branch. Scope is added/modified code only.
3. Delegate `security-gate` on the diff. Run `record-gate.sh security …`.
4. Delegate `quality-reviewer` on the diff. Run `record-gate.sh quality …`.
5. Run `status.sh`.
6. On a GitHub PR, post one consolidated review comment (or `gh pr review`) with both gate outcomes and findings.
7. Do not approve merge when either gate failed. List blockers first.

**Reply:** verdict (CLEAN / FINDINGS), gate statuses, findings with severity.
