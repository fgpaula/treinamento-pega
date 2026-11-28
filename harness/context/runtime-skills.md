# Skills de runtime do Pega MCP (Infinity 26)

**Versão aplicável:** Infinity 26 · plugin `pega-infinity-authoring` 0.0.12-SNAPSHOT
**Fonte:** `list-skills` do Pega MCP, observado em 2026-11-12 (756 skills). Descrições abaixo vêm do catálogo; o conteúdo das skills não foi carregado. Revisar a cada atualização do plugin.

Estas skills vivem **no MCP** (carregadas com `get-skill`), não neste repositório. O harness as **roteia** por fase e não as duplica.

## Composição do catálogo

| Seção | Qtde |
|---|---:|
| Examples | 617 |
| References | 71 |
| Rule Skills | 32 |
| Cross-cutting Skills (inclui 13 `methodology-*`) | 22 |
| Standard Library | 11 |
| Reference Tables | 2 |
| Other | 1 |

## Metodologias (`methodology-*`) e a fase do harness em que entram (proposta)

| Skill | Gatilho segundo o catálogo | Fase |
|---|---|---|
| `methodology-agile-userstory-processor` | Trabalhar com work items e User Stories do backlog | 1 Intake |
| `methodology-explain-application` | Perguntas sobre a aplicação atual (estatísticas, fluxos, case types, data objects) | 3 Discovery |
| `methodology-explore-case-type` | Explorar um case type em níveis do ciclo de vida | 3 Discovery |
| `methodology-case-data-modeling` | Desenhar ou revisar modelo de dados (Case Type vs Data Object) | 3 Discovery / 4 Plano |
| `methodology-retrieve-case-work-history` | Histórico, linha do tempo e trilha de auditoria de um caso | 3 Discovery |
| **`methodology-change-request-workflow`** | **Carregar antes de criar ou alterar qualquer regra; ciclo do ChangeRequest em 4 etapas (intake, authoring, review, conclusão). Existia no plugin 0.0.x (verificado). No plugin 0.2.2, verificado em 2026-11-16, sessão com o plugin infinity-authoring 0.2.2, perfil isolado; ver mcp-limitations.md seção "Plugin público 0.2.2": a skill não existe no catálogo.** | **5 Authoring (obrigatória no 0.0.x)** |
| `methodology-rule-authoring` | Instruções gerais para criar e atualizar regras com as ferramentas de authoring | 4 Plano / 5 Authoring |
| `methodology-assignment-authoring` | Criar ou alterar passos de Assignment em um flow | 5 Authoring |
| `methodology-integration` | Integrações, REST connectors, autenticação, Data Transforms JSON, Data Pages | 4 Plano / 5 Authoring |
| `methodology-dx-api-assignment-action` | Payload de ação de assignment via DX API | 5 Authoring |
| `methodology-application-tests` | Gerar testes de aplicação ponta a ponta (UI e DX API) | 6 Testes |
| `methodology-application-security` | Varredura de segurança de aplicações web e APIs | Segurança |
| `methodology-blueprint-delivered` (+ 6 fases) | Visão geral do Blueprint Delivered | Origem Blueprint |

Outras com relevância direta: `security-app-scan`, `scenario-design` (cenários Cucumber), `authoring-branch-ruleset-not-candidate` (erro "Branch ruleset not candidate" ao criar `Rule-Test-Unit-Case`) e a biblioteca padrão (`library/*`, incluindo `expression-syntax`).

## Regras de uso no harness

- Antes de qualquer escrita de regra: carregar `methodology-change-request-workflow` e `methodology-rule-authoring` com `get-skill`. (Premissa do plugin 0.0.x. No 0.2.2, verificado em 2026-11-16 (ver mcp-limitations.md, seção "Plugin público 0.2.2"): a primeira não existe no catálogo.)
- Preferir as skills de regra (Rule Skills) e os exemplos do catálogo a conhecimento de memória do modelo.
- O catálogo muda com o plugin: não copiar o texto das skills para este repositório sem registrar a versão.

## Pendências

- Ler `methodology-change-request-workflow` e registrar aqui as regras de ID da branch e de escopo das escritas (ver `harness/integrations/registry.yaml`, `changerequest_enforcement`).
- Confirmar quais skills exigem login e quais respondem sem autenticação.
