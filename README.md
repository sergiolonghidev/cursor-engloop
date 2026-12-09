# engloop

Autonomous software engineering loop for Grok Build / Agent SDK.

Inspired by [poteto-mode](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/02-poteto-mode.md)
(dispatcher + playbooks) and [ponytail](https://github.com/dietrichgebert/ponytail)
(smallest complete change). Starts with `/engloop`, then runs without ceremony.

## Flow

```text
/engloop <goal>
  → match playbook (feature | bug-fix | investigation | refactor | review | ship)
  → explorer (cheap) → implementer (scoped)
  → security-gate → quality-reviewer
  → record_gate ×2 → open PR / post_pr_review
```

## Models

| Role | Model | Why |
| --- | --- | --- |
| Orchestrator | `grok-4.7` high (+ Opus / Composer fallbacks) | Judgment, routing |
| Explorer | `composer-2.5` | Cheap read-only map |
| Implementer | `grok-4.7` medium | Scoped coding |
| Security gate | `grok-4.7` high | Diff-only security |
| Quality reviewer | `grok-4.7` medium | Diff-only quality |

## Local

```bash
npx @grok/agent-sdk@0.7.8 validate --dir .
npx @grok/agent-sdk@0.7.8 info --dir . --json
npx tsc --noEmit -p .
npx @grok/agent-sdk@0.7.8 tool call record_gate --dir . --input '{"gate":"security","status":"pass","summary":"ok"}'
npx @grok/agent-sdk@0.7.8 dev
```

## GitHub

Channel uses `cursorAccount: true`. Pass repos at serve/deploy:

```bash
npx @grok/agent-sdk@0.7.8 serve --dir . --cursor-events --repo owner/name
```

Optional static list: edit `bot/lib/repos.ts`.

## Playground prompt

```text
/engloop add a healthcheck endpoint that returns { ok: true }. done means curl returns 200 with that JSON. show the curl output.
```
