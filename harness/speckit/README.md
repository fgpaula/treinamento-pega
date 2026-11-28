# GitHub Spec Kit neste harness

O Spec Kit é a **única fonte canônica** de especificação, plano e tarefas (princípio I). Esta camada cuida de como ele convive com o resto do harness.

## O que já está no repositório

Trazido do `brc_pega_sdd` (Spec Kit **1.0.13**, integração **Copilot**, skills ativadas, scripts `sh`):

| Caminho | Conteúdo | Quem mantém |
|---|---|---|
| `.specify/templates/` | Templates de spec, plan, tasks, checklist e constitution | Spec Kit (`specify`) |
| `.specify/scripts/` | Scripts de apoio | Spec Kit |
| `.specify/workflows/` | Registro do fluxo "Full SDD Cycle" | Spec Kit |
| `.specify/integration.json` e `init-options.json` | Estado da instalação | Spec Kit |
| `.specify/memory/constitution.md` | Constitution lida pelo Spec Kit | **gerada** a partir de `harness/constitution.md` |
| `.github/skills/speckit-*` | 10 skills do Spec Kit para Copilot | Spec Kit |

Esses arquivos são gerados e atualizados pelo CLI `specify`; não os edite à mão (exceto a constitution, que vem do harness).

## Raiz correta

Os comandos `speckit-*` e seus scripts resolvem caminhos a partir da raiz do repositório (onde estão `.git`, `.specify/` e `.github/skills/`). Abra o VS Code (ou rode a CLI) **nessa raiz**; em pasta pai ou subpasta, as skills não aparecem e os scripts falham. Em ambientes com várias pastas no workspace (multi-root), a raiz do harness deve ser uma delas.

## Regras de convivência

1. **Constitution:** a fonte é `harness/constitution.md`. O `sync-harness` copia para `.specify/memory/constitution.md`. Se alguém rodar `/speckit-constitution` e alterar o arquivo gerado, a mudança deve ser trazida de volta para `harness/constitution.md` antes do próximo sync.
2. **Sync não toca as skills `speckit-*`:** elas pertencem ao Spec Kit, e o `sync-harness` só gerencia as skills listadas em `harness/skills/`.
3. **`speckit-implement` não escreve regras Pega.** Para regras, a implementação é o authoring via ChangeRequest. O `speckit-implement` fica para repositórios de código (ex.: Constellation).
4. **Fluxo com gates:** a skill `pega-speckit-flow` define a ordem (specify, clarify, plan, checklist, tasks, analyze) e as paradas para revisão humana.
5. **Saídas por mudança** ficam em `specs/<id>/` (spec, plan, tasks e `status.md`).

## Multi-agente

O Spec Kit gera sua própria versão dos comandos para cada assistente. Hoje só a integração **Copilot** está instalada. Para Claude Code e Codex:

- Rodar o `specify` com a integração correspondente e versionar o resultado. Confirme as opções e os diretórios gerados com `specify --help` e na documentação da versão em uso.
- Não copiar os arquivos do Copilot para os outros diretórios à mão: o conteúdo de cada integração pode diferir.

## Atualização

Para atualizar o Spec Kit: atualizar o CLI, reaplicar a integração, revisar o diff e rodar `./scripts/sync-harness.sh --check`. A versão fica registrada em `.specify/integration.json`.

## Pendências

- Verificar se o fluxo "Full SDD Cycle" do registro de workflows precisa parar nos gates deste harness.
- Instalar e testar as integrações de Claude Code e Codex (Parte 2).
- Decidir se `speckit-converge` e `speckit-taskstoissues` fazem parte do fluxo padrão.
