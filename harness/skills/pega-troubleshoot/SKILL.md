---
name: pega-troubleshoot
description: >-
  Resolve erros já conhecidos sozinho. Use sempre que algo falhar (OAuth, rede, MCP, Spec Kit, escrita recusada, comando com erro) ou ao ver uma mensagem de erro, antes de investigar do zero. Consulta a base de problemas conhecidos e aplica o diagnóstico e a correção registrados.
---

# pega-troubleshoot

**Fase:** qualquer
**Entrada:** a mensagem de erro ou o sintoma
**Saída:** causa identificada, correção aplicada ou proposta, e o resultado verificado

## Passos

1. Ler `harness/knowledge/INDEX.md` e procurar a mensagem de erro na coluna "Assinatura".
2. Se casar, abrir a entrada `harness/knowledge/issues/KI-NNN-*.md` e seguir **Diagnóstico**, depois **Correção**, respeitando os níveis:
   - **A:** fazer sozinho (diagnóstico somente leitura, repetir a chamada, reler a configuração).
   - **B:** explicar em uma única mensagem o que vai mudar e pedir o "sim" antes de agir (configuração do usuário, alias de MCP, reinício de processo).
   - **C:** nunca fazer; entregar o passo exato à pessoa.
3. Rodar a **Verificação** da entrada e relatar o resultado. Não declarar resolvido sem observar.
4. Não pedir que a pessoa refaça um diagnóstico que você mesmo pode executar. Peça só o que exige o navegador, o sistema dela ou uma decisão.
5. Se nada casar: investigar normalmente, em leitura primeiro. Ao resolver, **propor a nova entrada** usando `harness/knowledge/_template.md` (com o campo **Fonte oficial** preenchido: tipo e link ou trecho, ou "não verificado") e atualizar o `INDEX.md` com o "sim" da pessoa.

## Limites

- Nunca gravar na entrada URLs de ambiente, clientIds, tokens, caminhos pessoais ou nomes de pessoas.
- Entrada só com o que foi **observado**; hipótese leva `status: hipótese`.
- **Causa sem fonte:** a causa de um problema do Pega só vale como fato se tiver fonte oficial (documentação, suporte ou comunidade citados) ou um trecho do catálogo do runtime (`get-skill`). Sem fonte, a causa é **hipótese**: o campo **Fonte oficial** fica "não verificado", e não se age sobre a causa (nível C até haver fonte). Observação de tela ou de leitura de regra é fato observado, não causa.
- Não mudar permissões, credenciais, ruleset base, aprovação nem merge (nível C).

## Origem

Criada neste harness a partir dos problemas reais do preflight (rede corporativa, OAuth, ChangeRequest, Spec Kit).
