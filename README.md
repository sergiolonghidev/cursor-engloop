# engloop

Loop agentico de engenharia de software para **Grok Build / Agent SDK**.

**Runtime:** Agent SDK local (`dev`) ou deploy hospedado do agent. **Não usamos Cloud Agents** (VMs por task no Cursor).

Você descreve o objetivo. O orquestrador escolhe um playbook, delega para subagentes com modelos certos para cada papel, passa por gates de **security** e **quality**, e só então abre (ou revisa) o PR. O comando de entrada é `/engloop`.

```text
/engloop <objetivo>
  → match playbook
  → explorer → implementer
  → security-gate → quality-reviewer
  → record_gate ×2
  → open PR / post_pr_review
  → reportar
```

Inspirado em **poteto-mode** (dispatcher + playbooks + orquestrador dono do plano) e **ponytail** (menor mudança completa, sem over-engineering).

---

## Índice

1. [How-to (subir em 5 minutos)](#how-to-subir-em-5-minutos)
2. [Guia de uso](#guia-de-uso)
3. [Design e arquitetura](#design-e-arquitetura)
4. [Agentes, skills e modelos](#agentes-skills-e-modelos)
5. [Por que essas escolhas](#por-que-essas-escolhas)
6. [Gates de segurança e qualidade](#gates-de-segurança-e-qualidade)
7. [GitHub](#github)
8. [Estrutura do repositório](#estrutura-do-repositório)
9. [Caminho para evoluir](#caminho-para-evoluir)
10. [Agradecimentos e referências](#agradecimentos-e-referências)

---

## How-to (subir em 5 minutos)

### Pré-requisitos

- Node.js **22.13+** (nunca Bun no Agent SDK)
- Conta Cursor / Grok Build com acesso a modelos (`agent-sdk login`)
- (Opcional) login Cursor com GitHub para o canal de PRs do Agent SDK
- **Não** é necessário: Cloud Agents, secret `GH_TOKEN` de VM

### Instalar e validar

```bash
git clone https://github.com/sergiolonghidev/cursor-engloop.git
cd cursor-engloop
npm install

npx @grok/agent-sdk@0.7.8 validate --dir .
npx @grok/agent-sdk@0.7.8 info --dir . --json
npx tsc --noEmit -p .
```

### Rodar no playground local

```bash
npx @grok/agent-sdk@0.7.8 login   # se ainda não autenticou
npx @grok/agent-sdk@0.7.8 dev
```

Abra o playground que o CLI imprimir e envie:

```text
/engloop add a healthcheck endpoint that returns { ok: true }. done means curl returns 200 with that JSON. show the curl output.
```

### Testar tools sem turno de modelo

```bash
npx @grok/agent-sdk@0.7.8 tool call record_gate --dir . \
  --input '{"gate":"security","status":"pass","summary":"ok","playbook":"review"}'

npx @grok/agent-sdk@0.7.8 tool call engloop_status --dir . \
  --input '{"playbook":"feature","goal":"healthcheck endpoint"}'
```

### Deploy hospedado (Agent SDK — opcional)

No **seu** terminal (não em Cloud Agent), depois do push:

```bash
npx @grok/agent-sdk@0.7.8 validate --dir .
npx @grok/agent-sdk@0.7.8 deploy --dir . --dry-run
npx @grok/agent-sdk@0.7.8 deploy --dir . \
  --cursor-events-repo sergiolonghidev/cursor-engloop
```

O primeiro deploy imprime um alias token uma vez — guarde-o. Gerencie em [Deployed Agents](https://cursor.com/dashboard/deployed-agents).

---

## Guia de uso

### O que colocar no prompt

Até cinco frases. Cada uma cabe em uma linha:

| Peça | Exemplo |
| --- | --- |
| **Objetivo** | o que está errado ou o que você quer |
| **Done check** | critério pass/fail |
| **Prova** | output de comando, vídeo, número before/after |
| **O que você já sabe** | log, job id, link, sintoma |
| **Constraints** | `repro first`, `don't change any code yet`, `let me review before proceeding` |

Bom:

```text
/engloop the csv export drops its last row since yesterday's deploy.
failing job id is 4812. repro first, then fix.
done means the 60k-row fixture exports every row.
show me the row counts before and after.
```

Evite:

- listar skills na mão (`use /architect then /arena...`) — o playbook já sequencia
- pedir “melhore por uma hora” sem done check
- chutar a causa no primeiro prompt (deixa o agente restatear primeiro)

### Follow-ups curtos

Com o playbook já ativo, isto basta:

```text
continue
```

```text
do it
```

```text
keep going until done
```

Troca de assunto:

```text
/engloop new task. figure out why the cache entry survives logout. don't change any code yet.
```

### Playbooks

| Playbook | Quando |
| --- | --- |
| `investigation` | pergunta read-only |
| `bug-fix` | defeito / regressão |
| `feature` | comportamento novo |
| `refactor` | só estrutura, zero mudança de comportamento |
| `review` | auditar diff/PR (security + quality) |
| `ship` | abrir PR ou levar até merge-ready (não mergeia sem pedido explícito) |

O match vive em `bot/skills/engloop/SKILL.md`. Os passos ficam em `bot/skills/engloop/playbooks/`.

### O que o orquestrador faz vs o que ele não faz

**Faz:** restatar o goal, escolher playbook, preencher todos, briefar subagentes, julgar gates, abrir/revisar PR, reportar.

**Não faz:** escrever o volume do código (isso é do `implementer`), gastar modelo caro em grep em massa (isso é do `explorer`).

---

## Design e arquitetura

### Ideia central

Dois princípios colados:

1. **Poteto / dispatcher** — um orquestrador dono do plano; playbooks curtos; delegação deliberada; verificação no artefato real.
2. **Ponytail / laziness** — menor mudança que resolve por completo; reutilizar o que já existe; nunca cortar validation, security, accessibility nem o que o usuário pediu.

O v1 **não** copia os 22 playbooks do pstack. São **6** rotas que cobrem o dia a dia, com gates explícitos antes do PR.

### Diagrama do fluxo

```mermaid
flowchart TD
  U[Usuário: /engloop goal] --> O[Orquestrador claude-opus-5-5 high]
  O --> M{Match playbook}
  M --> P[Todos = passos do playbook]
  P --> E[explorer composer-2.5]
  E --> I[implementer claude-sonnet-5-5 medium]
  I --> S[security-gate claude-opus-5-5 high]
  S --> RG1[record_gate security]
  RG1 --> Q[quality-reviewer gemini-4-neon]
  Q --> RG2[record_gate quality]
  RG2 --> ST[engloop_status]
  ST -->|readyToOpenPr| PR[open-pr / post_pr_review]
  ST -->|gate fail| I
  PR --> R[Relatório ao usuário]
```

### Camadas

| Camada | Onde | Responsabilidade |
| --- | --- | --- |
| Instruções sempre-on | `bot/instructions.md` | identidade, regras de delegação, autonomia |
| Skills on-demand | `bot/skills/*` | procedimentos longos (só carregam quando precisamos) |
| Subagentes | `bot/subagents/*` | papéis com modelo próprio |
| Tools determinísticas | `bot/tools/*` | gates e estado em `host.kv` (não são “opinião do modelo”) |
| Canal GitHub | `bot/channels/github.ts` | acordar em PR/comentário/CI |
| Evals | `evals/` | smoke e hillclimb futuro |

### Estado e gates

Estado por sessão em `ctx.host.kv` (`engloop:<sessionId>:state`):

- playbook ativo e goal
- `gates.security` / `gates.quality` (`pending` \| `pass` \| `fail`)
- notas curtas de progresso

`readyToOpenPr` só fica `true` quando **os dois** gates estão `pass`. Isso é regra de código + instrução: o modelo não “abre PR e depois vê”.

### Orçamento de contexto / tokens

- Orquestrador recebe **summaries**, não dumps de arquivo.
- Briefs de subagente: goal + paths + success check + “não faça X”.
- Security e quality rodam **só no diff** (ou `pr/diff.patch`), não no repo inteiro.
- Subagente fresco a cada retry (evita contexto contaminado).
- Sem arena/interrogate multi-modelo no v1 (caro e fora do “sem complexidade”).

---

## Agentes, skills e modelos

### Orquestrador (`bot/agent.ts`)

| | |
| --- | --- |
| **Papel** | Tech lead: rota, plano, julgamento, verificação |
| **Modelo** | `claude-opus-5-5` · `reasoning_effort=high` |
| **Fallbacks** | `grok-4.7` (high + fast) → `composer-2.5` |

Opus no root porque routing e brief errados custam mais que tokens. Grok fica como fallback nativo do Agent SDK se o catálogo/capacidade recusar o primário.

### Subagentes

| ID | Modelo | Ferramentas (política) | Função |
| --- | --- | --- | --- |
| `explorer` | `composer-2.5` | read-only (instrução) | mapear código, callers, evidência |
| `implementer` | `claude-sonnet-5-5` medium | edição completa | menor diff no escopo travado |
| `security-gate` | `claude-opus-5-5` high | read-only | issues exploráveis no diff |
| `quality-reviewer` | `gemini-4-neon` | read-only | bugs, testes faltando, corte de peso morto (vendor ≠ implementer) |

> No Agent SDK, subagentes **não** aceitam allowlist `tools` no `defineAgent` (o harness ignora). O modo read-only dos gates/explorer está nas `instructions.md` de cada um.

### Skills

| Skill | Uso |
| --- | --- |
| `engloop` | `/engloop` — router + tabela de match + playbooks |
| `ponytail` | ladder da menor mudança completa |
| `security-gate` | checklist de auditoria de diff |
| `open-pr` | conventional commits + body briefing + precondição dos gates |

### Tools

| Tool | Effect | Função |
| --- | --- | --- |
| `record_gate` | idempotent | grava pass/fail de security ou quality |
| `engloop_status` | read (+ write opcional de meta) | lê estado; expõe `readyToOpenPr` |
| `post_pr_review` | idempotent | posta review consolidado no PR GitHub |

### Canal GitHub

- `cursorAccount: true` — repos vêm de `--repo` / `--cursor-events-repo` no serve/deploy.
- PR aberto/ready → playbook `review` + `pr/diff.patch`.
- Comentário com `/engloop` ou `@engloop` → sobe o loop no thread.
- Check suite `failure` → `ship` leve (diagnosticar, não mergear).

Lista estática opcional: `bot/lib/repos.ts`.

---

## Por que essas escolhas

### Por que um orquestrador + 4 subagentes (e não 22 playbooks)

- Poteto mostra o valor do **dispatcher**, não a obrigação de portar o catálogo inteiro.
- Seis playbooks cobrem 90% do fluxo diário com menos surface para manter.
- Complexidade extra (autopilot overnight, arena, panels multi-vendor) fica no [caminho de evolução](#caminho-para-evoluir).

### Por que rotear modelos por papel

| Decisão | Motivo |
| --- | --- |
| Orquestrador **Opus high** | routing, playbook match e briefs; julgamento errado custa mais que tokens |
| Explorer **composer-2.5** | leitura em massa barata; Gemini Pro seria overkill para mapear paths |
| Implementer **Sonnet medium** | melhor loop de edição com escopo já travado; Opus seria desperdício no volume de write |
| Security **Opus high** no diff | adversário cuidadoso no escopo estreito (diff/PR); barato *porque* não lê o monorepo |
| Quality **Gemini Neon** | segundo vendor vs Sonnet writer — pega cegueira de autor; deslop/bugs locais |
| Fallbacks no root | turno não morre por capacidade/catálogo (`grok` → `composer`) |

Regra: **modelo caro em julgamento e security pontual; modelo barato em volume; vendor cruzado no quality gate.**

### Por que gates em `host.kv` (código) e não só em prosa

Instruções o modelo pode “interpretar”. `record_gate` + `engloop_status.readyToOpenPr` são contratos tipados: o caminho feliz de PR passa por evidência persistida na sessão. Alinha com o budget do Agent SDK — código para side-effect gates; modelo para wording e classificação.

### Por que ponytail dentro do loop

Sem um bias de “menor mudança completa”, agentes incham wrappers, deps e “por via das dúvidas”. Ponytail trava isso *depois* de entender o problema, sem cortar security/validation — o mesmo espírito do [benchmark e da regra do projeto](https://github.com/dietrichgebert/ponytail).

---

## Gates de segurança e qualidade

### Security

Escopo: **só código adicionado/modificado**.

Foco: injection, authz bypass, secret leak, deserialization insegura, SSRF, RCE, path traversal, tokens forjados, rate limit em endpoints sensíveis.

`fail` se houver finding **high**, ou **medium** explorável sem mitigação no mesmo diff.

### Quality (estilo ponytail-review)

- bugs / regressões
- lógica arriscada sem teste
- footguns óbvios de carga
- peso morto para cortar

`fail` em bug de correção ou lógica arriscada sem check. Nit de estilo sozinho não falha o gate.

### Ordem obrigatória antes de PR

1. `security-gate` → `record_gate security`
2. `quality-reviewer` → `record_gate quality`
3. `engloop_status` com `readyToOpenPr: true`
4. skill `open-pr` **ou** `post_pr_review` (sessão de PR)

---

## GitHub

Guia completo (sem Cloud Agents): **[docs/github-setup.md](./docs/github-setup.md)**.

### Serve local com eventos Cursor

```bash
npx @grok/agent-sdk@0.7.8 serve --dir . --cursor-events \
  --repo sergiolonghidev/cursor-engloop
```

### Deploy com watch de repos

```bash
npx @grok/agent-sdk@0.7.8 deploy --dir . \
  --cursor-events-repo sergiolonghidev/cursor-engloop
```

O canal usa `cursorAccount` + sua sessão `agent-sdk login` (sem webhook público no caminho preferido). Não depende de Cloud Agents nem de `GH_TOKEN` de VM.

---

## Estrutura do repositório

```text
cursor-engloop/
├── bot/
│   ├── agent.ts                 # orquestrador + modelo + fallbacks
│   ├── instructions.md          # system prompt sempre-on
│   ├── tools/
│   │   ├── record_gate.ts
│   │   ├── engloop_status.ts
│   │   └── post_pr_review.ts
│   ├── skills/
│   │   ├── engloop/             # /engloop + playbooks/
│   │   ├── ponytail/
│   │   ├── security-gate/
│   │   └── open-pr/
│   ├── subagents/
│   │   ├── explorer/
│   │   ├── implementer/
│   │   ├── security-gate/
│   │   └── quality-reviewer/
│   ├── channels/github.ts
│   ├── hooks/memory.ts
│   └── lib/                     # keys, repos (não descoberto)
├── docs/
│   └── github-setup.md          # GitHub via Agent SDK (sem Cloud Agents)
├── evals/
│   ├── evals.config.ts
│   └── smoke.eval.ts
├── package.json
├── tsconfig.json
└── AGENTS.md                    # loop para coding agents neste repo
```

---

## Caminho para evoluir

Ordem sugerida — cada degrau paga o anterior com eval ou métrica.

### Nível 1 — Endurecer o que já existe

1. Evals por playbook (`feature`, `bug-fix`, `review`) com fixtures de diff.
2. Hillclimb: uma métrica (ex.: % de PRs com ambos gates pass na primeira passagem).
3. Ajustar `bot/lib/repos.ts` / deploy repos para os repositórios reais do time.

### Nível 2 — Mais rigor, ainda enxuto

1. Playbook `perf` (baseline → hipótese → medir → commit se ganhar).
2. Skill `deslop` explícita antes do commit (além do quality-reviewer).
3. Babysit de PR: conflitar, CI flake, threads de review (versão curta do babysit do poteto).
4. Painel de segundo vendor **só** no security-gate (ex.: um runner Gemini/Opus no mesmo diff) quando o finding for contested.

### Nível 3 — Autonomia longa

1. `figure-it-out` / multi-phase com decision log (`show-me-your-work`).
2. Autopilot de fila de PRs (um owner por PR; verify fresco a cada patch).
3. Worktree isolation para fan-out paralelo (sem Cloud Agents).
4. Band de custo/tokens por tarefa (inspiração ponytail band) — medir reuse vs código novo.

### Nível 4 — Plataforma

1. Slack/Teams para kickoff `/engloop` fora do playground.
2. Conexões MCP de domínio (issue tracker, observabilidade) em `bot/mcp-connections/`.
3. OTEL (`OTEL_*`) para latência e uso por subagente.
4. Migrar playbooks extras do pstack **só** quando um eval mostrar dor real — não por colecionismo.

### Anti-padrões ao crescer

- Enumerar skills no prompt do usuário.
- Subir todos os papéis para `xhigh` “porque é importante”.
- Security audit no repo inteiro a cada feature (use `ponytail-audit` / playbook dedicado sob demanda).
- Duplicar lógica de gate em prosa *e* em TypeScript divergente — uma fonte de verdade.

---

## Agradecimentos e referências

Este projeto não inventa o método do zero. Ele compõe e simplifica trabalho aberto excelente:

### Poteto / pstack

- Guia do modo dispatcher: [02-poteto-mode.md](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/02-poteto-mode.md)
- Skill e princípios: [poteto-mode/SKILL.md](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/SKILL.md)
- Playbooks de referência (feature, bug-fix, opening-a-pr, etc.): [pstack/skills/poteto-mode/playbooks](https://github.com/cursor/plugins/tree/main/pstack/skills/poteto-mode/playbooks)
- Revisão agressiva de diff (espírito do security gate): [thermo-nuclear-review](https://www.skills.sh/poteto/plugins/thermo-nuclear-review)

Obrigado a **poteto** e ao ecossistema pstack por mostrar como um único comando (`/poteto-mode`) pode carregar rigor sem o humano escrever a cerimônia.

### Ponytail

- Repositório: [dietrichgebert/ponytail](https://github.com/dietrichgebert/ponytail)
- Skill: [skills/ponytail/SKILL.md](https://github.com/dietrichgebert/ponytail/blob/main/skills/ponytail/SKILL.md)
- Forma compacta: [AGENTS.md](https://github.com/dietrichgebert/ponytail/blob/main/AGENTS.md)

Obrigado a **Dietrich Gebert** pela formulação “lazy senior”: menor mudança completa, ladder de reuso, e a regra de nunca cortar security/validation — mais testes no código arriscado, menos linhas no resto.

### Agent SDK / Grok Build

- Docs: [cursor.com/docs/agent-sdk](https://cursor.com/docs/agent-sdk)
- Layout, subagents, skills e tools: referência do pacote `@grok/agent-sdk`

### Prompt inicial deste projeto

O pedido original pediu explicitamente:

- fluxo agentico bem orquestrado no Grok Build
- base em poteto-mode + ponytail
- gates de security e review de PR
- qualidade de código e uso inteligente de modelos (evitar gasto excessivo de tokens)
- skills + subagentes, automatizado, começando em `/engloop`, sem complexidade desnecessária
- melhor modelo possível no orquestrador

Este repositório é a resposta enxuta a esse brief.

---

## Licença e contribuição

Repositório pessoal de experimentação agentica. Abra issues/PRs com um done check claro — o próprio engloop vai cobrar isso de você.
