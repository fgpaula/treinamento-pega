---
name: pega-setup-guiado
description: >-
  Conduz a configuração inicial do aluno no cliente em uso (Copilot, Claude Code ou Codex), uma pergunta por vez, até chegar ao login no Pega e à escolha da aplicação. Use quando o pega-preflight indicar pendências de ambiente ou na primeira sessão em um clone novo.
---

# pega-setup-guiado

**Fase:** Fase 0 (continuação do `pega-preflight`)
**Entrada:** relatório do `./scripts/preflight-tools.sh --json` e `harness/local/setup-state.local.md` (se existir)
**Saída:** ambiente pronto até o login e a escolha da aplicação, com a lista numerada do que só a pessoa pode fazer

## Regras de condução

1. **Mostre primeiro o roteiro completo** (lista numerada de todos os passos abaixo, uma linha cada) e diga quais já estão feitos. Depois execute um por vez.
2. **Uma pergunta por vez**, com AskUserQuestion. Rótulos explícitos: "Sim, pode gravar" e "Não", nunca True/False. Opções numeradas quando houver mais de duas.
3. **Antes de qualquer espera** (navegador abrindo, instalação, reinício), escreva uma frase dizendo o que vai acontecer e quanto tempo esperar.
4. **Execute você mesmo** o que o cliente permite. Não delegue a subtarefas, não use canvas nem ferramentas de memória do cliente: o estado vive em `harness/local/setup-state.local.md`.
5. **Trate só o cliente em uso.** Gere Spec Kit (`specify integration upgrade <cliente> --script sh`, sem `--force`) apenas para ele. Não mostre host nem configuração de outros clientes.
6. **Nunca peça nem grave credenciais.** Senhas e códigos de verificação são da pessoa.

## Roteiro

1. **Preflight de ferramentas:** `./scripts/preflight-tools.sh --json` (uma chamada só). Itens obrigatórios pendentes viram a lista de pendências humanas; não rode outros comandos de diagnóstico se o JSON já responde.
2. **Repositório próprio:** se `repo-proprio` ou `env-local-ignorado` falhar, perguntar a URL do repositório vazio da pessoa e rodar `./scripts/new-student-repo.sh <url>` com o "sim" dela.
3. **Identidade Git:** se faltar, pergunte em duas perguntas (nome, e-mail), com o padrão vindo de `gh api user` (nome e e-mail público, se existirem). Grave com `git config` só depois do "sim".
4. **Versão do Infinity e host:** perguntar a versão (lista) e o host. Normalizar o host: sem `https://` e sem barra final. Mostrar o conteúdo exato de `harness/local/env.local.yaml` e gravar só após o "sim". O **nome da aplicação não se pergunta aqui**: vem depois do login (passo 7).
5. **Plugin e MCP:** seguir o passo 2c do `pega-preflight` (origem pública, comandos do cliente em uso). Se a configuração de host (`~/.infinity-rules-mcp/config.json` no Copilot) for criada ou mudada, registrar o passo em `harness/local/setup-state.local.md` e pedir **um único reinício**.
6. **Depois do reinício, continuar sozinho:** ler `harness/local/setup-state.local.md`, chamar `list-skills` e `list-available-applications` (buscar as ferramentas pelo nome exato). O navegador abre para o login OAuth; avisar antes ("conclua em até 2 minutos"). O ID de cliente OAuth é tratado pelo plugin `pega-setup`, não digitado por você.
7. **Aplicação:** com `list-available-applications`, perguntar qual aplicação usar; se houver uma só selecionável, oferecê-la como opção recomendada. Seguir para `pega-discovery` (pilha de rulesets, somente leitura).
8. **Relatório final curto:** veredito (pronto / não pronto para authoring) e lista **numerada** do que só a pessoa pode fazer. Sem recapitular o que passou.

## Pré-requisitos humanos (ninguém faz por ela)

Instalar Java 17+, `gh` e `specify` e fazer `gh auth login`; criar o repositório próprio vazio no GitHub; habilitar os plugins do harness (não o superpowers); concluir o login OAuth no navegador.

## Limites

Somente o que está listado grava algo local, sempre com "sim". Nada é escrito no Pega nesta skill.
