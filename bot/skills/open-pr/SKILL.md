---
description: >
  Open a ready pull request after engloop gates pass. Use at the end of
  feature, bug-fix, refactor, or ship when engloop_status.readyToOpenPr is true.
---

# Open a PR

## Preconditions

1. Call `engloop_status`. Abort if `readyToOpenPr` is false.
2. Working tree is on a feature branch, not the default branch.
3. Diff is rebased into small, ordered commits.

## Title

`type(scope): subject` (conventional commits). Name a real symbol when one
carries the change.

## Body

One-minute briefing under 40 lines. Headings in order, drop empty ones:

- `## Why`
- `## What changed`
- `## Scope`
- `## Tradeoffs` (only rejected alternatives a reviewer would ask about)
- `## Blast Radius`
- `## Verification`

Include gate status: security pass, quality pass.

## Open

Open ready (`draft: false`) via the available PR tool (`gh pr create` or
Origin). Do not start an unbounded babysit unless playbook `ship` is active.
