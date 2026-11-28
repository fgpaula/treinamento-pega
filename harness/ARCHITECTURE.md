# Arquitetura do Harness

## Visão em camadas

```
Instruções e constitution        (AGENTS.md, harness/constitution.md)
Spec Kit (spec, plan, tasks)     (.specify/, speckit-*; ver harness/speckit/README.md)
Contexto Pega / Infinity 26      (harness/context, harness/apps)
Agentes por papel                (harness/agents)
Skills (procedimentos)           (harness/skills)
Integrações e permissões         (harness/integrations)
Gates, estado e evals            (harness/gates, specs/<id>/status.md, harness/evals)
Adaptadores gerados              (.github, .claude, .agents)
```

## Fonte única e adaptadores

Cada peça nasce em `harness/` e é copiada para os diretórios de cada ferramenta por `scripts/sync-harness.sh`. O CI executa `--check` e falha se houver diferença.

| Peça | Fonte | GitHub Copilot | Claude Code | Codex |
|---|---|---|---|---|
| Instruções | `AGENTS.md` | `AGENTS.md` e `.github/copilot-instructions.md` (gerado) | `CLAUDE.md` importa `AGENTS.md` | `AGENTS.md` |
| Skills | `harness/skills/` | `.github/skills/` | `.claude/skills/` | `.agents/skills/` |
| Agentes | `harness/agents/` | `.github/agents/*.agent.md` (Parte 2) | `.claude/agents/*.md` (Parte 2) | como skills de papel (Parte 2) |
| MCP | `harness/integrations/registry.yaml` | `.vscode/mcp.json` (Parte 2) | `.mcp.json` (Parte 2) | `config.toml` (Parte 2) |

Os locais e formatos de agentes, hooks e MCP de cada ferramenta mudam com frequência e devem ser confirmados na documentação atual antes de implementar a Parte 2.

## Spec Kit

O Spec Kit (1.0.13, integração Copilot) já está instalado em `.specify/` e `.github/skills/speckit-*`, trazido do `brc_pega_sdd`. Ele é gerenciado pelo CLI `specify`, e o `sync-harness` não toca nas suas skills. A única peça que o harness controla é a constitution: `harness/constitution.md` é copiada para `.specify/memory/constitution.md`. A skill `pega-speckit-flow` define a ordem dos comandos e as paradas de revisão. `speckit-implement` não escreve regras Pega; isso é o authoring via ChangeRequest. Detalhes e pendências para Claude Code e Codex em [`speckit/README.md`](speckit/README.md).

## Prioridade do Copilot

Copilot é o alvo principal. O que só existir em outra ferramenta é marcado como extra opcional e não entra no núcleo.

## Enforcement em camadas

Hooks e permissões diferem entre ferramentas. Por isso, ordem de confiança:

1. **Pega:** credencial e perfil de MCP com o menor privilégio; escrita só via ChangeRequest.
2. **Git e CI:** proteção de branch, revisão obrigatória, checagens no PR e `sync-harness --check`.
3. **Instruções e constitution:** orientam o modelo, sem garantia.
4. **Hooks nativos:** reforço por ferramenta, nunca a única barreira.

Opção futura: um proxy de MCP próprio que aplica a política de aprovação antes de repassar chamadas de escrita ao Pega, servindo às três ferramentas.

## Fluxo e papéis

```
Intake → Spec → Discovery → Plano de authoring ──(aprovação)──▶ Authoring → Testes → Review pack ──(humano)──▶ fim
```

| Papel | Escreve no Pega? | Skills principais |
|---|---|---|
| pega-orchestrator | não | pega-preflight, pega-setup-guiado, roteamento |
| pega-intake | não | pega-intake-workbench, pega-intake-agile-studio |
| pega-spec-author | não | speckit-*, pega-spec-to-authoring-plan |
| pega-discovery | não | pega-discovery |
| pega-author | sim, só na branch ChangeRequest e após aprovação | pega-changerequest-authoring |
| pega-tester | via PegaUnit na branch | pega-unittest-authoring |
| pega-reviewer | não | pega-changerequest-review-pack |
| pega-security | não | pega-security-requirements |
| pega-constellation | só em repositório de código | pega-constellation-component |

O revisor é independente do autor e não tem ferramentas de escrita.

## Estado por mudança

`specs/<id>/status.md` registra fase, aprovações, ChangeRequest, regras tocadas e testes. Permite retomar entre sessões e serve de trilha de auditoria.

## Versão da plataforma

Todo documento em `harness/context/` declara a versão do Infinity à qual se aplica. Conteúdo de outra versão fica marcado como tal.
