# Proposta de mudança em gates, regras e constituição (plugin público, 2026-11-16)

Status: **aplicada em 2026-11-16 pelo mantenedor** (aprovação do Marcelo, 2026-11-16), com os três ajustes: (1) o formato do ID da branch é marcado como "regra herdada do plugin 0.0.x, a confirmar no 0.2.2"; (2) "até a validação do experimento E9 no plugin 0.2.2, a criação de branch de authoring continua sendo feita pelo humano; depois do E9, o agente só cria com o 'sim' explícito por caso" acrescentado a D2 em AGENTS.md, phase-gates.md, constituição Art. III e Governança; (3) o gate de branch passou a ter verificação por `get-case-details` e leitura do ruleset de branch, com "não verificável" e parada quando a leitura não for possível. Arquivos aplicados: `AGENTS.md`, `harness/gates/phase-gates.md`, `harness/skills/pega-preflight/SKILL.md` e `harness/constitution.md`. O texto abaixo é o registro da proposta; o que está nos arquivos é o texto aplicado. Arquivos protegidos: `AGENTS.md`, `harness/gates/phase-gates.md`, `harness/skills/pega-preflight/SKILL.md` e `harness/constitution.md`. A constituição muda só por decisão do mantenedor (seção "Governança" dela).

Decisões do Marcelo (2026-11-16):
- **D1:** o ChangeRequest continua obrigatório no harness. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring.
- **D2:** o agente pode criar a branch de authoring, mas **somente** com um "sim" explícito do Marcelo, em cada caso, informando o ID. O ID tem 3 a 16 caracteres, não começa com `px`, `py` ou `pz`, e branch, ruleset e versão usam o mesmo valor. **Ainda não testado no plugin 0.2.2.**

## Estado da verificação

**Verificado no plugin 0.2.2** (sessão com o plugin `infinity-authoring` 0.2.2, perfil isolado, em 2026-11-16; detalhes em `mcp-limitations.md`, seção "Plugin público 0.2.2"):
- O schema de `create-rule`, `update-rule` e `copy-rule` exige `branchID` e `changeDescription`, sem `changeRequestID`.
- A skill `methodology-change-request-workflow` não existe no catálogo.
- A lista de tipos aceitos por `create-rule` tem 38 itens (os 32 anteriores mais 6 novos).

**Não verificado:**
- Se o servidor valida a existência da branch informada em `branchID`.
- Se `list-available-authoring-workflows` deixou de existir no 0.2.2. A ferramenta não foi carregada nem chamada nessa sessão, então a ausência **não está verificada**.
- Se a skill de ChangeRequest existe com outro nome no 0.2.2 (só foi verificado que `methodology-change-request-workflow` não existe).
- Se D2 funciona no 0.2.2: não testado.

---

## Mudança 1: D1 e D2 (ChangeRequest e branch de authoring)

**Arquivo:** `AGENTS.md`, seção "Fluxo", item 5.

**Trecho atual:**
> 5. **Authoring:** escrever apenas dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e na branch associada a ele. O ID da branch vem da história, nunca do nome de uma classe.

**Trecho novo:**
> 5. **Authoring:** escrever apenas dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e na branch associada a ele. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring (decisão D1, 2026-11-16). O agente só cria a branch de authoring depois de um "sim" explícito do Marcelo, em cada caso, informando o ID (3 a 16 caracteres, sem começar por `px`, `py` ou `pz`; branch, ruleset e versão com o mesmo valor) (decisão D2, 2026-11-16). O ID da branch vem da história, nunca do nome de uma classe.

---

## Mudança 2: o agente nunca cria ruleset, admin ou trava/aprova/mescla

**Arquivo:** `AGENTS.md`, seção "Limites (resumo da constitution)".

**Trecho atual (bullets relacionados):**
> - Nunca escrever no ruleset base.
> - Nunca aprovar nem fazer merge de branch pelo usuário.

**Trecho novo (bullet acrescentado logo após os dois):**
> - O agente nunca cria `Rule-RuleSet-Name`, `Rule-RuleSet-Version` ou `Rule-Admin-System-Settings`, nem trava, destrava, aprova ou mescla ruleset ou branch. Criar branch de authoring é permitido só com o "sim" explícito de D2 (Mudança 1).

Os três tipos vêm da lista de 38 tipos aceitos verificada no 0.2.2 (ver `mcp-limitations.md`). A ferramenta aceitar esses tipos não significa que o agente deve criá-los: a proibição é de regra, não de capacidade.

---

## Mudança 3: gate de branch confirmado no preflight antes de qualquer escrita

**Arquivo:** `harness/gates/phase-gates.md`, seção "Regras", e `harness/skills/pega-preflight/SKILL.md`, novo passo após o passo 2c.

**Trecho atual (seção "Regras" do gate):**
> - Saltar uma fase não é permitido.
> - Falha em qualquer critério: parar e reportar o bloqueio.

**Trecho novo (bullet acrescentado à seção "Regras"):**
> - **Gate de branch:** antes de qualquer escrita de regra, a branch de authoring deve existir e ser igual ao `pyBranchID` do ChangeRequest aprovado em Open-Authoring. O preflight confirma essa igualdade e registra o resultado. Se não existir ou não for igual, parar e avisar. A existência da branch no servidor não está verificada (ver "Estado da verificação"); o gate deve ser confirmado pela leitura da branch, não pela aceitação do `branchID` pelo servidor.

**Trecho novo (passo acrescentado ao `pega-preflight`, após o passo 2c):**
> 2d. **Gate de branch.** Antes de qualquer escrita, confirmar que a branch de authoring existe e é igual ao `pyBranchID` do ChangeRequest aprovado em Open-Authoring. Se a branch não existir ou não coincidir, avisar e parar. A criação da branch só ocorre com o "sim" explícito do Marcelo, em cada caso, informando o ID (D2).

---

## Mudança 4: regra de confirmação por caso para criar branch (D2)

**Arquivo:** `harness/gates/phase-gates.md`, seção "Regras".

**Trecho novo (bullet acrescentado à seção "Regras"):**
> - **Criar branch de authoring exige "sim" explícito por caso.** O agente não cria branch sem o "sim" do Marcelo para aquele caso, informando o ID (3 a 16 caracteres, sem começar por `px`, `py` ou `pz`; branch, ruleset e versão com o mesmo valor). Um "sim" anterior não vale para outro caso. Não testado no plugin 0.2.2.

---

## Mudança 5: proibição de escrever em ruleset base permanece

**Arquivo:** `AGENTS.md`, seção "Limites (resumo da constitution)".

**Trecho atual (mantido, sem alteração):**
> - Nunca escrever no ruleset base.

**Trecho novo:** nenhum. A proibição continua, e nenhuma das mudanças 1 a 4 a enfraquece. A branch de authoring não é ruleset base; ela só é criada com o "sim" de D2.

---

## Mudanças na constituição (`harness/constitution.md`): só por decisão do mantenedor

Artigos que citam ChangeRequest, branch, ruleset base, criação de branch ou limites do agente. Trechos atuais copiados de `harness/constitution.md` (lidos nesta rodada, 2026-11-16).

### Artigo III — Authoring somente via ChangeRequest

**Trecho atual:**
> Todo create, update, withdraw ou block de regra ocorre dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e da branch associada a ele (`pyBranchID`). O ID da branch é derivado da história, nunca do nome de uma classe. Nunca no ruleset base.

**Trecho novo:**
> Todo create, update, withdraw ou block de regra ocorre dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e da branch associada a ele. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring (D1). O ID da branch é derivado da história, nunca do nome de uma classe. Nunca no ruleset base. A criação de uma branch de authoring só ocorre com autorização humana explícita, por caso, informando o ID (D2); o ID tem 3 a 16 caracteres, não começa com `px`, `py` ou `pz`, e branch, ruleset e versão usam o mesmo valor. Antes de qualquer escrita, a branch deve existir e ser igual ao `pyBranchID` do ChangeRequest.

### Artigo IV — Autorização humana explícita

**Trecho atual:**
> Apresentar o plano de authoring e aguardar aprovação antes de escrever. No estágio de revisão, apresentar o resumo e aguardar a decisão. Nunca auto-aprovar nem fazer merge.

**Trecho novo:**
> Apresentar o plano de authoring e aguardar aprovação antes de escrever. No estágio de revisão, apresentar o resumo e aguardar a decisão. Nunca auto-aprovar nem fazer merge. O agente nunca cria `Rule-RuleSet-Name`, `Rule-RuleSet-Version` ou `Rule-Admin-System-Settings`, nem trava, destrava, aprova ou mescla ruleset ou branch. A criação de branch segue a autorização do Artigo III.

### Fluxo de trabalho, item 5

**Trecho atual:**
> 5. Obter aprovação, trabalhar só na branch ChangeRequest e parar na revisão humana.

**Trecho novo:**
> 5. Obter aprovação, confirmar que a branch existe e é igual ao `pyBranchID` do ChangeRequest aprovado, trabalhar só nessa branch e parar na revisão humana.

### Governança

**Trecho atual:**
> Esta constitution vale para todo agente, skill, workflow e contribuição. Mudanças exigem decisão explícita do mantenedor e atualização deste arquivo. A aprovação de um ChangeRequest não autoriza merge automático.

**Trecho novo:**
> Esta constitution vale para todo agente, skill, workflow e contribuição. Mudanças exigem decisão explícita do mantenedor e atualização deste arquivo. A aprovação de um ChangeRequest não autoriza merge automático. A criação de branch de authoring exige autorização humana explícita por caso (Artigo III).

**Artigos sem mudança:** XIII (somente leitura para quem usa) e IX (enforcement em camadas) citam branch, mas não ChangeRequest ou criação de branch; não os alterei. O Princípio II (confirmar contexto Pega) não entra nesta proposta.

---

## Aplicação

### O que precisa de `HARNESS_MAINTAINER=1`

Pela leitura dos scripts nesta rodada:
- `HARNESS_MAINTAINER=1` é lido por `.githooks/pre-push` (libera o push ao repositório oficial, para o mantenedor) e por `scripts/preflight-tools.sh` e `.ps1` (o preflight reconhece o clone do mantenedor como modo mantenedor).
- `scripts/sync-harness.sh` não tem nenhuma verificação de `HARNESS_MAINTAINER`. Editar `harness/` e rodar o sync **não** exige a variável.
- A alteração da constituição exige **decisão do mantenedor** (Governança), não uma variável de ambiente.
- Para **publicar** as mudanças no repositório oficial: `HARNESS_MAINTAINER=1` no push do mantenedor.

### Ordem sugerida

1. Decisão de D1 e D2 pelo Marcelo (já tomada; confirmar que o texto da proposta está de acordo).
2. Mantenedor aprova a constituição (Artigos III, IV, Fluxo item 5 e Governança).
3. Aplicar em `AGENTS.md` (Mudança 1 e 2), `harness/gates/phase-gates.md` (Mudança 3 e 4) e `harness/skills/pega-preflight/SKILL.md` (passo 2d). Editar `harness/` e rodar `./scripts/sync-harness.sh`.
4. Rodar `./scripts/sync-harness.sh --check` e conferir `.specify/memory/constitution.md` (o sync copia `harness/constitution.md`).
5. Publicar no repositório oficial com `HARNESS_MAINTAINER=1` no push (só o mantenedor).

### Como validar depois

- **Preflight (leitura):** rodar a skill `pega-preflight` no clone de uso. Deve passar pelos passos 2c e 2d sem escrever. A aplicação atual e a origem do plugin devem ser exibidas.
- **Probe somente leitura:** `list-available-authoring-workflows` e `create-rule` com tipo inexistente (`Rule-Teste-Inexistente`), usando o `branchID` que o schema exige. Não usar `branchID` de branch real sem confirmação. O resultado esperado é a recusa com a lista de tipos. Este probe não cria nada.
- **E9 (só em ambiente descartável, com autorização explícita do Marcelo, em cada caso):** `create-rule` com `Rule-RuleSet-Branch` para criar uma branch descartável. Não executar sem o "sim" do Marcelo. Verificar: a branch aparece com o ID informado; a regra de 3 a 16 caracteres e sem `px`, `py`, `pz` é aceita ou recusada pelo servidor; nada é gravado no ruleset base. Remover a branch descartável depois, com autorização.

---

## Não incluído nesta proposta (fica para o mantenedor)

- Texto da constituição fora dos artigos listados acima (XIII, IX, II, VI, XI, XII).
- Decisão sobre `list-available-authoring-workflows`: não verificado se a ferramenta deixou de existir no 0.2.2.
- Nenhum arquivo protegido foi editado nesta rodada.
