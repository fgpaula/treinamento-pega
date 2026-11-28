# Plano de migração: plugin público de autoria Pega (planejamento, 2026-11-16)

Decisão do mantenedor (2026-11-16): para MCP de autoria Pega, usar sempre o plugin público (repositório `pegasystems/infinity-ai-plugins`, plugin `infinity-authoring`). A instalação atual, de canal experimental interno da Pega (acesso por SSO), **não é adotada**.

Este documento é planejamento. Nenhum comando de instalação, remoção ou atualização foi executado para escrevê-lo (apenas `--help` e leituras de documentação). Cada item marcado como **não verificado** precisa de teste antes de ser tratado como fato.

## 1. Estado atual (verificado em 2026-11-16)

| Item | Valor | Fonte |
|---|---|---|
| Marketplace `Pega` (local) | origem Git: canal experimental interno, acesso por SSO | `claude plugin marketplace list`; `known_marketplaces.json` |
| Plugin instalado | `pega-infinity-authoring` 0.0.14-SNAPSHOT | `installed_plugins.json` |
| Marketplace do repositório público | `name` = `Pega` | `.claude-plugin/marketplace.json` no `main` do repositório público (lido sem autenticação) |
| Plugin público (Claude) | `infinity-authoring` 0.2.2 | `plugins/pega/infinity-ai-plugins/claude/.claude-plugin/plugin.json` no `main` (lido sem autenticação) |
| Tags públicas | `release-0.2.2`, `release-0.2.1`, `release-0.1.8`, `release-0.1.6`, `release-0.1.5`, `pre-release-0.1.7` | API pública de tags |

**Colisão:** o marketplace público também se chama `Pega`. A documentação oficial diz que um usuário não pode ter dois marketplaces com o mesmo nome (seção 2). Por isso, o público **não pode ser adicionado no mesmo perfil enquanto o marketplace local `Pega` existir**. A solução recomendada (seção 6) é um perfil separado, com `CLAUDE_CONFIG_DIR`.

## 2. Restrições e respostas da documentação oficial do Claude Code

**Nota sobre as URLs:** as páginas `code.claude.com/docs/en/claude-directory` e `code.claude.com/docs/en/plugins/cli-reference` não resolveram neste ambiente (erro de DNS). O conteúdo foi lido nas mesmas páginas no domínio `docs.claude.com`. A página `code.claude.com/docs/en/discover-plugins` foi lida diretamente.

**Pergunta 1 — perfil separado com `CLAUDE_CONFIG_DIR`: respondida, com ressalva.**
- Fonte: https://code.claude.com/docs/en/claude-directory (lido em `docs.claude.com/en/docs/claude-code/claude-directory`). Trecho: "If you set `CLAUDE_CONFIG_DIR`, every `~/.claude` path on this page lives under that directory instead. The same applies to `.claude.json`, which otherwise sits at `~/.claude.json`."
- **Ressalva:** a página confirma a regra para os caminhos que ela lista. O cache de plugins (`~/.claude/plugins/...`) aparece em outra página (`plugins-reference`, para `data/`), e **não encontrei** frase que diga que `CLAUDE_CONFIG_DIR` move o cache de plugins. A afirmação "move também os plugins" fica **não verificada** até o teste do perfil (ver comparação, seção 6.1, passo 9).

**Pergunta 2 — desinstalação e escopo: respondida.**
- `claude plugin uninstall <plugin> [options]`, alias `remove`. Flags: `-s, --scope <scope>` (`user`, `project` ou `local`; padrão `user`), `--keep-data` (preserva `~/.claude/plugins/data/<id>/`), `--prune`, `-y`, `--json`.
- Fonte: https://code.claude.com/docs/en/plugins/cli-reference (lido em `docs.claude.com/en/docs/claude-code/plugins/cli-reference`) e `claude plugin uninstall --help` (saída desta sessão, sem alterar nada).
- Regra de dados: ao desinstalar do último escopo, o Claude Code apaga o diretório de dados do plugin, exceto com `--keep-data`.

**Pergunta 3 — instalação e escopo padrão: respondida; sintaxe conferida.**
- `claude plugin install <plugin>` aceita `--scope user|project|local`; padrão `user`. Exemplo oficial: `claude plugin install formatter@your-org --scope project`.
- Fonte: https://code.claude.com/docs/en/discover-plugins (seção "Install from your shell"; lido diretamente) e `claude plugin install --help` (saída desta sessão).

**Restrições de marketplace (já conhecidas):**
- "a user [can't have two marketplaces with the same name]". Fonte: https://docs.claude.com/en/docs/claude-code/plugin-marketplaces, seção "Host your marketplace".
- `claude plugin marketplace remove <nome>` "removes the marketplace and **uninstalls its plugins**". Mesma página, seção "Remove the marketplace to start over".
- Validação: `claude plugin validate <caminho>`. Mesma página, seção "Validate and test".

## 3. Comandos do repositório público (fonte: README do repositório público, seções "Installing the plugin from the marketplace" e "Updating marketplace installations", lido sem autenticação)

| Ação | Comando (como publicado) | Estado |
|---|---|---|
| Adicionar marketplace | `claude plugin marketplace add https://github.com/pegasystems/infinity-ai-plugins.git` | **não testado** neste perfil; colide com `Pega` no perfil atual |
| Instalar plugin | `claude plugin install infinity-authoring@Pega` | **não testado** |
| Atualizar catálogo | `claude plugin marketplace update Pega` | **testado** em 2026-11-16 sobre o marketplace interno ("Successfully updated marketplace: Pega") |
| Atualizar plugin | `claude plugin update infinity-authoring@Pega` | o README cita; **testado** em 2026-11-16 sobre o plugin interno ("updated from 0.0.12-SNAPSHOT to 0.0.14-SNAPSHOT") |
| Após atualizar | `/reload-plugins` ou nova sessão | README; a saída do próprio comando pediu reinício |

## 4. Arquivos do repositório que citam o nome antigo ou o canal atual

Busca feita em 2026-11-16 (fora de `specs/`, sem `logs/` e sem `.git`):

| Arquivo | O que cita | Muda com a migração? |
|---|---|---|
| `harness/integrations/registry.yaml` | `server_name`, `observed_names` (claude_code, copilot, codex), `legacy_name`, `observed_notes` | Sim: os nomes passam a ser `infinity-authoring` (confirmar após o teste) |
| `scripts/mcp-config.sh` | `ALIAS_NAME="pega-infinity-authoring-local"` | Sim: o alias local aponta para o nome do plugin |
| `harness/knowledge/issues/KI-004-env-de-rede-por-cliente.md` | alias local do Codex com o nome antigo | Sim: texto da correção |
| `harness/context/runtime-skills.md` | "plugin `pega-infinity-authoring` 0.0.12-SNAPSHOT" (versão aplicável) | Sim, na versão; o fato histórico permanece |
| `harness/context/mcp-limitations.md` | nome antigo e versões 0.0.12 e 0.0.14 em registros de leitura | Não: são fatos datados; manter |
| `harness/local/` (conteúdo local) | nome antigo em anotações locais | Verificar; não versionado (ver `.gitignore`) |
| `AGENTS.md`, `harness/skills/pega-preflight/SKILL.md`, `harness/gates/phase-gates.md` | regra nova sobre a origem (2026-11-16) | Não citam o nome antigo; a regra já aponta o público |

**Nomes de ferramentas.** No repositório não há nenhum `mcp__plugin_` (busca de 2026-11-16). As ferramentas aparecem pelo nome curto (`create-rule`, `get-rule` etc.). Hoje o prefixo no cliente é `mcp__plugin_pega-infinity-authoring_Pega_Infinity_Authoring__`. **Não verificado:** o prefixo do plugin `infinity-authoring`. Não inferir a partir do nome do plugin.

**Nomes em outros clientes.** `registry.yaml` registra `codex: mcp__pega_infinity_authoring` e `copilot: pega-infinity-authoring`. **Não verificado** para o público, em nenhum dos três clientes.

## 5. O que muda com o nome `infinity-authoring`

- O plugin público se chama `infinity-authoring`. O README público diz que o nome foi trocado de `pega-infinity-authoring`, e que quem instalou com o nome antigo deve desinstalar e reinstalar.
- Chave do plugin no cliente: `infinity-authoring@Pega` (no público) em vez de `pega-infinity-authoring@Pega`.
- **Não verificado:** os skills `pega-setup` e `pega-assistant` do plugin público (citados no README) podem conflitar com os skills locais do harness. Conferir na comparação.

## 6. Recomendação: instalar o público em perfil isolado (`CLAUDE_CONFIG_DIR`)

**Recomendado:** perfil separado, com uma pasta nova fora do repositório, sem tocar no perfil atual. O marketplace `Pega` interno continua no perfil original, e o público fica só no perfil novo. Assim a colisão de nomes não acontece, porque cada perfil tem a própria lista de marketplaces (**a confirmar no teste**, passo 9).

**Alternativa não recomendada:** `claude plugin marketplace remove Pega` no perfil atual. Remove o marketplace **e desinstala** o plugin atual. Exige backup (seção 7), autorização explícita, e o canal interno não pode ser readicionado sem acesso por SSO.

### 6.1 Passo a passo do perfil isolado

Regras: não gravar URL de instância, `clientId`, token ou senha em arquivo versionado. A base URL e o OAuth são digitados pela pessoa, no próprio fluxo do plugin.

1. **Backup já feito** (seção 7). Confirmar que existe antes de começar.
2. **Criar a pasta do perfil fora do repositório**, por exemplo `~/claude-perfil-pega-publico`. Não criar dentro de `BRC-Projetos`.
3. **Definir o perfil só neste terminal:** `export CLAUDE_CONFIG_DIR="$HOME/claude-perfil-pega-publico"`. Fonte: https://code.claude.com/docs/en/claude-directory (ver seção 2).
4. **Abrir o Claude Code nesse perfil:** `claude`. Na primeira execução, o perfil é criado do zero.
5. **Fazer login** na conta do Claude Code pelo fluxo normal (`/login` ou `claude auth login`). A pessoa faz o login; o agente não registra credenciais.
6. **Adicionar o marketplace público** (comando do README público):
   `claude plugin marketplace add https://github.com/pegasystems/infinity-ai-plugins.git`
7. **Instalar o plugin** (comando do README; escopo padrão `user`, fonte: discover-plugins):
   `claude plugin install infinity-authoring@Pega`
   Para outro escopo, `--scope project` ou `--scope local`.
8. **Reiniciar o Claude Code** nesse perfil (a saída do comando de instalação indica que o plugin carrega no próximo início, fonte: discover-plugins).
9. **Verificar o isolamento:** `claude plugin marketplace list` neste perfil deve mostrar só o marketplace público; `claude plugin list` deve mostrar `infinity-authoring`. **Se o marketplace interno aparecer neste perfil, parar:** o isolamento não funcionou, e a ressalva da seção 2 se confirma.
10. **Rodar `pega-setup`** (skill do plugin). A pessoa digita a base URL do ambiente e faz o OAuth. O agente não grava esses valores em lugar nenhum do repositório.
11. **Comparação (somente leitura, sem workflow):**
    - **Versão:** `claude plugin list` (versão instalada no perfil).
    - **Ferramentas:** listar as ferramentas do MCP novo (nomes e prefixo do namespace). Comparar com as 26 do registro (`mcp-limitations.md`, seção "Inventário").
    - **Tipos aceitos:** `create-rule` com tipo inexistente (erro com a lista). Comparar com os 32 tipos do registro.
    - **Skills:** `list-skills` (total e nomes novos ou ausentes). Comparar com 756.
    - **Workflows:** `list-available-authoring-workflows` na aplicação atual. Comparar com Flow e Toggle.
    - Registrar em `harness/context/mcp-limitations.md`, só o verificado.
12. **Pare antes de qualquer escrita no Pega.** Nenhuma regra, caso ou workflow é criado nesta comparação.

**Condições de parada:** o login pedir algo fora do fluxo do Claude Code; o marketplace interno aparecer no perfil novo (passo 9); ou a rede exigir configuração de proxy ou `JAVA_TOOL_OPTIONS`. Nesse último caso, configurar as variáveis só no ambiente do terminal, sem gravar valores (ver `harness/local/env.example.yaml`).

**Execução (2026-11-16), perfil `~/claude-profile-pega-public`** (caminho registrado; conteúdo não registrado). Comandos com `CLAUDE_CONFIG_DIR` só na linha do comando; nenhuma exportação; nenhum `claude` interativo.

| Passo | Comando | Resultado | Motivo |
|---|---|---|---|
| 1 | `CLAUDE_CONFIG_DIR=... claude plugin marketplace list` | validado | Saída: "No marketplaces configured". O marketplace interno não aparece no perfil novo. |
| 2 | `CLAUDE_CONFIG_DIR=... claude plugin marketplace add https://github.com/pegasystems/infinity-ai-plugins.git` | validado | Saída: "Successfully added marketplace: Pega (declared in user settings)". Sem login, termos ou licença. |
| 3 | `CLAUDE_CONFIG_DIR=... claude plugin marketplace list` | validado | "Pega", "Source: Git (https://github.com/pegasystems/infinity-ai-plugins.git)". |
| 4a | `CLAUDE_CONFIG_DIR=... claude plugin install --help` | validado | Flag `-s, --scope <scope>`: user, project, local (padrão "user"). |
| 4b | `CLAUDE_CONFIG_DIR=... claude plugin install infinity-authoring@Pega --scope user` | validado | "Successfully installed plugin: infinity-authoring@Pega (scope: user)". A saída pediu 2 opções de `userConfig` (configuração do `pega-setup`, a digitar pela pessoa). Não foram passadas por linha de comando. |
| 5 | `CLAUDE_CONFIG_DIR=... claude plugin list` | validado | "infinity-authoring@Pega", Version 0.2.2, Scope user, enabled. |
| 6 | Leitura de `~/.claude/plugins/installed_plugins.json` | validado | Continua `pega-infinity-authoring@Pega`, versão 0.0.14-SNAPSHOT. Nenhuma entrada `infinity-authoring@Pega`. |

**Pendente:** configurar as duas opções do plugin (`pega-setup`) e rodar a comparação. Não iniciado: depende do login e dos valores digitados pela pessoa.

## 7. Backup e reversão

**Backup já feito (2026-11-16)**, fora do repositório:
- `harness/local/`: backup local (cópia da pasta, fora do repositório).
- Config do MCP: backup local.
- Variáveis de proxy e `JAVA_TOOL_OPTIONS`: backup local; não imprimir o conteúdo.

**Reversão do perfil isolado (recomendada):**
1. Parar de usar `CLAUDE_CONFIG_DIR` (fechar o terminal ou desfazer o `export`). O perfil original não foi alterado.
2. A pasta do perfil novo pode ser apagada depois de conferir o conteúdo e com autorização. Apagar é destrutivo; não fazer sem confirmação.

**Reversão no perfil atual (só se a alternativa não recomendada tiver sido usada):**
1. `claude plugin marketplace remove Pega` (se o público tiver sido adicionado). Remove o marketplace e desinstala os plugins dele (fonte: plugin-marketplaces, seção "Remove the marketplace to start over").
2. Restaurar o marketplace interno com `claude plugin marketplace add <origem interna>`. **Depende de acesso ao canal interno com SSO.** Sem acesso, a reversão não é possível neste computador.
3. Reinstalar `pega-infinity-authoring@Pega`. **Depende do passo 2.**
4. Reiniciar o Claude Code.

**Desinstalar o plugin público do perfil isolado** (se necessário): `claude plugin uninstall infinity-authoring@Pega --scope user`. Com `--keep-data`, preserva o diretório de dados do plugin (fonte: plugins/cli-reference, seção `plugin uninstall`).

## 7.1 Uso diário (script de abertura)

Para abrir o Claude Code no perfil isolado, use o script do repositório, em vez de definir variáveis à mão:

```bash
./scripts/claude-pega-public.sh               # abre o perfil ~/claude-profile-pega-public
./scripts/claude-pega-public.sh --profile <pasta>   # outro perfil
./scripts/claude-pega-public.sh --dry-run     # só mostra o que faria; não abre nada
```

No Windows: `.\scripts\claude-pega-public.ps1` (equivalente).

O que o script faz:
- Define `CLAUDE_CONFIG_DIR` só para o processo do `claude`. Não exporta nada na shell.
- Lê `JAVA_TOOL_OPTIONS` de `harness/local/java-tool-options.txt` (uma linha, não versionado; ignorado pelo `.gitignore`). Se o arquivo não existir, avisa em uma linha e segue sem a variável. O valor nunca é impresso.
- Antes de abrir, roda `claude plugin list` no perfil (somente leitura). Se `infinity-authoring` não aparecer, avisa e para, sem instalar nada.
- Entra em `REPO_ROOT` e abre o `claude`.

Validado até agora: `bash -n` e `--dry-run` (sem abrir o Claude Code). A checagem real do plugin e a abertura **não foram executadas** nesta rodada.

## 8. Perguntas em aberto

1. ~~Existe perfil separado do Claude Code (sem `CLAUDE_CONFIG_DIR`) para instalar o público sem tocar no marketplace `Pega`?~~ **Respondida:** existe, com `CLAUDE_CONFIG_DIR` (seção 2). Ressalva: o cache de plugins não foi confirmado explicitamente; testar no passo 9 da seção 6.1.
2. ~~Qual é a sintaxe do flag de escopo em `claude plugin install`?~~ **Respondida:** `--scope user|project|local`, padrão `user` (seção 2; `--help` desta sessão).
3. ~~Qual é o comando de desinstalação do plugin?~~ **Respondida:** `claude plugin uninstall <plugin> [--scope ...] [--keep-data]` (seção 2; `--help` desta sessão).
4. Após adicionar o público no perfil novo, o marketplace continua `Pega`? Não sei; testar no passo 9.
5. Qual é o prefixo de ferramentas do plugin `infinity-authoring` no cliente? **Não verificado.**
6. Os skills `pega-setup` e `pega-assistant` do público conflitam com os do harness? **Não verificado.**
7. O canal interno ainda é necessário para algum recurso que o público não oferece? **Não sei;** não foi comparado.
8. Autorização para o perfil isolado (passos 1 a 12) e, se necessário, para a alternativa de remoção. **Aguardando decisão.**
