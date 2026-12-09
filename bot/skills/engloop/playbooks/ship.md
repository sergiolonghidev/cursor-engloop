# Ship

**Open a PR or drive an existing PR toward merge-ready. Do not merge unless the human asked.**

1. Call `engloop_status` with playbook `ship` and the goal.
2. If there is no PR yet: ensure security + quality gates are pass (run `review` steps if missing), then load `open-pr`.
3. If there is a PR: read status, CI, and review threads. Fix only what blocks merge-ready.
4. On CI failure: diagnose, smallest fix via `implementer`, re-run gates, push.
5. Judge bot review comments on their merits. Decline noise briefly.
6. Stop at merge-ready unless the human explicitly asked to merge.

**Reply:** PR link, gate statuses, remaining blockers.
