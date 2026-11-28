# ADR-0003: perfil do Claude Code isolado para o plugin público

- **Data da decisão:** não consta. A execução de teste no perfil isolado foi em 2026-11-16 (`harness/context/plano-plugin-publico.md`, seção 6.1).
- **Status:** decisão do mantenedor.

## Decisão

Instalar o plugin público de autoria em um perfil separado do Claude Code (`CLAUDE_CONFIG_DIR`), em pasta fora do repositório, sem tocar no perfil que tem o marketplace interno `Pega`. O script `scripts/claude-pega-public.sh` abre o Claude Code nesse perfil, só para o processo.

## Motivo

- O marketplace público também se chama `Pega`. Um mesmo perfil não pode ter dois marketplaces com o mesmo nome (`harness/context/plano-plugin-publico.md`, seção 2).
- Remover o marketplace interno no perfil atual desinstala o plugin atual. Isso exige backup e autorização (seção 6, "Alternativa não recomendada").

## Fonte

- `harness/context/plano-plugin-publico.md`, seções 2, 6 e a tabela de execução de 2026-11-16 (passos 1 a 5 validados).
- `scripts/claude-pega-public.sh`.

## Pendências

- "A confirmar no teste": se a lista de marketplaces é separada por perfil (passo 9 do plano). O passo 1 mostrou perfil vazio; o cache de plugins não foi confirmado por frase explícita da documentação oficial (ressalva do próprio plano).
