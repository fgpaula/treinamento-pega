# KI-021: ferramenta instalada, mas "não reconhecida" no terminal (PATH desatualizado)

- **Status:** resolvido (observado no Windows 11, 2026-11)
- **Aplica-se a:** Windows (PowerShell, terminal do VS Code); também macOS depois de instalar ferramentas
- **Fase:** preflight
- **Observado em:** 2026-11

## Assinatura
`git : The term 'git' is not recognized...` logo depois de instalar o Git por `winget`, embora `winget list` mostre o pacote e o arquivo exista (por exemplo `C:\Program Files\Git\cmd\git.exe`). O agente conclui "Git ausente" e manda reinstalar.

## Causa
O PATH é lido quando o processo inicia. O terminal do VS Code herda o PATH do processo do VS Code, aberto **antes** da instalação. Um PowerShell novo aberto de dentro do VS Code continua com o PATH antigo; só reiniciar o VS Code por completo atualiza.

## Diagnóstico (nível A, somente leitura)
- A ferramenta existe? `Test-Path "C:\Program Files\Git\cmd\git.exe"` e `winget list --id Git.Git -e --source winget`.
- O `scripts/preflight-tools.ps1` já distingue: `MISSING` (não está em lugar nenhum) de `NEEDS_USER_ACTION` com "instalado, mas fora do PATH deste terminal".

## Correção
- **A (sozinho):** não mandar reinstalar. Informar que a ferramenta está instalada e que o terminal tem o PATH antigo.
- **B (com o sim da pessoa):** recarregar o PATH só na sessão atual, sem alterar o sistema:
  `$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")`
  A correção definitiva é fechar o VS Code por completo e abrir de novo.
- **C (só humano):** nada.

## Observação para os manuais
`winget list` sem `--source winget` pode pedir o aceite dos termos da fonte `msstore`. Use `--source winget` em todos os comandos.

## Verificação
`git --version` responde num terminal novo do VS Code.
