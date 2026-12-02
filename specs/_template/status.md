# Estado da mudança: <ID da história>

| Campo | Valor |
|---|---|
| Origem | Agile Workbench / Agile Studio / outro |
| ID e título | |
| Ambiente (rótulo, sem URL) | |
| Aplicação e versão | |
| Fase atual | 0 Preflight / 1 Intake / 2 Spec / 3 Discovery / 4 Plano / 5 Authoring / 6 Testes / 7 Review / 8 Fim |
| ChangeRequest e branch | |
| Idioma dos artefatos desta feature (spec, plan, checklist, tasks, analyze; perguntado antes do specify) | pendente |
| Decisão de branch (nova ou reutilizar, e qual; obrigatória antes de concluir o clarify) | pendente |
| Validador da spec (nome e papel; obrigatório quando a história mexe em objeto existente) | pendente |
| Tabela de validação da spec (todas as linhas com Decisão?) | pendente |
| Existe hoje? (gate de existência, por regra do plano) | pendente |
| Dados necessários no ambiente (não se aplica / ok / manual: passo com valores exatos) | pendente |
| Checklist (X de Y itens marcados) | pendente |
| Modo de aprovação de escrita (tiered / each) | tiered |

## Aprovações

| Fase | Quem | Data | Observação |
|---|---|---|---|
| Portão 1: Spec + Clarify | | | |
| Portão 2: Plan + Checklist | | | |
| Portão 3: Tasks + Analyze (libera escrita no Pega) | | | |
| 7. Decisão final | | | |

Regras das aprovações: a coluna Quem é o nome de uma pessoa, informado por ela na resposta ao agente (nunca o nome do agente, do modelo ou "auto"); Data é a do dia da resposta e é obrigatória (sem Quem e Data o portão está pendente). Em Observação do portão 3 grave a versão aprovada (número de escritas e data do tasks.md). O agente pede cada aprovação com AskUserQuestion, mostrando o que há para revisar, e só então registra.

## Regras tocadas

| Tipo | Nome | Operação | Teste PegaUnit |
|---|---|---|---|
| | | | |

## Bloqueios e decisões

-
