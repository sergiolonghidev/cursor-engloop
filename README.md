# engloop

Loop agentico de engenharia de software para **uso diário no Cursor** —
skills, agents e hooks em arquivos de texto (mesmo espírito Claude Code /
Antigravity). **Não** é um bot Agent SDK deployado.

Você descreve o objetivo. O orquestrador escolhe um playbook, delega para
agents com o modelo certo, passa por gates de **security** e **quality**,
e só então abre (ou revisa) o PR. Entrada: `/engloop`.

```text
/engloop <objetivo>
  → match playbook
  → explorer → implementer
  → security-gate → quality-reviewer
  → record-gate ×2
  → open PR
  → reportar
```

Inspirado em **poteto-mode** e **ponytail**.

---

## How-to (usar hoje)

1. Abra este repo (ou copie `.cursor/` + `AGENTS.md` para outro projeto).
2. No Cursor Agent Chat, escolha **Claude Opus** (high) no parent.
3. Envie:

```text
/engloop add a healthcheck endpoint that returns { ok: true }.
done means curl returns 200 with that JSON. show the curl output.
```

Skills em `.cursor/skills/`, agents em `.cursor/agents/`, hooks em
`.cursor/hooks.json`. Estado dos gates: `.cursor/engloop/state.json`.

### Testar scripts de gate (sem modelo)

```bash
.cursor/skills/engloop/scripts/status.sh --set-playbook feature --set-goal "healthcheck"
.cursor/skills/engloop/scripts/record-gate.sh security pass "smoke clean"
.cursor/skills/engloop/scripts/record-gate.sh quality pass "smoke clean"
.cursor/skills/engloop/scripts/status.sh
```

---

## Layout

```text
.cursor/
  agents/           # explorer, implementer, security-gate, quality-reviewer
  skills/
    engloop/        # /engloop + playbooks/ + scripts/
    ponytail/
    security-gate/
    open-pr/
  hooks.json
  hooks/            # session, risky shell, subagent/stop nudges
  engloop/          # state.json (gitignored)
AGENTS.md           # prompt sempre-on do orquestrador
```

---

## Modelos por papel

| Papel | Onde | Modelo |
| --- | --- | --- |
| Orquestrador | chat parent + `AGENTS.md` | Claude Opus high (recomendado) |
| Explorer | `.cursor/agents/explorer.md` | Composer 2.5 · `readonly` |
| Implementer | `.cursor/agents/implementer.md` | Claude Sonnet medium |
| Security | `.cursor/agents/security-gate.md` | Claude Opus high · `readonly` |
| Quality | `.cursor/agents/quality-reviewer.md` | Gemini Neon · `readonly` |

Regra: **caro em julgamento e security; barato em volume; vendor cruzado no quality.**

---

## Playbooks

| Playbook | Quando |
| --- | --- |
| `investigation` | pergunta read-only |
| `bug-fix` | defeito / regressão |
| `feature` | comportamento novo |
| `refactor` | só estrutura |
| `review` | auditar diff/PR |
| `ship` | abrir PR / merge-ready |

---

## Hooks

| Evento | Hook | Função |
| --- | --- | --- |
| `sessionStart` | `session-start.sh` | injeta contexto engloop |
| `beforeShellExecution` | `risky-shell.sh` | pede confirmação em force-push / `rm -rf` / destroy |
| `subagentStop` | `subagent-stop.sh` | lembra de gravar gate após security/quality |
| `stop` | `engloop-stop.sh` | follow-up se gates ainda abertos |

Veja o painel **Hooks** no Cursor se algo não disparar; scripts precisam ser executáveis.

---

## Copiar para outro repo

```bash
cp -R .cursor AGENTS.md /caminho/do/outro-repo/
# no outro repo: chmod +x .cursor/hooks/*.sh .cursor/skills/engloop/scripts/*.sh
```

---

## Referências

- [poteto-mode](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/SKILL.md)
- [ponytail](https://github.com/dietrichgebert/ponytail)
- [Cursor subagents](https://cursor.com/docs/subagents)
- [Cursor hooks](https://cursor.com/docs/agent/hooks)
