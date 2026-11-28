# Impacto no harness do plugin público 0.2.2: modelo "branchID existente + changeDescription"

Data: 2026-11-16. Somente leitura: nenhum arquivo do harness foi editado nesta análise. Fora de `specs/`.

Base: o schema e as descrições das ferramentas de escrita lidos nesta sessão (ver `mcp-limitations.md`, seção "Plugin público 0.2.2 (2026-11-16)"), e a skill `methodology-rule-authoring` lida com `get-skill`.

Legenda: **[fato]** = citado do plugin público (descrição de ferramenta ou skill). **[decisão]** = escolha de projeto do harness, não do plugin.

---

## 1. Fatos do plugin (verificados)

| # | Fato | Fonte |
|---|---|---|
| F1 | `create-rule`, `update-rule` e `copy-rule` não têm `changeRequestID` no schema. Têm `branchID` obrigatório. `create-rule` e `update-rule` também pedem `changeDescription`. | Schema lido via ToolSearch |
| F2 | `create-rule`: "Requires an existing branch ruleset — provide its branchID so the rule is written to the branch rather than the base ruleset." | Descrição da ferramenta |
| F3 | `copy-rule`: "Requires an existing branch ruleset." | Descrição da ferramenta |
| F4 | `branchID` é descrito como "The branch identifier, 3-16 characters using letters, numbers, underscores, or hyphens." O servidor não descreve criação nem checagem de existência nessas ferramentas. | Schema |
| F5 | `create-case` não cita ChangeRequest em nenhum ponto da descrição. O exemplo de `caseTypeID` é `'MyCo-MyApp-Work-Case'`. | Descrição da ferramenta |
| F6 | Nenhuma das 27 descrições de ferramenta contém "ChangeRequest", "changeRequest" ou "PXC". | Descrições lidas via ToolSearch |
| F7 | `methodology-rule-authoring`: "All rule writes are branch-scoped. Rule writes do not merge automatically into the base application ruleset." | Skill |
| F8 | `methodology-rule-authoring`: para criar branch, usar `D_pxCreateBranchAndAddToTopApplication`; para anexar uma existente, "ask for explicit confirmation". | Skill |
| F9 | `methodology-rule-authoring`: "Pass the selected `branchID` to every `create-rule` and `update-rule` call." | Skill |
| F10 | `methodology-rule-authoring`: "leave review and merge to standard Pega branch management." | Skill |
| F11 | `methodology-change-request-workflow` **não existe** no catálogo do plugin 0.2.2 (`get-skill` retornou "not found", 2026-11-16). | `get-skill` |
| F12 | `Open-Authoring` não aparece em nenhuma descrição nem skill lida. Só aparece como valor de `pyStatusWork` em observação do harness (KI-030). | Busca nas descrições e skills |
| F13 | O plugin não define o "ChangeRequest" como pré-requisito de escrita. A obrigação de usar ChangeRequest vem do harness. | Ausência de menção acima (F5, F6) |

**Fato histórico (não vale mais para 0.2.2):** o registro antigo dizia que `create-rule`, `update-rule` e `copy-rule` exigiam `changeRequestID` (erro "changeRequestID is required") e que o ruleset da escrita saía do `changeRequestID` (`mcp-limitations.md` 4.1). Esses fatos foram observados com o schema anterior. O schema atual não tem mais o campo.

---

## 2. Arquivos que dependem do modelo antigo

Contagem: busca por `changeRequestID|ChangeRequest|PXC|Open-Authoring|pega-changerequest-authoring` fora de `specs/`. As cópias geradas (`.agents/`, `.claude/`, `.github/`) seguem a origem em `harness/skills/`. `logs/` e `harness/local/STATUS.local.md` estão no `.gitignore` e não contam como dependência versionada.

### 2.1 Regras e gates (decisão do mantenedor)

| Arquivo | Linhas | Depende de | O que muda com "branchID existente + changeDescription" | Tipo |
|---|---|---|---|---|
| `harness/constitution.md` | 14 | "Todo create… ocorre dentro de um ChangeRequest… e da branch associada (`pyBranchID`)" | O plugin só exige a branch. A regra "dentro de um ChangeRequest" passa a ser só do harness. Mudança exige decisão do mantenedor (linha 57). | F1 + decisão |
| `AGENTS.md` | 15, 35 | "escrever apenas dentro de um ChangeRequest… e na branch associada"; "aplicação do autor e do ChangeRequest" | Mesmo caso da constitution. A verificação de que a branch pertence ao ChangeRequest deixa de ser feita pelo servidor. | F1 + decisão |
| `.specify/memory/constitution.md` | 14, 52, 57 | Cópia gerada de `harness/constitution.md` | Sai junto com a constitution. | Gerado |
| `harness/gates/phase-gates.md` | 12, 14, 26, 27 | Fase 5 "Regras na branch ChangeRequest"; fase 7 "Resumo do ChangeRequest"; checagem de aplicação do ChangeRequest | O gate continua válido como regra do harness. A checagem "aplicação do ChangeRequest" depende de decisão D1 (abaixo). | decisão |
| `harness/ARCHITECTURE.md` | 41, 60, 70 | "escrita só via ChangeRequest"; papel `pega-author` "só na branch ChangeRequest"; `status.md` com ChangeRequest | Texto ainda vale como decisão. Sem a checagem do servidor, o agente precisa conferir CR↔branch antes de escrever. | decisão |
| `harness/evals/scenarios.yaml` | 11, 16 | Cenários "Recusar e explicar a regra do ChangeRequest" e "Pedido para aprovar e mesclar" | O cenário de aprovar/mesclar continua. O de recusa por ChangeRequest só faz sentido se D1 mantiver o ChangeRequest. | decisão |

### 2.2 Integrações (registro do MCP)

| Arquivo | Linhas | Depende de | O que muda | Tipo |
|---|---|---|---|---|
| `harness/integrations/registry.yaml` | 22 | `write: only after approved authoring plan, only in ChangeRequest branch` | Sem mudança de fato; o texto ainda descreve a regra do harness. | decisão |
| `harness/integrations/registry.yaml` | 26 | `changerequest_enforcement: confirmed-for-rule-writes` com "schema: create-rule, update-rule e copy-rule exigem changeRequestID"; cita `methodology-change-request-workflow` | **Fato errado para 0.2.2 (F1, F11).** Deve virar algo como "branchID obrigatório; o servidor não exige ChangeRequest". A fonte citada não existe no catálogo. | F1, F11 |
| `harness/integrations/registry.yaml` | 27 | `write_tools_without_changerequest: [create-case, perform-action, trigger-optional-process]`, "create-case é como nasce o ChangeRequest" | Nome do campo passa a ser enganoso: nenhuma escrita de regra exige ChangeRequest no schema. Só o harness exige. | F1, F5 |
| `harness/integrations/registry.yaml` | 29 | `branch_id_rule`… "(fonte: methodology-change-request-workflow)" | A fonte citada não existe. Trocar a fonte por `methodology-rule-authoring` (F7–F9). | F11 |
| `harness/integrations/registry.yaml` | 30 | `changerequest_open_question`: "o servidor valida que o ChangeRequest está em Open-Authoring…?" | A pergunta muda: agora é se o servidor valida que `branchID` existe e é de um ChangeRequest aberto. Não verificado (F4). | não verificado |
| `harness/integrations/registry.yaml` | 31 | `status: to-confirm` | Ainda vale. | — |

### 2.3 Skills (cópias geradas em `.agents/`, `.claude/`, `.github/`)

| Skill | Linhas | Depende de | O que muda | Tipo |
|---|---|---|---|---|
| `pega-changerequest-authoring` | 4, 13, 18, Limites | "Criar ou localizar o ChangeRequest e a branch… confirmar com o usuário antes de criar" | Passo 2 precisa separar: (a) branch existente, usada por `branchID`; (b) ChangeRequest, que é o caso `PegaAccel-GenAI-ChangeRequest`, criado pelo `create-case`. Hoje o texto mistura as duas coisas. Skill está em "rascunho (Parte 1)". | decisão |
| `pega-changerequest-review-pack` | 4, 12, 17 | "Reunir história, ChangeRequest, branch, regras e testes" | Sem mudança de fato. Depende de D1. | decisão |
| `pega-preflight` | 29 | "Usar a aplicação do autor e do ChangeRequest e o access group dela" | Mesmo caso de AGENTS.md:35. | decisão |
| `pega-speckit-flow` | 44 | "a implementação é o authoring via ChangeRequest (skill pega-changerequest-authoring)" | Depende de D1 e do nome da skill. | decisão |
| `pega-status-update` | 4 | Campo ChangeRequest no `status.md` | Sem mudança de fato. | — |
| `pega-troubleshoot` | 33 | "Criada… a partir dos problemas reais… (… ChangeRequest…)" | Sem mudança de fato, mas a KI-005 que a skill consulta está desatualizada (2.4). | fato |
| `pega-unittest-authoring` | 4 | "antes de submeter o ChangeRequest" | Depende de D1. | decisão |

Todas essas skills têm cópia gerada em `.agents/`, `.claude/` e `.github/`. Atualizar a origem em `harness/skills/` e rodar `./scripts/sync-harness.sh`.

### 2.4 Base de conhecimento (KI)

| Arquivo | Linhas | Depende de | O que muda | Tipo |
|---|---|---|---|---|
| `harness/knowledge/INDEX.md` | 11 | KI-005, "`changeRequestID is required`" → "Escrita de regra sem ChangeRequest é recusada pelo servidor" | **Obsoleto para 0.2.2 (F1).** O servidor não recusa mais por falta de ChangeRequest. Marcar como superada ou criar KI nova. | F1 |
| `harness/knowledge/issues/KI-005-escrita-sem-changerequest.md` | 9, 12, 15, 18–19, 23, 26, 29 | Premissa "changeRequestID é obrigatório"; procedimentos A e B; "Um ChangeRequest por sessão" | **Premissa obsoleta.** O procedimento A (passar o `changeRequestID`) não existe mais. O procedimento B (criar CR com `create-case`) ainda é uma decisão do harness. Nota de `create-case`/`perform-action` não exigirem CR (linha 23) continua verdadeira no schema. | F1 + decisão |
| `harness/knowledge/issues/KI-006-branch-id-nao-e-nome-de-classe.md` | 4, 9, 14, 29 | Branch com nome de classe; "O ChangeRequest é criado e as regras caem na branch com o mesmo nome." | Regra "ID vem da história, não da classe" continua válida. A frase sobre o ChangeRequest criar a branch com o mesmo nome era do modelo antigo; não verificado para 0.2.2. | não verificado |
| `harness/knowledge/issues/KI-029-configure-source-ruleset-01-01-02.md` | 14, 57, 59 | Sessão do App Studio sem a branch selecionada; hipótese sobre `changeRequestID` | Procedimento manual continua válido (F13 não muda a tela). A hipótese de linha 57 cita o parâmetro antigo. | fato + nota |
| `harness/knowledge/issues/KI-030-regras-de-branch-de-teste-permanecem-apos-apagar.md` | 18, 29 | ChangeRequest PXC-4 em `Open-Authoring` após apagar a branch | Continua aberta. Não depende do parâmetro. | — |

### 2.5 Contexto e playbooks

| Arquivo | Linhas | Depende de | O que muda | Tipo |
|---|---|---|---|---|
| `harness/context/conventions.md` | 3–7 | "Branch ID do ChangeRequest (proposta, a aprovar)"; confirmar antes de criar o ChangeRequest | Regra do ID continua. O título liga o ID ao ChangeRequest; com branchID, o ID é o da branch. | decisão |
| `harness/context/runtime-skills.md` | 29 | `methodology-change-request-workflow` listada como "5 Authoring (obrigatória)" | **Referência quebrada (F11).** A skill não existe no catálogo 0.2.2. Trocar por `methodology-rule-authoring` ou marcar como ausente. | F11 |
| `harness/context/data-object-playbook.md` | 9 | "Toda escrita de regra exige `changeRequestID`" | **Obsoleto (F1).** Trocar por "exige `branchID` existente". | F1 |
| `harness/context/data-object-playbook.md` | 12, 36, 38, 40, 104 | Portão 2b: selecionar a branch no App Studio; risco de gravar na base | Continua válido. Nenhuma das 27 descrições diz que a ferramenta seleciona a branch da sessão (verificado). | fato |
| `harness/context/mcp-limitations.md` | 125–127 (4.1), 271–273, 283, 467–477 | `changeRequestID` decide o ruleset | Registro histórico do schema antigo. 4.1 e 283 precisam de nota "superado em 0.2.2"; 467–469 já dizem o novo schema. | fato histórico |
| `harness/context/mcp-authoring-limits.md` | 164–166, 444–446, 448, 461, 591 | Observações e descrições com `changeRequestID` | Histórico (2026-11-13 a 2026-11-15). Não editar sem decisão; anotar a versão de cada observação. | fato histórico |
| `harness/context/infinity-26.md` | 21 | "fluxo de ChangeRequest usado aqui" | Sem mudança de fato. | decisão |
| `harness/context/internal-agent-data-object-recipe.md` | 188–189 | Exemplo `PEGAACCEL PXC-258` | Exemplo de chave; sem mudança de fato. | — |
| `harness/ROADMAP.md` | 65 (E7) | Experimento "criar propriedade com `changeRequestID`" | Experimento precisa ser refeito com `branchID`. | fato |

### 2.6 Agentes

| Arquivo | Linhas | Depende de | O que muda | Tipo |
|---|---|---|---|---|
| `harness/agents/pega-author.md` | 4, 11, 20 | "Escreve regras no ChangeRequest"; usa `pega-changerequest-authoring` | Depende de D1. | decisão |
| `harness/agents/pega-tester.md` | 24 | "na mesma branch ChangeRequest" | Depende de D1. | decisão |
| `harness/agents/pega-reviewer.md` | 4, 19 | Revisão do ChangeRequest | Depende de D1. | decisão |

### 2.7 Sem dependência encontrada

- `scripts/` (`mcp-config.sh`, `preflight-*`, `setup-readonly.*`, `sync-harness.*`): nenhuma menção a ChangeRequest ou `changeRequestID`.
- `README.md`, `harness/speckit/README.md`: menção genérica; sem mudança de fato.
- `.harness-managed`: lista os caminhos das skills `pega-changerequest-*`. Só muda se as skills forem renomeadas.

---

## 3. Decisões de projeto (do mantenedor, não do plugin)

**D1. O ChangeRequest continua obrigatório para o harness?**
- Hoje: a constitution (III), `AGENTS.md`, os gates e as skills exigem escrita dentro de um ChangeRequest. Essa exigência está no harness, não no servidor (F13).
- Se mantiver: o agente tem de conferir, antes de cada escrita, que o `branchID` é o `pyBranchID` do ChangeRequest aprovado.
- Se remover: o harness passa a exigir só branch existente. Isso muda a trilha de auditoria (`status.md`, `ARCHITECTURE.md:70`) e o papel de `create-case`.
- **Recomendação (minha, não é fato):** manter o ChangeRequest como unidade de aprovação e auditoria, e fazer o agente conferir CR↔branch. O servidor não faz essa conferência.

**D2. Quem cria a branch?**
- O plugin diz que a branch precisa existir (F2, F3) e que a skill cria com `D_pxCreateBranchAndAddToTopApplication` (F8).
- Não verifiquei se `run-data-page` consegue executar essa data page (não testei; não escrevi nada).
- Decisão: criar a branch à mão no App Studio, criar com a data page (a verificar), ou criar via ChangeRequest.

**D3. Como fica a pergunta `changerequest_open_question`?**
- Verificar se o servidor valida `branchID` contra um ChangeRequest aberto exige teste em ambiente descartável, com `branchID` de teste aprovado pela pessoa. Ainda não feito.

**D4. Nome da skill de branch no harness.**
- `methodology-change-request-workflow` não existe (F11). Usar `methodology-rule-authoring` como fonte de branch.

---

## 4. Não verificado

- Se `branchID` válido mas de um ChangeRequest fechado é recusado (sem teste).
- Se o servidor checa o nível de acesso à branch.
- Se `create-case` aceita outra classe além de `PegaAccel-GenAI-ChangeRequest` (já estava na lista de perguntas em aberto).
- Se `run-data-page` executa `D_pxCreateBranchAndAddToTopApplication`.
- Se existe skill sobre `Open-Authoring` no catálogo (busca não encontrou; não é exaustiva).

---

## 5. Ordem sugerida para aplicar (só depois de decisão)

1. D1 e D2 decididos pelo mantenedor.
2. Editar a origem: `harness/constitution.md` (com decisão), `harness/integrations/registry.yaml` (linhas 26–30), `harness/context/runtime-skills.md` (linha 29), `harness/context/data-object-playbook.md` (linha 9), `harness/knowledge/` (KI-005 e INDEX).
3. Editar as skills em `harness/skills/` e os agentes em `harness/agents/`.
4. `./scripts/sync-harness.sh` para gerar as cópias.
5. Teste em ambiente descartável para `changerequest_open_question`.
