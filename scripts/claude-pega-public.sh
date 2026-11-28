#!/usr/bin/env bash
# Abre o Claude Code no perfil isolado do plugin publico de autoria (infinity-authoring).
#
# Uso:
#   ./scripts/claude-pega-public.sh [--profile <pasta>] [--dry-run]
#   ./scripts/claude-pega-public.sh -h | --help
#
# Regras:
# - CLAUDE_CONFIG_DIR vale so para o processo do claude. Nada e exportado na shell do usuario.
# - JAVA_TOOL_OPTIONS vem de harness/local/java-tool-options.txt (uma linha, nao versionado).
#   Nenhum valor de proxy, host, clientId ou token fica neste script.
# - Antes de abrir, confere (somente leitura) que o perfil lista infinity-authoring.
#   Se nao listar, avisa e para sem instalar nada.
set -euo pipefail

PLUGIN_NAME="infinity-authoring"
DEFAULT_PROFILE="$HOME/claude-profile-pega-public"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
JAVA_FILE="$REPO_ROOT/harness/local/java-tool-options.txt"

PROFILE="$DEFAULT_PROFILE"
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --profile)
      if [ $# -lt 2 ]; then echo "--profile exige uma pasta." >&2; exit 2; fi
      PROFILE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "opcao desconhecida: $1" >&2; exit 2 ;;
  esac
done

# Caminho para exibir sem o diretorio pessoal.
show_path() { printf '%s' "${1/#$HOME/~}"; }

# JAVA_TOOL_OPTIONS: le so a primeira linha. O valor nunca e impresso.
JAVA_VALUE=""
JAVA_STATUS="ausente (seguindo sem a variavel)"
if [ -f "$JAVA_FILE" ]; then
  JAVA_VALUE="$(head -n 1 "$JAVA_FILE" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
  if [ -n "$JAVA_VALUE" ]; then
    JAVA_STATUS="definido (valor oculto)"
  else
    JAVA_STATUS="arquivo vazio (seguindo sem a variavel)"
  fi
else
  echo "aviso: crie harness/local/java-tool-options.txt com uma linha (JAVA_TOOL_OPTIONS do seu ambiente) se a rede exigir; seguindo sem a variavel." >&2
fi

if ! command -v claude >/dev/null 2>&1; then
  echo "claude nao encontrado no PATH." >&2
  exit 1
fi

if [ "$DRY_RUN" = 1 ]; then
  echo "dry-run (nada sera executado):"
  echo "  perfil (CLAUDE_CONFIG_DIR): $(show_path "$PROFILE")"
  echo "  JAVA_TOOL_OPTIONS: $JAVA_STATUS"
  echo "  checagem antes de abrir: claude plugin list (perfil) deve mostrar $PLUGIN_NAME"
  echo "  diretorio de trabalho: $(show_path "$REPO_ROOT")"
  echo "  comando final: claude"
  exit 0
fi

if [ ! -d "$PROFILE" ]; then
  echo "o perfil nao existe: $(show_path "$PROFILE"). Crie a pasta e siga harness/context/plano-plugin-publico.md, secao 6.1." >&2
  exit 1
fi

# Checagem somente leitura: o perfil precisa listar o plugin publico.
LIST="$(CLAUDE_CONFIG_DIR="$PROFILE" claude plugin list 2>&1 || true)"
if ! printf '%s\n' "$LIST" | grep -q "$PLUGIN_NAME"; then
  echo "aviso: o perfil $(show_path "$PROFILE") nao lista $PLUGIN_NAME. Parando; nada foi instalado." >&2
  exit 1
fi

cd "$REPO_ROOT"
if [ -n "$JAVA_VALUE" ]; then
  exec env CLAUDE_CONFIG_DIR="$PROFILE" JAVA_TOOL_OPTIONS="$JAVA_VALUE" claude
else
  exec env CLAUDE_CONFIG_DIR="$PROFILE" claude
fi
