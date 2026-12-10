# Ship

**Plan first. Open a PR or drive merge-ready. Do not merge unless the human asked.**

1. Delegate `planner` with the ship goal.
2. Run `status.sh` with playbook `ship` and the goal.
3. If there is no PR yet: ensure security + quality gates are pass (run `review` steps if missing), then load `open-pr`.
4. If there is a PR: read status, CI, and review threads. Fix only what blocks merge-ready — prefer `patcher` for CI flakes / one-file blockers; `implementer` otherwise.
5. On CI failure: diagnose, smallest fix, re-run gates, push.
6. Judge bot review comments on their merits. Decline noise briefly.
7. Stop at merge-ready unless the human explicitly asked to merge.

**Reply:** PR link, gate statuses, remaining blockers.
