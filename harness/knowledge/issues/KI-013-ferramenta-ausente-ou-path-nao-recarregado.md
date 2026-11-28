# KI-013: ferramenta local ausente, antiga ou fora do PATH (git, gh, python, uv, specify)

- **Status:** hipótese (origem: material de treinamento Lab 0; não reproduzido neste harness)
- **Aplica-se a:** macOS, Linux e Windows
- **Fase:** preflight
- **Observado em:** 2026-11 (relato do Lab 0)

## Assinatura
`command not found`; `python3` ou `specify` não reconhecido depois de instalar; versão do Python abaixo de 3.11 (o Spec Kit exige 3.11+). No Windows o Python costuma ser `py`, não `python3`.

## Causa
A ferramenta não está instalada, é antiga, ou o terminal aberto antes da instalação não recarregou o PATH.

## Diagnóstico (nível A, somente leitura)
`./scripts/preflight-tools.sh`: mostra cada ferramenta com status `MISSING` ou `OUTDATED`.

## Correção
- **A (sozinho):** rodar o script e listar exatamente o que falta, em uma só mensagem.
- **B (com o sim da pessoa):** orientar a instalação pelo canal aprovado da empresa (portal de software) antes de qualquer download avulso; Spec Kit com `uv tool install specify-cli` (ou `pipx`). Depois, fechar e abrir o terminal e repetir o script.
- **C (só humano):** instalar software que exige permissão de administrador.

## Prevenção
O preflight de ferramentas classifica obrigatório (git, gh, java 17+), recomendado (python, uv, specify) e opcional.

## Verificação
`./scripts/preflight-tools.sh` sem `[falha]`.
