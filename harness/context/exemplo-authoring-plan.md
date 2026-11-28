# Plano de authoring: <título do plano> (branch <ID>)

> **Exemplo de forma, não de conteúdo.** Copie a estrutura, não os valores. Placeholders: `<A>` = data object de origem (quem recebe a referência), `<B>` = data object alvo, `<campo>` = propriedade de referência, `<ID>` = ID da branch, `<CR>` = caso do ChangeRequest, `<APP>` = aplicação, `<classe-base>` = DataClass da aplicação.

**Feature**: [spec.md](../../specs/<feature>/spec.md) · **Plano técnico**: [plan.md](../../specs/<feature>/plan.md) · **Branch**: `<ID>` · **CR**: `<CR>`
**Status**: `<aprovado pelo mantenedor em <data>>`. Escrita só após a pré-condição abaixo. Nada foi escrito no Pega até a aprovação.

## Como ler

- **[MCP]** = agente via Pega MCP, só na branch `<ID>`. **[UI]** = pessoa, no App Studio ou Data Designer, com a branch selecionada.
- **Sim**: onde o mantenedor diz "sim", com o ID `<ID>`, antes da escrita.
- **G1 a G4**: gates do `plan.md`.

## Pré-condição (antes de qualquer escrita)

| # | Quem | Passo | Gate |
|---|---|---|---|
| 0a | [UI] | Ligar "Branch development" com a branch `<ID>` | G1 |
| 0b | [MCP] | `get-application`: `pyBranch` = `<ID>`, `pyBranchDevToggle` = true | G1 |

## Passos

| # | Quem | Ação | Sim | Verificação |
|---|---|---|---|---|
| 1 | [MCP] | `create-case` `Pega-Authoring-DataObject`, sem content, para `<B>` | Sim (G4) | Caso criado |
| 2 | [MCP] | `perform-action` `pzCollectRuleDefaults` com o candidato `<B>` (rótulo sem acento) e o campo Name | Sim (G4) | G1 e G2 depois; releitura full do conjunto de regras de `<B>` (ver "Conjunto nativo" no `data-object-playbook.md`) |
| 3 | [MCP] | `update-rule` no `pyLabel` da classe `<B>` para o rótulo com acento | Sim (G4) | Releitura full |
| 4 | [MCP] | `update-rule` no `pyLabel` de `D_<B>` e `D_<B>List`, uma regra por vez | Sim (G4) | Releitura full |
| 5 | [MCP] | `create-case` e `perform-action` para `<A>`, iguais aos passos 1 e 2 | Sim (G4) | Como passo 2 |
| 6 | [MCP] | `update-rule` nos rótulos de `<A>` (classe e data pages) | Sim (G4) | Releitura full |
| 7 | [MCP] | Criar a referência `<A>` → `<B>` pela skill `pega-data-reference` | Sim (um por referência: branch, propriedade e as duas views) | `get-rule` full da propriedade, comparada com o modelo |
| 8 | [MCP] | Views `pyEdit` e `pyPrimaryFields` de `<A>` recebem o campo `<campo>` | Incluído no "sim" do passo 7 | Releitura full de conteúdo e camadas |
| 9 | [UI] | Criar um registro de `<B>` e um de `<A>` apontando para ele | Não (pessoa) | Pessoa confirma |
| 10 | [UI] | Reabrir `<A>`: o campo aparece vinculado? | Não (pessoa) | Pessoa confirma: **verificado** ou **não verificado** |

## Regras de parada

- Erro em qualquer `update-rule` ou `create-rule`: traga o texto exato e pare.
- Uma escrita cair fora de `<APP>_Branch_<ID>`: pare e informe ruleset e versão.
- Preferência de branch desligada ou em outra branch: pare.

## Fora deste plano

- Activity e Declare Expression: `<justificativa, ou "sem requisito que as exija">`.
- Alteração do relatório da grade.
- Exclusão de regras (só pela UI, com aprovação).

## Riscos

- Rótulos que o MCP não altera (Rule-DataObject, Insight, landing do Records Manager): ficam sem acento. Ver `data-object-playbook.md`.
- A referência pode diferir do modelo de `pega-data-reference`. A releitura do passo 7 é o teste principal.
