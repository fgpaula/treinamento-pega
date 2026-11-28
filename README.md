# Pega Infinity 26 Harness

Harness multi-agente para trabalhar na plataforma **Pega Infinity 26**: leva uma mudança de negócio delimitada de uma especificação revisada até um ChangeRequest revisado por humano.

**Status:** Parte 1 (plano e esqueleto). O conteúdo das skills e dos agentes ainda são rascunhos; veja o [ROADMAP](harness/ROADMAP.md).

## Ideia central

- **Fonte única** em `harness/`. Você edita só ali.
- **Adaptadores gerados** para GitHub Copilot (principal, usado pelo cliente), Claude Code e Codex, via `scripts/sync-harness.sh`.
- **Garantias vêm do Pega e do Git**, não só de texto: veja [ARCHITECTURE](harness/ARCHITECTURE.md).

## Mapa do repositório

| Caminho | Conteúdo |
|---|---|
| `AGENTS.md` | Instruções comuns a todas as ferramentas |
| `CLAUDE.md` | Importa o `AGENTS.md` (Claude Code) |
| `harness/constitution.md` | Princípios inegociáveis |
| `harness/ARCHITECTURE.md` | Camadas, adaptadores e enforcement |
| `harness/CURATION.md` | O que veio do Wicked Awesome Pega e por quê |
| `harness/ROADMAP.md` | Partes e ordem de construção |
| `harness/context/` | Conhecimento Pega e Infinity 26 |
| `harness/apps/` | Perfil por aplicação-alvo |
| `harness/agents/` | Papéis (fonte neutra) |
| `harness/skills/` | Procedimentos (fonte; formato SKILL.md) |
| `harness/integrations/` | Registro de MCPs e acessos |
| `harness/knowledge/` | Base de problemas conhecidos: erro, causa, diagnóstico e correção que os agentes aplicam sozinhos |
| `harness/speckit/` | Como o GitHub Spec Kit convive com o harness |
| `.specify/` e `.github/skills/speckit-*` | Spec Kit 1.0.13 (integração Copilot), vindo do `brc_pega_sdd` |
| `harness/gates/` | Critérios de saída por fase |
| `harness/evals/` | Cenários de regressão |
| `specs/_template/` | Estado por mudança |
| `docs/curation/` | Planilha de curadoria dos ativos Wicked |
| `scripts/` | Sync e verificação de drift |

## Abra sempre pela raiz

Skills (`.github/skills`), Spec Kit (`.specify/`) e `AGENTS.md` só são encontrados quando o **workspace do VS Code (ou o diretório de trabalho da CLI) é a raiz deste repositório**, onde ficam `.git`, `.specify` e `.github`. Abrir uma pasta pai, ou uma subpasta como `harness/`, faz o Copilot não carregar as skills e os scripts do Spec Kit falharem.

## Uso rápido

```bash
./scripts/sync-harness.sh          # gera os adaptadores a partir de harness/
./scripts/sync-harness.sh --check  # falha se algum adaptador estiver desatualizado
```

Os diretórios `.github/skills`, `.claude/skills` e `.agents/skills` são **gerados**: não edite à mão.

### Abrir o Claude Code no perfil do plugin público de autoria

```bash
./scripts/claude-pega-public.sh               # abre o perfil ~/claude-profile-pega-public
./scripts/claude-pega-public.sh --dry-run     # só mostra o que faria, sem abrir
```

No Windows: `.\scripts\claude-pega-public.ps1` (equivalente). O perfil fica isolado do Claude Code normal; a variável `CLAUDE_CONFIG_DIR` vale só para o processo do `claude`. As opções de Java, se a rede exigirem, vão em `harness/local/java-tool-options.txt` (uma linha, não versionado).
