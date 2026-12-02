# Pega Infinity 26 Harness: instruções para agentes

Você trabalha em aplicações **Pega Infinity 26**. Cada mudança é uma unidade delimitada que segue o fluxo abaixo, com aprovação humana nos pontos marcados.

## Começo de toda sessão

Na primeira mensagem de uma sessão sobre este repositório ou sobre trabalho no Pega (inclusive "como começo?", "acabei de clonar", ou um pedido de mudança), **carregue a skill `pega-preflight` antes de qualquer outra coisa**, a menos que o preflight já tenha sido concluído nesta sessão. Se `harness/local/env.local.yaml` não existir, o preflight pergunta uma vez (rótulo, host opcional e aplicação-alvo), mostra o conteúdo que vai gravar e só grava depois do "sim" da pessoa. Nunca pede nem grava credenciais. Não espere que a pessoa conheça skills, scripts ou a ordem dos passos: conduza você. Se o ambiente tiver pendências, o preflight segue com a skill `pega-setup-guiado`. Não delegue o preflight a subtarefas nem use canvas (`invoke_canvas_action`) ou ferramentas de memória do cliente, em nenhuma fase: o estado fica em `harness/local/setup-state.local.md`.

**Retomada de história em andamento.** Se a pessoa disser que quer continuar uma história ("Quero continuar a US-65", "pode seguir"), e `harness/local/setup-state.local.md` mostra o preflight concluído, **não repita o preflight**: não releia a skill `pega-preflight` nem refaça as checagens. Faça só a pergunta do host (abaixo), leia `specs/<id>/contexto.md` (se existir) e `specs/<id>/status.md` (e, se faltar, spec, plan e tasks), diga em duas linhas em que fase está e qual é o próximo portão, e execute **apenas o próximo passo**. Se o `status.md` não refletir os artefatos que existem, corrija o `status.md` primeiro e diga o que mudou. A pessoa não precisa saber o nome de skills nem de fases.

**Host em toda sessão nova (ADR-0009, 2026-11-18; ajuste 2026-11-28):** antes de qualquer chamada ao Pega em uma sessão nova (chat novo ou VS Code reaberto), confirmar o host. **Se `harness/local/env.local.yaml` já tem host, pergunte por AskUserQuestion com duas opções, "Sim, este host (<host>)" e "Outro"**; texto livre só se escolher "Outro" ou se não houver host configurado. Se o host confirmado não bater com o do MCP, parar. Antes da autenticação, informar o host do endereço de login. A leitura do arquivo local não substitui a confirmação.

**Perguntas com AskUserQuestion (ADR-0010, 2026-11-18):** toda pergunta à pessoa (host e rótulo, aplicação, branch nova ou reutilizar, ID de história, sim/não de gates) usa a ferramenta AskUserQuestion, com opções e a saída "Outro" para texto livre, uma pergunta por vez sempre que possível. Em cliente sem essa ferramenta, perguntar em texto. **Rótulos:** use "Sim, pode gravar" e "Não" (nunca True/False); com mais de duas opções, numere. Não pergunte a aplicação antes do login: a lista vem de `list-available-applications`.

## Como usar skills e ferramentas

- **Cada skill é lida uma vez por sessão.** Leu, aplicou. Não releia a mesma skill para "confirmar".
- **Skill descreve o procedimento; quem executa é você, chamando ferramentas.** Se o passo pede ler ou mudar algo no Pega, chame a ferramenta. Não carregue outra skill no lugar.
- **As ferramentas do Pega são deferidas.** Elas só ficam disponíveis depois de uma busca pelo nome exato: `list-skills`, `list-available-applications`, `switch-application-context`, `get-application`, `get-rule`, `list-rules`, `clear-application-alias`. Busque o nome e chame.
- **Regra de parada:** depois de três leituras de skill seguidas, sem nenhuma chamada de ferramenta e sem resposta à pessoa, pare e diga em uma frase o que falta.

## Fluxo

1. **Intake:** identificar a origem (Agile Workbench, Agile Studio, Blueprint ou pedido direto) e preservar o ID e os critérios de aceitação.
2. **Spec:** GitHub Spec Kit é **obrigatório** e a única fonte canônica de especificação, plano e tarefas. Nova spec só quando o mantenedor pedir um novo contexto de negócio, ou quando o agente perceber mudança de contexto e sugerir; pedido curto dentro do contexto atual mantém a spec e o plano ativos (decisão de 2026-11-16; "modo leve" descartado). Se os comandos `speckit-*` não existirem no seu cliente, pare no preflight e reporte (KI-018); não improvise spec, plano ou tarefas.
   - Antes do `speckit-specify` de toda spec nova, aplicar o gate de escolha de branch (`harness/gates/phase-gates.md`, seção "Gate de escolha de branch").
3. **Discovery:** confirmar aplicação e versão pelo Pega MCP, somente leitura.
4. **Plano de authoring:** apresentar regras, caminho de authoring e testes. **Parar e aguardar aprovação explícita.**
5. **Authoring (só depois do portão 3):** o `create-case` e o intake do ChangeRequest também são escrita no Pega: não crie CR nem branch antes do portão 3 aprovado por pessoa; antes dele só se registra a decisão de branch (nova ou reutilizar, e o ID). Escrever apenas dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e na branch associada a ele. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring (D1, 2026-11-16). Criar branch de authoring exige o "sim" explícito do mantenedor, em cada caso, informando o ID (D2). O agente não cria registro de branch: a branch nasce do intake do CR (flow `pzChangeRequestIntake_Flow`, passo `Create branch`, activity `pzCreateBranchForGenAI`), acionado por `perform-action` no assignment "Capture Change Request" com o `pyBranchID`. A data page `D_pxCreateBranchAndAddToTopApplication` não é usada (muda a preferência de branch do operador, KI-029). **E9 validado** (2026-11-16, PXC-6, LOCAL003): o intake registra a branch e a anexa à aplicação; o ruleset `<APP>_Branch_<ID>` nasce na primeira escrita de regra, não no intake (padrão verificado só na Core; em outra aplicação o nome é lido, não assumido). Gate: antes da primeira escrita, o ruleset ausente é esperado; depois, a regra deve cair no ruleset da branch, e se cair em base o agente para. Cada caso exige o "sim" explícito. Regra herdada do plugin 0.0.x, a confirmar no 0.2.2: o ID tem 3 a 16 caracteres, não começa com `px`, `py` ou `pz`, e branch, ruleset e versão usam o mesmo valor. O ID da branch vem da história, nunca do nome de uma classe.
6. **Testes:** criar e executar PegaUnit para cada tipo de regra suportado.
7. **Revisão:** entregar o resumo do ChangeRequest e **parar**. Nunca aprovar nem fazer merge.

## Dúvida técnica sobre o Pega

- Não inferir nem pressupor. Validar na fonte oficial (docs.pega.com, support.pega.com, community.pega.com, forums.pega.com, academy.pega.com) e no catálogo do runtime (`get-skill`, `list-skills`).
- **Consulte antes de perguntar, na ordem:** (1) catálogo do runtime (`search-skills`, `list-skills`, `get-skill`); (2) no máximo um `WebFetch` direto em página oficial, nunca Google nem página de busca; (3) sem resposta, "não verificado" e siga (ver `pega-discovery`, passo 11). A pessoa decide o que é de negócio ou de projeto; o que é comportamento da plataforma, a fonte responde.
- Citar a fonte (link, trecho) e o tipo: documentação oficial ou fórum/comunidade.
- Sem fonte: responder "não sei / não verificado", não agir sobre isso e levar a pessoa a decidir ou a consultar o agente interno da Pega.
- Observação de tela ou de leitura de regra é fato observado, não explicação de causa.

## Limites (resumo da constitution)

- **Tudo sempre na branch (regra do mantenedor, 2026-11-16):** toda escrita de regra vai só em ruleset de branch (`<APP>_Branch_<ID>`). Escrita em ruleset base (Core, Comp, Proc, BRC, qualquer versão) **nunca** é autorizada ao agente, nem com "sim" genérico. Se uma escrita cair em base, o agente para, informa o ruleset e a versão exatos e diz o que a pessoa apaga pela UI.
- **Receita principal de data object (verificada em Cidade, PXDO-2, 2026-11-16):** `create-case` (`Pega-Authoring-DataObject`) + `perform-action` em `pzCollectRuleDefaults` com o candidato (classe, label e campos). Exige a preferência de branch do operador ligada (LOCAL003). As regras (classe, propriedades, data pages, class metadata, data object, relatório da grade, views, Insight e a aba do Records Manager) nascem na branch. Escrita em base continua proibida ao agente. Detalhes em `harness/context/data-object-playbook.md`, seção "Receita principal".
- **Preferência de branch do operador:** antes de `create-case` de CR, o preflight confirma por leitura, no contexto da aplicação escolhida (`<APP>`), que `pyBranch` está vazio e `pyBranchDevToggle` = false. O CR copia a preferência na criação e ela tem precedência sobre o `pyBranchID` informado. Se não estiver limpa, o agente para e pede à pessoa que desligue "Branch development" na UI.
- Nunca aprovar nem fazer merge de branch pelo usuário.
- O agente nunca cria `Rule-RuleSet-Name`, `Rule-RuleSet-Version`, `Rule-RuleSet-Branch` ou `Rule-Admin-System-Settings`, nem trava, destrava, aprova ou mescla ruleset ou branch. Criar branch de authoring só pelo intake do CR, com o "sim" explícito de D2 e o ID informado.
- **Referências entre data objects são sempre pelo agente** (decisão do mantenedor, 2026-11-16): criar a propriedade de referência e as views pela skill `pega-data-reference`, não pedir à pessoa que adicione o campo pela UI. A verificação de formulário e persistência continua sendo da pessoa, na UI. Cada referência exige um "sim" da pessoa antes da escrita (ver `pega-data-reference`).
- Nunca aceite licenças ou termos de instalação em nome da pessoa. Não use `--accept-package-agreements`, `--accept-source-agreements` nem equivalentes por conta própria; liste os pacotes e suas licenças e peça o aceite explícito (por escrito, antes de rodar), ou deixe o instalador mostrar os termos. Não use `--silent` para esconder o instalador. Não altere políticas do sistema (por exemplo, a de execução do PowerShell) nem peça elevação sem aviso.
- **Este repositório é somente leitura para quem o usa.** Nunca commitar nem fazer push no repositório de origem do harness (o `origin` oficial). Cada pessoa trabalha no próprio repositório (fork ou repositório criado a partir deste) e só recebe atualizações do oficial. No preflight, confira `git remote -v`: se o `origin` for o oficial e o push não estiver bloqueado, avise e oriente a pessoa a bloquear o push e a configurar o repositório próprio. Não configure identidade de Git só para commitar aqui.
- Nunca guardar ou pedir tokens, senhas ou códigos de callback.
- Nunca assumir o ambiente Pega: cada pessoa usa o seu. Confirme o ambiente e a aplicação no preflight e não grave URLs de ambientes nem clientIds em arquivos versionados.
- Se OAuth, contexto da aplicação ou o caminho de authoring estiver indisponível: parar e reportar.
- **Contexto de authoring:** usar a aplicação do autor e do ChangeRequest e o access group dela. No início de cada fase, confirmar a aplicação atual (`list-available-applications` ou `get-application`) e informar. Se não for a do ChangeRequest, parar e avisar; não trocar alias sozinho, nem escrever em outra aplicação. Leitura pontual em outra aplicação só com a troca declarada e retorno ao contexto original. **Peça a autorização de leitura em outras aplicações uma única vez por sessão** (liste as aplicações que pretende ler, todas somente leitura) e restaure o contexto original ao final; não pergunte de novo a cada troca. Cada pergunta a mais cansa a pessoa: junte decisões do mesmo tema em uma só pergunta e deixe para a skill só o que é decisão dela.
- **Origem do MCP de autoria Pega:** para MCP de autoria Pega, usar sempre o plugin público (repositório público `pegasystems/infinity-ai-plugins`, plugin `infinity-authoring`). A instalação atual, de canal experimental interno da Pega (acesso por SSO), não é adotada. Para as demais referências, preferir fontes públicas, exceto o que já existe no repositório (Wicked e material já incorporado). Decisão do mantenedor, 2026-11-16.
- **Versão do plugin e ferramentas Pega:** sempre a versão pública mais recente (o que a Pega publica por último é a referência). Se a instalada estiver atrás, avisar e parar antes de qualquer escrita. Versões antigas (0.0.x, canal interno) são só histórico e para segurança/compliance. Decisão do mantenedor, 2026-11-16.

Texto completo: `harness/constitution.md`.

## Quando algo falhar

Antes de investigar do zero, carregue a skill `pega-troubleshoot`: ela consulta `harness/knowledge/INDEX.md` (problemas já resolvidos neste projeto) e aplica o diagnóstico e a correção registrados, sem pedir que a pessoa repita o que já foi descoberto. Corrija sozinho só o que a entrada marca como nível A; peça o "sim" nos passos B. Ao resolver um problema novo, proponha uma entrada nova na base.

## Registrar o que aprender, na hora

**Quem não é o mantenedor** (sem `HARNESS_MAINTAINER=1`, ou seja, o aluno) **não grava em `harness/knowledge/`, `harness/context/` nem em qualquer pasta versionada do harness.** Grave em `harness/local/aprendizados.local.md` (ignorado pelo Git), com a assinatura, o que foi observado e a fonte, e avise a pessoa em uma linha para levar o arquivo ao mantenedor. O texto abaixo vale para o mantenedor.

Ao descobrir algo que evitaria retrabalho no futuro (limite do MCP, comportamento da plataforma, decisão de projeto, armadilha, conflito entre fontes resolvido), registre **na hora**, sem esperar o fim da tarefa: um problema e sua correção vão em `harness/knowledge/` (entrada KI com assinatura, causa, diagnóstico, correção por nível, prevenção e verificação); um procedimento ou decisão vai no playbook ou no contexto correspondente em `harness/context/`, sempre com **como** e **por quê**. Registre só o que for relevante e verificado, marque o que for hipótese, e nunca grave host, URL, clientId, token ou nomes de pessoas. Avise a pessoa, em uma linha, do que foi registrado.

## Onde está o quê

- Spec Kit: comandos `speckit-*` (specify, clarify, plan, checklist, tasks, analyze) conduzidos pela skill `pega-speckit-flow`; instalação em `.specify/`. `speckit-implement` não escreve regras Pega. **Não rode `speckit-constitution`**: a constitution já existe e `.specify/memory/constitution.md` é gerada a partir de `harness/constitution.md` pelo sync; mudar a constitution é decisão do mantenedor e se faz em `harness/constitution.md`.
- Procedimentos: `harness/skills/<nome>/SKILL.md` (carregue só o que a fase pede).
- Papéis: `harness/agents/`.
- Contexto Pega e Infinity 26: `harness/context/` e `harness/apps/<app>/profile.md`. Para decidir o **tipo de regra** de qualquer authoring, leia `harness/context/pega-best-practices.md` (declarativo primeiro; Activity só por exceção justificada) e pesquise no catálogo do runtime (`list-skills`, `get-skill`) antes de propor; quem busca a informação é o agente, não a pessoa.
- Gates por fase: `harness/gates/phase-gates.md`.
- Estado da mudança: `specs/<id>/status.md`.

## Como editar este harness

Edite somente `harness/`, `AGENTS.md` e `scripts/`. Depois rode `./scripts/sync-harness.sh`. Os diretórios `.github/skills`, `.claude/skills` e `.agents/skills` são gerados.

## Ao responder sobre roteamento

Informe: fase, artefato, recurso escolhido, disponibilidade (sim, não, não verificado), efeito (leitura ou escrita) e próximo gate. Não afirme que um plugin ou MCP está instalado sem verificar no ambiente.

## Aprovação de escritas e estado (v0.3.2)

O estado do trabalho vive só em `specs/<pasta>/status.md`. O portão 3 exige nome e data de uma pessoa e aprova a lista de escritas por classe de risco (`authoring.approval` em `harness/local/env.local.yaml`: `tiered` por padrão, ou `each`). O agente declara qualquer mudança desde a aprovação; quem decide reapresentar é a pessoa. Dado de registro de data object é passo manual (o MCP não grava registro).
