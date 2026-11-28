#!/usr/bin/env bash
# Checagem de ferramentas locais do preflight (somente leitura, sem rede). macOS e Linux.
# Uso: ./scripts/preflight-tools.sh [--json]
#   --json  imprime só um JSON sem dados pessoais (sem usuário, caminhos ou host).
# Severidade: req (obrigatório, conta como falha), rec (recomendado, aviso), opt (informativo).
# O Spec Kit é OBRIGATÓRIO (princípio I): Python 3.11+, uv/pipx, specify, .specify/ e skills speckit-* por cliente.
# Status:     OK | MISSING | OUTDATED | NEEDS_USER_ACTION | NOT_APPLICABLE
# Código de saída: 0 sem falhas obrigatórias; 1 com falha obrigatória.
# Problemas conhecidos: harness/knowledge/INDEX.md

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JSON=0
[ "${1:-}" = "--json" ] && JSON=1

FAILS=0
ITEMS=""

# record <id> <status> <severidade> <detalhe sem dados pessoais> [KI]
record() {
  local id="$1" st="$2" sev="$3" detail="$4" ki="${5:-}"
  ITEMS="${ITEMS}${ITEMS:+,}{\"id\":\"$id\",\"status\":\"$st\",\"severity\":\"$sev\",\"detail\":\"$detail\"}"
  [ "$JSON" = "1" ] && { [ "$st" != "OK" ] && [ "$st" != "NOT_APPLICABLE" ] && [ "$sev" = "req" ] && FAILS=$((FAILS + 1)); return 0; }
  local tag
  case "$st" in
    OK) tag="[ok]   " ;;
    NOT_APPLICABLE) tag="[n/a]  " ;;
    *) case "$sev" in req) tag="[falha]"; FAILS=$((FAILS + 1)) ;; rec) tag="[aviso]" ;; *) tag="[info] " ;; esac ;;
  esac
  printf '%s %s: %s%s\n' "$tag" "$id" "$detail" "${ki:+ (ver $ki)}"
}

# maior número de versão "N.M" -> verifica major.minor >= pedido
ver_ge() { # ver_ge "17.0.9" 17 0
  local v="$1" want_major="$2" want_minor="${3:-0}" maj min
  maj="${v%%.*}"; min="${v#*.}"; min="${min%%.*}"
  case "$maj" in ''|*[!0-9]*) return 1 ;; esac
  case "$min" in ''|*[!0-9]*) min=0 ;; esac
  [ "$maj" -gt "$want_major" ] || { [ "$maj" -eq "$want_major" ] && [ "$min" -ge "$want_minor" ]; }
}

[ "$JSON" = "0" ] && echo "Preflight de ferramentas (somente leitura)"

# 1. Sistema operacional e arquitetura
OS="$(uname -s 2>/dev/null)"; ARCH="$(uname -m 2>/dev/null)"
case "$OS" in
  Darwin|Linux) record "os" "OK" "req" "$OS $ARCH" ;;
  *) record "os" "NOT_APPLICABLE" "req" "este script é bash (macOS/Linux); no Windows use o PowerShell (pendente)"; ;;
esac

# 2. Git
if command -v git >/dev/null 2>&1; then
  record "git" "OK" "req" "$(git --version | awk '{print $3}')"
else
  record "git" "MISSING" "req" "não encontrado" "KI-013"
fi

# 3. GitHub CLI e autenticação (não imprime a conta)
if command -v gh >/dev/null 2>&1; then
  record "gh" "OK" "req" "$(gh --version | head -1 | awk '{print $3}')"
  if gh auth status >/dev/null 2>&1; then
    record "gh-auth" "OK" "req" "autenticado"
  else
    record "gh-auth" "NEEDS_USER_ACTION" "req" "não autenticado: rode gh auth login" "KI-016"
  fi
else
  record "gh" "MISSING" "req" "não encontrado" "KI-013"
fi

# 4. Java 17+
if command -v java >/dev/null 2>&1; then
  # Com JAVA_TOOL_OPTIONS definido, o java imprime antes "Picked up JAVA_TOOL_OPTIONS: ..."; ler só a linha da versão.
  JV="$(java -version 2>&1 | grep -m1 'version "' | sed -E 's/.*version "([0-9][^"]*)".*/\1/')"
  [ -z "$JV" ] && JV="desconhecida"
  case "$JV" in 1.*) JMAJ="${JV#1.}" ;; *) JMAJ="$JV" ;; esac
  if ver_ge "$JMAJ" 17 0; then
    record "java" "OK" "req" "$JV"
  else
    record "java" "OUTDATED" "req" "versão $JV; é preciso 17 ou superior" "KI-014"
  fi
else
  record "java" "MISSING" "req" "não encontrado no PATH; o servidor MCP precisa de Java 17+" "KI-014"
fi

# 5. Python 3.11+, uv/pipx e Spec Kit (recomendados)
PY="$(command -v python3 || true)"
if [ -n "$PY" ]; then
  PV="$("$PY" -c 'import sys;print("%d.%d"%sys.version_info[:2])' 2>/dev/null)"
  # Os scripts do Spec Kit usam python3 só para ler JSON (qualquer 3.x serve). A exigência de 3.11+ vale para
  # INSTALAR o specify; com o specify já instalado (uv traz o próprio Python), o python3 do sistema pode ser mais antigo.
  if ver_ge "$PV" 3 11; then
    record "python" "OK" "req" "$PV"
  elif command -v specify >/dev/null 2>&1; then
    record "python" "OK" "req" "$PV (suficiente para os scripts; o specify já está instalado com o próprio Python)"
  else
    record "python" "OUTDATED" "req" "versão $PV; para instalar o specify é preciso 3.11 ou superior (o uv pode trazer o próprio)" "KI-013"
  fi
else
  record "python" "MISSING" "req" "python3 não encontrado (necessário para o Spec Kit, obrigatório)" "KI-013"
fi
if command -v uv >/dev/null 2>&1 || command -v pipx >/dev/null 2>&1; then
  record "uv-ou-pipx" "OK" "req" "disponível"
else
  record "uv-ou-pipx" "MISSING" "req" "instale uv (ou pipx) para instalar o Spec Kit, obrigatório" "KI-013"
fi
if command -v specify >/dev/null 2>&1; then
  record "specify" "OK" "req" "$(specify --version 2>/dev/null | head -1)"
else
  record "specify" "MISSING" "req" "CLI do Spec Kit não encontrado (obrigatório)" "KI-013"
fi
if [ -d "$ROOT/.specify" ]; then record "speckit-repo" "OK" "req" ".specify/ presente"; else record "speckit-repo" "MISSING" "req" ".specify/ ausente (obrigatório)" "KI-013"; fi
# Dependências de execução do Spec Kit (scripts em .specify/scripts/bash): bash, jq, python3 e utilitários POSIX.
if command -v bash >/dev/null 2>&1; then record "bash" "OK" "req" "$(bash --version | head -1 | sed -E 's/.*version ([0-9.]+).*/\1/')"; else record "bash" "MISSING" "req" "bash não encontrado (os scripts do Spec Kit são bash)" "KI-019"; fi
if command -v jq >/dev/null 2>&1; then record "jq" "OK" "req" "$(jq --version 2>/dev/null)"; else record "jq" "MISSING" "req" "jq não encontrado (os scripts do Spec Kit o usam)" "KI-019"; fi
MISS=""
for t in sed grep awk tr find mktemp date cat; do command -v "$t" >/dev/null 2>&1 || MISS="$MISS $t"; done
if [ -z "$MISS" ]; then record "utilitarios-posix" "OK" "req" "sed grep awk tr find mktemp date cat"; else record "utilitarios-posix" "MISSING" "req" "ausentes:$MISS" "KI-019"; fi

# Git: repositório válido e identidade configurada (o fluxo produz commits).
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then record "git-repo" "OK" "req" "raiz é um repositório Git"; else record "git-repo" "MISSING" "req" "a raiz não é um repositório Git" "KI-007"; fi
if [ -n "$(git config user.name 2>/dev/null)" ] && [ -n "$(git config user.email 2>/dev/null)" ]; then record "git-identidade" "OK" "req" "user.name e user.email configurados"; else record "git-identidade" "NEEDS_USER_ACTION" "req" "configure git user.name e user.email" "KI-019"; fi

# Repositório oficial somente leitura (constitution XIII): nenhum remote pode permitir push para o oficial.
OFFICIAL_RO="$(grep -E '^official_repo:' "$ROOT/harness/upstream.yaml" 2>/dev/null | head -1 | sed -E 's/^official_repo:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^"//; s/"$//')"
if [ -n "$OFFICIAL_RO" ] && git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  norm_url() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's#^git@github\.com:#https://github.com/#; s#^ssh://git@github\.com/#https://github.com/#; s#\.git/?$##; s#/$##'; }
  RO_BAD=""
  for r in $(git -C "$ROOT" remote 2>/dev/null); do
    pu="$(git -C "$ROOT" remote get-url --push "$r" 2>/dev/null)"
    [ "$(norm_url "$pu")" = "$(norm_url "$OFFICIAL_RO")" ] && RO_BAD="$RO_BAD $r"
  done
  if [ -z "$RO_BAD" ]; then
    record "repo-somente-leitura" "OK" "req" "nenhum remote permite push para o repositório oficial"
  elif [ "${HARNESS_MAINTAINER:-0}" = "1" ]; then
    record "repo-somente-leitura" "OK" "req" "modo mantenedor (HARNESS_MAINTAINER=1)"
  else
    record "repo-somente-leitura" "NEEDS_USER_ACTION" "req" "o remote${RO_BAD} permite push para o repositório oficial: rode ./scripts/setup-readonly.sh e use o seu repositório próprio" "KI-023"
  fi
  if [ "$(git -C "$ROOT" config core.hooksPath 2>/dev/null)" = ".githooks" ]; then record "hook-pre-push" "OK" "rec" "core.hooksPath = .githooks"; else record "hook-pre-push" "NEEDS_USER_ACTION" "rec" "hook pre-push inativo: rode ./scripts/setup-readonly.sh" "KI-023"; fi
fi

# Repositório próprio da pessoa e segredos locais fora do Git (backlog preflight v0.3).
if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git -C "$ROOT" remote get-url origin >/dev/null 2>&1; then
    record "repo-proprio" "OK" "req" "origin configurado (repositório próprio)"
  elif [ "${HARNESS_MAINTAINER:-0}" = "1" ]; then
    record "repo-proprio" "OK" "req" "modo mantenedor (HARNESS_MAINTAINER=1)"
  else
    record "repo-proprio" "NEEDS_USER_ACTION" "req" "sem origin: rode ./scripts/new-student-repo.sh <url-do-seu-repositorio-vazio>" "KI-034"
  fi
  if git -C "$ROOT" check-ignore -q harness/local/env.local.yaml 2>/dev/null; then
    record "env-local-ignorado" "OK" "req" "harness/local/ está no .gitignore"
  else
    record "env-local-ignorado" "NEEDS_USER_ACTION" "req" "harness/local/env.local.yaml não está ignorado pelo Git: o repositório foi montado incompleto; rode ./scripts/new-student-repo.sh" "KI-034"
  fi
fi
# Copilot: configuração do MCP público (somente existência; nunca imprime o conteúdo).
if [ -f "$HOME/.infinity-rules-mcp/config.json" ]; then record "copilot-mcp-config" "OK" "rec" "~/.infinity-rules-mcp/config.json presente"; else record "copilot-mcp-config" "INFO" "rec" "~/.infinity-rules-mcp/config.json ausente (será criado pelo setup guiado no Copilot)" "KI-035"; fi

# Copilot: origem do plugin de autoria pelo manifesto instalado (somente leitura, sem credenciais).
PLG_DIR="$(find "$HOME/.copilot/installed-plugins" -maxdepth 2 -type d -name '*infinity-ai-plugins*' 2>/dev/null | head -1)"
if [ -n "$PLG_DIR" ]; then
  PLG_JSON="$(find "$PLG_DIR" -maxdepth 3 -name plugin.json -path '*plugin*' 2>/dev/null | head -1)"
  PLG_REPO="$(grep -E '"repository"' "$PLG_JSON" 2>/dev/null | head -1 | sed -E 's/.*"repository"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/')"
  PLG_VER="$(grep -E '"version"' "$PLG_JSON" 2>/dev/null | head -1 | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/')"
  case "$PLG_REPO" in
    *github.com/pegasystems/infinity-ai-plugins*) record "plugin-origem-copilot" "OK" "rec" "infinity-authoring $PLG_VER, origem pública (pegasystems/infinity-ai-plugins)" ;;
    *) record "plugin-origem-copilot" "NEEDS_USER_ACTION" "rec" "origem do plugin não é o repositório público (repository=${PLG_REPO:-vazio}): bloquear escrita até corrigir" "KI-035" ;;
  esac
else
  record "plugin-origem-copilot" "INFO" "rec" "plugin infinity-authoring não encontrado em ~/.copilot/installed-plugins (origem não verificada; bloquear escrita)" "KI-035"
fi

# Integridade dos arquivos do Spec Kit no repositório.
SK_MISS=""
for f in .specify/integration.json .specify/init-options.json .specify/memory/constitution.md .specify/workflows/workflow-registry.json .specify/workflows/speckit/workflow.yml \
         .specify/scripts/bash/common.sh .specify/scripts/bash/check-prerequisites.sh .specify/scripts/bash/create-new-feature.sh .specify/scripts/bash/resolve-template.sh .specify/scripts/bash/setup-plan.sh .specify/scripts/bash/setup-tasks.sh \
         .specify/templates/spec-template.md .specify/templates/plan-template.md .specify/templates/tasks-template.md .specify/templates/checklist-template.md .specify/templates/constitution-template.md; do
  [ -f "$ROOT/$f" ] || SK_MISS="$SK_MISS $f"
done
if [ -z "$SK_MISS" ]; then record "speckit-arquivos" "OK" "req" "scripts, templates, fluxo e estado presentes"; else record "speckit-arquivos" "MISSING" "req" "ausentes:$SK_MISS" "KI-019"; fi
NOEXEC=""
for f in "$ROOT"/.specify/scripts/bash/*.sh; do [ -r "$f" ] || NOEXEC="$NOEXEC $(basename "$f")"; done
if [ -z "$NOEXEC" ]; then record "speckit-scripts-legiveis" "OK" "req" "scripts legíveis"; else record "speckit-scripts-legiveis" "MISSING" "req" "scripts ilegíveis:$NOEXEC" "KI-019"; fi
# Versão do CLI x versão registrada no repositório.
if command -v specify >/dev/null 2>&1 && [ -f "$ROOT/.specify/integration.json" ]; then
  REPOV="$(jq -r '.version' "$ROOT/.specify/integration.json" 2>/dev/null || sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p' "$ROOT/.specify/integration.json" | head -1)"
  CLIV="$(specify --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  if [ -n "$REPOV" ] && [ -n "$CLIV" ] && [ "$REPOV" != "$CLIV" ]; then record "speckit-versao" "OUTDATED" "req" "CLI $CLIV difere da versão do repositório $REPOV; alinhar antes de usar" "KI-019"; else record "speckit-versao" "OK" "req" "CLI e repositório alinhados (${CLIV:-n/d})"; fi
fi

# Integridade das integrações do Spec Kit. O achado "unsafe-multi-install" é conhecido e aceito (KI-020);
# o que vale são os contadores zerados e as três integrações instaladas.
if command -v specify >/dev/null 2>&1 && [ -f "$ROOT/.specify/integration.json" ]; then
  ST="$(cd "$ROOT" && specify integration status 2>&1)"
  BAD=""
  for k in "Modified managed files" "Missing managed files" "Invalid manifest paths" "Unchecked manifests"; do
    printf '%s' "$ST" | grep -q "$k: 0" || BAD="$BAD [$k]"
  done
  INST="$(printf '%s' "$ST" | sed -n 's/^Installed integrations: //p' | head -1)"
  for c in copilot claude codex; do printf '%s' "$INST" | grep -qw "$c" || BAD="$BAD [integração $c ausente]"; done
  if [ -z "$BAD" ]; then record "speckit-integracoes" "OK" "req" "instaladas: $INST; contadores zerados"; else record "speckit-integracoes" "MISSING" "req" "problemas:$BAD" "KI-020"; fi
fi

# Skills do Spec Kit por cliente: sem elas o cliente não consegue conduzir spec, plano e tarefas.
for d in .github/skills .claude/skills .agents/skills; do
  n="$(ls -d "$ROOT/$d"/speckit-* 2>/dev/null | wc -l | tr -d ' ')"
  if [ "$n" -gt 0 ]; then record "speckit-skills:$d" "OK" "req" "$n skills speckit-*"; else record "speckit-skills:$d" "MISSING" "req" "sem speckit-* neste cliente: instalar a integração do Spec Kit correspondente" "KI-018"; fi
done

# 6. VS Code e Copilot CLI
command -v code >/dev/null 2>&1 && record "vscode-cli" "OK" "opt" "comando code disponível" || record "vscode-cli" "MISSING" "opt" "comando code fora do PATH (Shell Command: Install 'code' command)"
command -v copilot >/dev/null 2>&1 && record "copilot-cli" "OK" "opt" "$(copilot --version 2>/dev/null | head -1)" || record "copilot-cli" "MISSING" "opt" "Copilot CLI não encontrado (opcional para o harness)"

# 7. Repositório fora de pasta sincronizada (OneDrive, iCloud, Dropbox, Google Drive)
case "$ROOT" in
  *OneDrive*|*CloudStorage*|*"Mobile Documents"*|*iCloud*|*Dropbox*|*"Google Drive"*|*GoogleDrive*)
    record "pasta-sincronizada" "NEEDS_USER_ACTION" "rec" "o repositório está em pasta sincronizada; mova-o para uma pasta local (ex.: ~/Projetos)" "KI-015" ;;
  *) record "pasta-sincronizada" "OK" "rec" "repositório em pasta local" ;;
esac

# 8. Adaptadores em dia com harness/
if [ -x "$ROOT/scripts/sync-harness.sh" ]; then
  if "$ROOT/scripts/sync-harness.sh" --check >/dev/null 2>&1; then
    record "adaptadores" "OK" "rec" "em dia com harness/"
  else
    record "adaptadores" "OUTDATED" "rec" "adaptadores fora de sincronia: rode ./scripts/sync-harness.sh"
  fi
fi

if [ "$JSON" = "1" ]; then
  printf '{"schema":1,"ok":%s,"items":[%s]}\n' "$([ "$FAILS" -eq 0 ] && echo true || echo false)" "$ITEMS"
else
  echo
  if [ "$FAILS" -eq 0 ]; then echo "Resultado: ferramentas sem pendências obrigatórias."; else echo "Resultado: $FAILS pendência(s) obrigatória(s). Consulte harness/knowledge/INDEX.md (skill pega-troubleshoot)."; fi
fi
[ "$FAILS" -eq 0 ]
