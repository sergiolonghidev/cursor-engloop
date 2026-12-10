# engloop

Loop agentico de engenharia de software para **uso diário no Cursor** —
skills, agents e hooks em arquivos de texto (mesmo espírito Claude Code /
Antigravity). **Não** é um bot Agent SDK deployado.

Você descreve o objetivo. O **planner** monta o plano, o orquestrador
confirma o playbook, delega com o modelo certo, passa por gates de
**security** e **quality**, e só então abre (ou revisa) o PR. Entrada:
`/engloop`.

```text
/engloop <objetivo>
  → planner (Opus)
  → match playbook
  → explorer (Luna) → implementer (Sol) | patcher (Terra) | hard (Astra)
  → security-gate (Opus) → quality-reviewer (Gemini)
  → record-gate ×2
  → open PR
  → reportar
```

Inspirado em **poteto-mode** e **ponytail**.

---

## How-to (usar hoje)

### Em qualquer chat do Cursor (recomendado)

Instale no **nível de usuário** (já feito se você rodou o setup global):

| O quê | Onde |
| --- | --- |
| Skills (`/engloop`, …) | `~/.cursor/skills/` |
| Agents | `~/.cursor/agents/` |
| Hooks | `~/.cursor/hooks.json` + `~/.cursor/hooks/` |

1. **Reload Window** ou abra um **novo** Agent Chat (skills de usuário não entram em chats já abertos).
2. Digite `/` e escolha **engloop** (ou `/engloop`).
3. Parent model: **Claude Opus** (high).

Estado dos gates continua **por workspace**: `<repo>/.cursor/engloop/state.json`.

### Só neste repo

Skills em `.cursor/skills/`, agents em `.cursor/agents/`, hooks em
`.cursor/hooks.json` — só aparecem com este projeto aberto.

### Testar scripts de gate (sem modelo)

```bash
SCRIPTS="$HOME/.cursor/skills/engloop/scripts"
# ou, só neste repo: SCRIPTS=".cursor/skills/engloop/scripts"
"$SCRIPTS/status.sh" --set-playbook feature --set-goal "healthcheck"
"$SCRIPTS/record-gate.sh" security pass "smoke clean"
"$SCRIPTS/record-gate.sh" quality pass "smoke clean"
"$SCRIPTS/status.sh"
```

---

## Layout

```text
.cursor/
  agents/           # planner, explorer, implementer, patcher,
                    # hard-implementer, security-gate, quality-reviewer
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
| Planner (primeiro) | `.cursor/agents/planner.md` | Claude Opus high · `readonly` |
| Orquestrador | chat parent + `AGENTS.md` | Claude Opus high (recomendado) |
| Explorer | `.cursor/agents/explorer.md` | GPT-6 Luna low · `readonly` |
| Implementer | `.cursor/agents/implementer.md` | GPT-6.1 Sol medium |
| Patcher (estreito) | `.cursor/agents/patcher.md` | GPT-6.1 Terra medium |
| Hard implementer | `.cursor/agents/hard-implementer.md` | GPT-6 Astra medium (só se Sol falhar / plano hard) |
| Security | `.cursor/agents/security-gate.md` | Claude Opus high · `readonly` |
| Quality | `.cursor/agents/quality-reviewer.md` | Gemini Neon · `readonly` |

Regra: **Opus em plano, orquestração e revisão; GPT na execução (Luna → Sol → Terra → Astra só se precisar).**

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
