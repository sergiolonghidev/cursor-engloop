---
name: security-gate
description: >-
  Security gate checklist for a branch diff or PR. Use before opening a PR,
  when recording the security gate, or when the security-gate agent runs.
---

# Security gate

Audit only code that is **added or modified**. Do not report latent issues
in untouched code.

## Focus

Exploitable issues: injection, authz bypass, secret leak, unsafe
deserialization, SSRF, RCE, path traversal, forged tokens, missing rate
limits on sensitive endpoints.

## Method

1. Read the diff (`git diff` against base, or named paths).
2. Trace data from trust boundaries into sinks.
3. Check authz on every new or changed privileged path.
4. Reject secrets, tokens, or credentials in the diff.
5. Confirm validation stays at boundaries.

## Output

For each finding: severity (`high`/`medium`/`low`), file, line if known,
title, impact, fix. Empty list = pass.

The orchestrator records the gate with
`$HOME/.cursor/skills/engloop/scripts/record-gate.sh security pass|fail "<summary>"`.
Fail when any high finding exists, or when medium findings are unmitigated
and exploitable.
