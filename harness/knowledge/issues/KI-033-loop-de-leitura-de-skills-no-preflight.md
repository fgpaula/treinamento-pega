# KI-033: agente lê skills em loop e não chama ferramentas

- **Status:** resolvido (a validar no próximo teste)
- **Aplica-se a:** Copilot (VS Code)
- **Fase:** preflight
- **Observado em:** 2026-11
- **Fonte oficial:** não verificado (observação de teste de aluno simulado no VS Code Copilot, chat exportado)

## Assinatura
dezenas de leituras de skill seguidas; nenhuma chamada a list-skills/list-available-applications; pessoa precisa intervir

## Causa
Skill stub + regras do AGENTS.md sem condição de parada + ferramentas Pega diferidas (precisam de busca pelo nome exato) não documentadas. Hipótese (não verificada) para o motivo do loop em si.

## Diagnóstico (nível A, somente leitura)
Contar leituras de skill sem chamada de ferramenta no chat exportado (baseline: 51).

## Correção
- **A (sozinho):** Seguir a seção 'Como usar skills e ferramentas' do AGENTS.md.
- **B (com o sim da pessoa):** —
- **C (só humano):** —

## Prevenção
AGENTS.md: skill lida uma vez; ferramentas diferidas listadas; parar após 3 leituras seguidas sem ferramenta.

## Verificação
Teste de aluno: zero loops; preflight chega ao login sem intervenção manual.
