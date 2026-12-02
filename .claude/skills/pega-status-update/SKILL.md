---
name: pega-status-update
description: >-
  Atualiza o `specs/<id>/status.md` com fase, aprovações, ChangeRequest, regras e testes, e gera handoff entre sessões. Use ao fim de cada fase.
---

# pega-status-update

**Fase:** Todas
**Entrada:** Estado atual da mudança
**Saída:** status.md atualizado (e `contexto.md` resumido)

## Passos

1. **Uma atualização por fase ou portão**, no fim dele, não uma por passo. Junte tudo numa edição só.
2. Registrar a fase concluída e o artefato de saída. Atualize o `contexto.md` por seção com `scripts/ctx.ps1` ou `scripts/ctx.sh` (`append` ou `replace`); não faça patch livre em tabela.
3. Registrar aprovações com data e autor **somente quando a pessoa aprovou** nesta conversa e **informou o nome** na própria pergunta do portão. Preencha Quem e Data só na linha do portão, na tabela "Aprovações" do `status.md` do template; nunca em lista com travessão nem em seção duplicada. Atualize também "Fase atual" e "Próximo passo" na mesma edição, para o arquivo não ficar com texto de fase anterior.
4. **Não releia o arquivo depois de gravar**: o retorno da edição confirma. Releia só se a edição falhar.
5. Gerar handoff compacto quando a sessão for encerrada: o `contexto.md` já é o handoff.

## Limites

Não registrar aprovação que o humano não deu. O script `ctx` nunca grava portão.

## Origem

Adaptar `pega-handoff` (Wicked).

## Regras v0.3.2

1. Só o `status.md` guarda estado; os demais artefatos remetem a ele (item 75).
2. Portão só com Quem (nome de pessoa) **e** Data (item 78); faltando um, a linha continua pendente. Em Observação do portão 3 grave a versão aprovada (número de escritas e data do `tasks.md`).
3. Checklist como "X de Y itens marcados", via `ctx checklist` (item 79).
4. Mantenha as linhas "Dados necessários no ambiente" e "Modo de aprovação de escrita" (itens 61, 73 e 88).
5. Uma atualização por fase ou portão.
