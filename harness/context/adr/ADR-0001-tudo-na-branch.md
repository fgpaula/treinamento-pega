# ADR-0001: tudo sempre na branch

- **Data:** 2026-11-16
- **Status:** aceita (regra do mantenedor)

## Decisão

Toda escrita de regra vai só em ruleset de branch (`<APP>_Branch_<ID>`). Escrita em ruleset base (Core, Comp, Proc, BRC, qualquer versão) não é autorizada ao agente, nem com "sim" genérico. Se uma escrita cair em base, o agente para, informa ruleset e versão exatos e diz o que a pessoa apaga pela UI.

## Motivo

Registrado em `harness/gates/phase-gates.md` (linha "Por quê"): em 2026-11-15 a base `Core 01-01-02`, aberta, recebeu uma atualização de Localization ligada ao trabalho de País (KI-029). **Hipótese não verificada.**

## Fonte

- `AGENTS.md`, seção "Limites".
- `harness/gates/phase-gates.md`, "Tudo sempre na branch".
- `harness/constitution.md`, linha 14.
- `harness/knowledge/issues/KI-029-configure-source-ruleset-01-01-02.md`.
