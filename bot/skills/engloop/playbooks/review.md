# Review

**Security + quality gates on an existing diff or PR. No drive-by refactors.**

1. Call `engloop_status` with playbook `review` and the PR/goal.
2. Read `pr/diff.patch` when present. Scope is added/modified code only.
3. Delegate `security-gate` on the diff. Call `record_gate` for `security`.
4. Delegate `quality-reviewer` on the diff. Call `record_gate` for `quality`.
5. Call `engloop_status`.
6. On a GitHub PR session, call `post_pr_review` once with both gate outcomes and findings.
7. Do not approve merge when either gate failed. List blockers first.

**Reply:** verdict (CLEAN / FINDINGS), gate statuses, findings with severity.
