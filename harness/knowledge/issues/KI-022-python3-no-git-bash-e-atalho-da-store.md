# KI-022: `python3` no Git Bash resolve para o atalho vazio da Microsoft Store (Windows)

- **Status:** contornado (o Spec Kit tem alternativa; a correção por PATH ainda a validar)
- **Aplica-se a:** Windows 11 (observado em ARM64); scripts bash do Spec Kit
- **Fase:** preflight e spec
- **Observado em:** 2026-11

## Assinatura
`python3` dentro do Git Bash não executa; no PowerShell, `python --version` responde "Python was not found; run without arguments to install from the Microsoft Store". O preflight acusa `python-no-bash` (aviso, não bloqueio).

## Causa
O Windows traz atalhos (`python.exe` e `python3.exe`) na pasta `WindowsApps` que abrem a Microsoft Store e não são um Python de verdade. Como a pasta está no PATH, o Git Bash encontra o atalho. O instalador do python.org cria `python.exe` e `py.exe`, não `python3`. **Mas o Python não é obrigatório para o fluxo básico do Spec Kit:** só o `common.sh` o usa, em recursos de extensões e presets que este harness não usa, e o leitor principal de JSON é o `jq`. A função `_python3_command` do Spec Kit tenta, em ordem, `python3`, `python` e `py -3`, e o comentário do próprio código cita o atalho da Store.

## Diagnóstico (nível A, somente leitura)
- `scripts/preflight-tools.ps1` (itens `python` e `python-no-bash`, que mostra qual rota funciona: `python3`, `python` ou `py -3`).
- No Git Bash: `python3 --version`. Resposta de erro indica o atalho.
- Cuidado ao diagnosticar pelo PowerShell: aspas duplas aninhadas são perdidas ao chamar o `bash.exe` (PowerShell 5.1). Passe comandos sem aspas duplas dentro.

## Correção
- **A (sozinho):** explicar que o `python3` é o atalho da Store e que o `jq` e as demais ferramentas estão corretas.
- **B (com o sim da pessoa), opções a validar (nenhuma testada):**
  0. **Mais simples:** instalar o Python real e colocar a pasta do launcher `py` (por exemplo `...\AppData\Local\Programs\Python\Launcher`) no PATH do **usuário** (só acrescentar, nunca substituir). O Spec Kit então usa `py -3`.
  1. Instalar um Python real (`winget install --id Python.Python.3.12 -e --source winget`) e garantir que exista um `python3` utilizável no PATH antes de `WindowsApps` (o instalador do python.org só cria `python` e `py`).
  2. Criar um `python3` real na pasta de ferramentas do usuário (por exemplo, a `.local\bin` do `uv`), via `uv`, e conferir com `python3 --version` no Git Bash.
  3. Desabilitar os atalhos de execução do Python em Configurações, Aplicativos, Configurações avançadas, Aliases de execução. É uma alteração do usuário no Windows: só com o "sim" explícito da pessoa e nunca feita pelo agente por registro ou política.
- **C (só humano):** instalação que exija elevação.

## Prevenção
O preflight executa os comandos de verdade dentro do Git Bash (não basta o nome existir) e aceita qualquer rota (`python3`, `python`, `py -3`). Como o Python não é obrigatório no fluxo básico, a ausência é aviso; o `jq` é o obrigatório.

## Verificação
No Git Bash, uma das rotas (`python3 --version`, `python --version` ou `py -3 --version`) imprime uma versão, e o `preflight-tools.ps1` mostra `[ok] python-no-bash` com a rota.
