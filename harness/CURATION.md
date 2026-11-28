# Curadoria dos ativos Wicked Awesome Pega

Fonte: snapshot de 2026-10-07 (commit `d933465`). Planilha completa: [`docs/curation/wicked-curation.xlsx`](../docs/curation/wicked-curation.xlsx).

## Resultado

| Tipo | Total | Instalar | Adaptar | Referência | Descartar |
|---|---:|---:|---:|---:|---:|
| Agentes | 49 | 3 | 10 | 6 | 30 |
| Skills | 114 | 6 | 22 | 15 | 71 |
| Instructions | 5 | 0 | 1 | 1 | 3 |
| Plugins | 31 | 4 | 8 | 5 | 14 |

## Leitura

O Wicked é, em sua maior parte, **engenharia interna de produto Pega** (Launchpad, PegaCloud/SCE, SDEA, KPC, Jenkins/Gradle, Java do core). Isso serve pouco a quem constrói **aplicações no Infinity 26**. Por isso, 118 dos 199 itens ficam de fora.

O que sustenta o nosso harness vem de quatro frentes:

- **Spec e intake:** `spec-kit-planner`, `agile-studio`, `pega-handoff`, `generate-speckit-config`.
- **Revisão, segurança e qualidade:** `code-reviewer` (padrão do revisor independente), `pega-platform-architect`, `arch-review`, `security-requirement-translator`, `vuln-validate-and-remediate`, `harness-quality-gate`.
- **Padrões de harness:** `harness-profiler`, `harness-guardrails`, `harness-update`, `harness-knowledge-sync`, `pega-orchestrator`.
- **Avaliação do harness:** `skill-static-analysis`, `skill-integration-evaluator`, `agent-lab`.

## Decisões

| Decisão | Significado |
|---|---|
| Instalar | Usar como está, via plugin do snapshot, sem copiar |
| Adaptar | Copiar para `harness/` e reescrever para Infinity 26 e para as fases daqui |
| Referência | Fora do núcleo; consultar como padrão |
| Descartar | Fora do escopo |

## Ressalvas

- A classificação foi feita a partir de descrições e metadados. Cada item marcado como **Adaptar** deve ser lido por inteiro antes de ser reescrito.
- O snapshot do Wicked é privado; confirmar licença e permissão antes de copiar conteúdo para um repositório novo.
