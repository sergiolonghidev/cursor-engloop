# Configurar GitHub no Cursor para o engloop

Há **três integrações diferentes**. Confundir as três é o que costuma quebrar push, Cloud Agents e o canal do Agent SDK.

| Camada | Para quê | Onde |
| --- | --- | --- |
| **A. Cursor GitHub App** | Cloud Agents clonarem/abrirem PR; Bugbot; grant de repo | [Integrations](https://cursor.com/dashboard/integrations) |
| **B. Secret `GH_TOKEN`** | `gh` / API com permissões extras dentro da VM do Cloud Agent | [Cloud Agents → Secrets](https://cursor.com/dashboard/cloud-agents) |
| **C. Agent SDK `cursorAccount`** | engloop acordar em eventos de PR (review, `/engloop` em comentário) | código + `deploy` / `serve --cursor-events` |

O **plugin GitHub / MCP** no IDE só alimenta tools de leitura (issues, PRs, search). **Não** substitui A nem B para push na VM.

O **`gh auth login` na sua máquina** não autentica o Cloud Agent. São ambientes separados.

---

## A — Instalar o Cursor GitHub App no repo

1. Abra https://cursor.com/dashboard/integrations (aba **Source Control** → GitHub).
2. Clique **Connect** (ou **Manage** se já existir).
3. Faça login no GitHub se pedir.
4. Instale o app **Cursor** escolhendo:
   - **Selected repositories** → marque `sergiolonghidev/cursor-engloop`, **ou**
   - **All repositories** (mais simples em conta pessoal).
5. Confirme em GitHub:  
   https://github.com/settings/installations  
   → app **Cursor** → deve listar `cursor-engloop`.
6. Se o GitHub pedir **aceitar permissões atualizadas** do app, aceite.

Sem o app no repo, Cloud Agents e `RequestAccess` falham com *“not accessible to your owner / cannot be used for workers”* — exatamente o erro que vimos neste agent.

### Conta pessoal vs time GB

- Instalação em **user** `sergiolonghidev`: ok para projetos pessoais.
- Repos **grupoboticario/**: a instalação costuma ser da **org/team**; um admin precisa incluir o repo (ou compartilhar a installation). Conta pessoal sozinha não “puxa” org privada.

---

## B — Secret `GH_TOKEN` (recomendado)

O token que a VM recebe do GitHub App é **mais estreito** que a instalação. Para `gh` com write (comentários, issues, etc.) e para o CLI dentro do agent:

1. Crie um **fine-grained PAT** (não cole no chat):  
   https://github.com/settings/personal-access-tokens/new
2. Resource owner: `sergiolonghidev`.
3. Repository access: só `cursor-engloop` (ou os repos que o agent usar).
4. Permissions mínimas sugeridas:
   - **Contents:** Read and write (git push via API/`gh` se precisar)
   - **Pull requests:** Read and write
   - **Issues:** Read and write (se for usar issues)
   - **Metadata:** Read (obrigatório)
5. Em https://cursor.com/dashboard/cloud-agents → **Secrets**:
   - Name: exatamente `GH_TOKEN` (ou `GITHUB_TOKEN`)
   - Type: **Runtime Secret** (não aparece em logs/commits)
   - Value: o PAT
6. **Abra um Cloud Agent novo** depois de salvar. Secrets não entram em runs já em andamento.

Com `GH_TOKEN` setado, `gh` na VM usa esse token. O `git` nativo do Cloud Agent ainda pode usar o token do App para clone/push **só** em repos onde o App está instalado.

---

## C — engloop (Agent SDK) escutar o GitHub

O canal já está em `bot/channels/github.ts` com `cursorAccount: true`.

### Local

```bash
npx @grok/agent-sdk@0.7.8 login
npx @grok/agent-sdk@0.7.8 serve --dir . --cursor-events \
  --repo sergiolonghidev/cursor-engloop
```

### Deploy

```bash
npx @grok/agent-sdk@0.7.8 deploy --dir . \
  --cursor-events-repo sergiolonghidev/cursor-engloop
```

Repos no mesmo owner (`sergiolonghidev/...`). Para org, todos os `--repo` precisam compartilhar o mesmo owner.

Permissão default do canal: `pr-write` (comentar / review). Para o agent **pushar** pelo canal, use `permissions: "contents-write"` em `githubChannel({ cursorAccount: { ... } })`.

---

## Checklist rápido “está certo?”

| Check | Como validar |
| --- | --- |
| App instalado no repo | GitHub → Settings → Applications → Cursor → `cursor-engloop` |
| Integrations OK | https://cursor.com/dashboard/integrations → GitHub Connected |
| Secret no Cloud Agent | Dashboard → Cloud Agents → Secrets → `GH_TOKEN` |
| Novo agent vê o secret | Em um **novo** run: `test -n "$GH_TOKEN" && echo ok` (não imprima o valor) |
| `gh` autenticado na VM | `gh auth status` → logado via token |
| engloop escuta PR | Abrir um PR de teste no repo com o agent deployed + `--cursor-events-repo` |

---

## O que **não** fazer

- Colar PAT no chat do agent (já vimos o risco).
- Confiar só no “GitHub plugin” do IDE para Cloud Agent push.
- Esperar que `gh auth login` no Mac autentique a VM do Cloud Agent.
- Usar secret com nome tipo `GITHUB_PAT` — o `gh` **não** pega; tem que ser `GH_TOKEN` ou `GITHUB_TOKEN`.
