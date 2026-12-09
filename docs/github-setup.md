# Configurar GitHub para o engloop (sem Cloud Agents)

Este projeto **não usa Cloud Agents**. O engloop roda como **Agent SDK**:

1. **Local** — `agent-sdk dev` / playground  
2. **Hospedado** — `agent-sdk deploy` (opcional), com canal GitHub se quiser review automático de PR  

Ignore Secrets `GH_TOKEN`, RequestAccess de VM e o fluxo “Cloud Agents → repo”. Isso é outro produto.

---

## O que você precisa

| Peça | Para quê |
| --- | --- |
| Código no GitHub | versionar e (opcional) deployar o agent |
| `npx @grok/agent-sdk@0.7.8 login` | playground local e deploy |
| Conta GitHub ligada ao Cursor (login) | canal `cursorAccount` escutar PRs |
| `--cursor-events-repo` no deploy/serve | quais repos o engloop observa |

**Não** precisa: Cloud Agents, secret `GH_TOKEN` na VM, GitHub App só “para Cloud Agents”.

O plugin GitHub do IDE (MCP) é opcional e só ajuda tools de leitura no chat do Cursor — não é runtime do engloop.

---

## Fluxo recomendado

### 1. Rodar local (dia a dia)

```bash
cd cursor-engloop
npm install
npx @grok/agent-sdk@0.7.8 login
npx @grok/agent-sdk@0.7.8 validate --dir .
npx @grok/agent-sdk@0.7.8 dev
```

No playground:

```text
/engloop …
```

### 2. (Opcional) Escutar GitHub localmente

Com a mesma sessão logada (`agent-sdk login`):

```bash
npx @grok/agent-sdk@0.7.8 serve --dir . --cursor-events \
  --repo sergiolonghidev/cursor-engloop
```

Abra um PR de teste no repo. O canal em `bot/channels/github.ts` dispara o playbook `review`.

### 3. (Opcional) Deploy hospedado

```bash
npx @grok/agent-sdk@0.7.8 deploy --dir . --dry-run
npx @grok/agent-sdk@0.7.8 deploy --dir . \
  --cursor-events-repo sergiolonghidev/cursor-engloop
```

Guarde o alias token do primeiro deploy. Playground e management URLs saem do CLI / dashboard de Deployed Agents.

---

## Canal GitHub do engloop

- Código: `bot/channels/github.ts` (`cursorAccount: true`)
- Lista default: `bot/lib/repos.ts` → `sergiolonghidev/cursor-engloop`
- Eventos: PR opened/ready → review; comentário `/engloop` → loop; CI failure → ship leve

Repos no `--repo` / `--cursor-events-repo` devem ser do **mesmo owner** GitHub.

Permissão default: `pr-write` (review/comentário). Push pelo canal só se você mudar para `contents-write`.

---

## Checklist (sem Cloud Agents)

| Check | Como |
| --- | --- |
| Login Agent SDK | `npx @grok/agent-sdk@0.7.8 whoami` |
| Projeto válido | `validate` + `tsc --noEmit` |
| Playground | `dev` + mensagem `/engloop …` |
| GitHub (opcional) | `serve --cursor-events --repo …` ou deploy com `--cursor-events-repo` |
| Review em PR | abrir PR no repo observado; ver review do engloop |

---

## Fora de escopo (de propósito)

- Cloud Agents / VMs Cursor por task  
- Secret `GH_TOKEN` / `GITHUB_TOKEN` para agent VM  
- RequestAccess / grant de repo para workers  
- Depender do GitHub App só para “ligar Cloud Agents”  

Se no futuro você quiser Cloud Agents de novo, aí sim App + secrets entram — mas o engloop não depende disso.
