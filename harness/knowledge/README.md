# Base de problemas conhecidos

Todo problema que já enfrentamos vira uma entrada aqui, para que o próximo agente (e a próxima pessoa) o resolva sozinho, sem repetir o diagnóstico.

## Como os agentes usam

1. **Ao encontrar qualquer erro** (MCP, OAuth, rede, Spec Kit, escrita recusada, comando que falha), o agente carrega a skill `pega-troubleshoot` **antes** de investigar do zero.
2. Ele compara a mensagem de erro com a coluna "assinatura" de `INDEX.md`, abre a entrada correspondente e segue "Diagnóstico" e "Correção".
3. Se nada casar, investiga normalmente e, ao resolver, **propõe uma nova entrada** (ver "Como registrar").

## Níveis de autonomia da correção

| Nível | Pode fazer sozinho? | Exemplos |
|---|---|---|
| A | Sim | Diagnóstico somente leitura, repetir uma chamada, reler config, classificar o erro |
| B | Só com o "sim" da pessoa | Editar config do usuário (`~/.claude/settings.json`, `~/.codex/config.toml`), registrar alias de MCP, reiniciar processo |
| C | Nunca; só humano | Credenciais, aprovar ou fazer merge, escrever no ruleset base, mudar permissões do Pega |

Uma entrada declara o nível de cada passo. O agente explica o que vai mudar e pede confirmação nos passos B, em uma só mensagem, e nunca pede que a pessoa refaça o diagnóstico que ele mesmo pode rodar.

## Como registrar uma entrada nova

1. Copie `_template.md` para `issues/KI-NNN-slug.md` (próximo número livre).
2. Preencha: assinatura (texto literal do erro), causa, diagnóstico, correção por nível, prevenção e como verificar.
3. Inclua só dados que servem a qualquer pessoa: **nunca** URLs de ambiente, clientIds, tokens, caminhos pessoais ou nomes de colegas.
4. Adicione a linha em `INDEX.md`.
5. Rode `./scripts/sync-harness.sh` (a skill `pega-troubleshoot` referencia o índice).

Uma entrada só vale se foi **observada**. Hipóteses ficam com `status: hipótese`.

## Status

`resolvido` (correção validada) · `contornado` (há contorno, a causa-raiz depende de terceiros) · `hipótese` · `aberto`.
