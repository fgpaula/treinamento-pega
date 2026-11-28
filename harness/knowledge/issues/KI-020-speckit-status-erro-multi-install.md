# KI-020: `specify integration status` mostra ERROR (multi-install não declarado seguro)

- **Status:** contornado (risco aceito do desenho multi-agente)
- **Aplica-se a:** repositório com Copilot, Claude Code e Codex instalados no Spec Kit 1.0.13
- **Fase:** spec e manutenção
- **Observado em:** 2026-11

## Assinatura
```
Integration status: ERROR
Multi-install safe: no
- error unsafe-multi-install: Installed integrations are not all declared multi-install safe: copilot
```
com `Modified managed files: 0`, `Missing managed files: 0`, `Invalid manifest paths: 0`.

## Causa
O Spec Kit só instala várias integrações automaticamente quando todas se declaram seguras para convivência. O Copilot não se declara. As integrações de Claude Code e Codex foram instaladas com `--force` (este harness é multi-agente por desenho). O `status` sinaliza isso como erro, mas não há arquivo modificado, faltando ou inválido.

## Como instalar uma integração nova sem estragar o que existe
`specify integration install <chave> --force` (Codex: `--force --integration-options="--skills"`). O comando **não** sobrescreve a infraestrutura compartilhada (`.specify/scripts`, `.specify/templates`), mantém o padrão `copilot` e só adiciona as skills `speckit-*` do cliente, o manifesto e a entrada no `integration.json`. Testar antes numa cópia descartável do repositório.

## Diagnóstico (nível A, somente leitura)
`specify integration status`. O que importa são `Modified managed files`, `Missing managed files`, `Invalid manifest paths` e `Unchecked manifests` em 0, e `./scripts/sync-harness.sh --check` em OK.

## Correção
- **A (sozinho):** explicar que o `ERROR` de `unsafe-multi-install` é conhecido e aceito; só tratar como problema se algum dos quatro contadores acima não for 0.
- **B (com o sim da pessoa):** reinstalar a integração afetada com `--force` se houver arquivo faltando.
- **C (só humano):** não rodar `specify integration switch`, `uninstall` ou `upgrade --force` sem decisão do mantenedor: `switch` troca o Copilot (cliente principal) e `upgrade --force` pode sobrescrever a infraestrutura compartilhada e a constitution.

## Prevenção
O `preflight-tools.sh` valida os quatro contadores e a lista de integrações instaladas, e ignora o achado `unsafe-multi-install`.

## Verificação
Contadores em 0, `sync --check` OK e `speckit-*` visíveis em cada cliente.
