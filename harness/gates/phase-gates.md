# Gates de fase

Cada fase só termina quando o artefato de saída existe e o critério é verdadeiro. O estado é registrado em `specs/<id>/status.md`.

| Fase | Entrada | Artefato de saída | Critério de saída | Aprovação humana |
|---|---|---|---|---|
| 0. Preflight | Pedido | Relatório de preflight | MCPs autenticados, aplicação e versão confirmadas | não |
| 1. Intake | Origem da história | História com ID e critérios de aceitação | Critérios claros e testáveis | não |
| 2. Spec | História | `spec.md`, `plan.md`, `tasks.md` | Spec revisada, sem ambiguidades abertas | **sim** |
| 3. Discovery | Spec aprovada | Mapa de objetos e regras afetadas | Somente leitura; contexto confirmado | não |
| 4. Plano de authoring | Discovery | Plano: regras, caminho, testes | Plano completo: nenhum item "a definir"; cada regra com o degrau da escada de `pega-best-practices.md`; toda Activity justificada | **sim, antes de qualquer escrita** |
| 5. Authoring | Plano aprovado | Regras na branch ChangeRequest | Escrita só na branch; notas incrementais | não |
| 6. Testes | Regras autoradas | PegaUnit criados e executados | Testes verdes; bloqueios reportados | não |
| 7. Review pack | Testes | Resumo do ChangeRequest | Resumo completo e revisor independente consultado | **sim, decisão do humano** |
| 8. Encerramento | Decisão humana | Status final | Aprovação não faz merge automático | não |

## Portões humanos do Spec Kit (validação em cada passagem)

O Spec Kit gera artefatos; quem valida é uma pessoa, a cada passagem. Três portões, registrados em `specs/<id>/status.md` (seção Aprovações, colunas Quem e Data). O agente não avança para a etapa seguinte sem o registro.

| Portão | Etapas cobertas | A pessoa revisa | Libera |
|---|---|---|---|
| 1. Spec + Clarify | `speckit-specify`, `speckit-clarify` | Tabela de validação da spec (todas as linhas com Decisão), respostas do clarify, decisão de branch | `speckit-plan` |
| 2. Plan + Checklist | `speckit-plan`, `speckit-checklist` | Plano com a coluna "Existe hoje?", camada e reuso, resultado do checklist | `speckit-tasks` |
| 3. Tasks + Analyze | `speckit-tasks`, `speckit-analyze` | Tarefas com dependências e cada achado do analyze resolvido ou aceito por escrito | **Qualquer escrita no Pega** (a trava G1 confere este portão) |

Regras:
- O agente pede cada portão com `AskUserQuestion` ("Sim, aprovo" / "Não, ajustar"), mostrando o que há para revisar e onde está. Revisão é da tabela e dos pontos de decisão, não da pasta inteira.
- Quem aprova é uma pessoa de negócio ou técnica, nomeada: portões 1 e 2 pelo negócio ou analista; portão 3 pelo analista Pega. A coluna Quem nunca leva o nome do agente ou do modelo, e o agente não aprova por conta própria nem presume a resposta.
- Uma mudança de requisito depois do portão 1 reabre o clarify e invalida os portões seguintes.
- Limite honesto: o `status.md` é um arquivo que o agente também consegue editar. O controle forte é a aprovação ficar em commit ou revisão de PR da pessoa (camada Git/CI); a trava G1 e as regras de texto reforçam, mas não substituem isso.

## Gate de escolha de branch (antes do speckit-specify, toda spec nova)

Aplicar antes de qualquer `speckit-specify` de uma spec nova. Sem a resposta, o fluxo não avança para a especificação.

1. **Listar por leitura** (contexto da aplicação escolhida declarado; depois voltar ao contexto original):
   - (a) branches anexadas a cada aplicação visível (`pyBranchList` em `get-application` ou `list-available-applications`), com a aplicação;
   - (b) ChangeRequests em Open-Authoring (`list-cases` com `objClass` = `PegaAccel-GenAI-ChangeRequest`), com `pyBranchID`, rótulo, aplicação e dono;
   - (c) resíduos conhecidos: registro `Rule-RuleSet-Branch` sem ruleset (KI-031), marcados como não reutilizáveis.
   - Dizer que a lista é "o que o MCP mostra para o operador logado", sem afirmar que é a permissão exata.
2. **Perguntar: "branch nova ou reutilizar?"** Sempre pergunte com AskUserQuestion, mesmo que o pedido da pessoa mencione "nova"; a frase do pedido não substitui a resposta. Se a classe da história já está em ruleset de branch, cite essa branch como opção "reutilizar" (risco do KI-029 em branch nova).
   - Reutilizar: escolher um CR em Open-Authoring da lista; confirmar que a aplicação do CR é a da spec; avisar que a preferência de branch do operador tem de estar ligada nela (`pyBranch` e `pyBranchDevToggle`).
   - Nova: pedir o ID (3 a 16 caracteres, sem começar com `px`, `py` ou `pz`, sem reaproveitar resíduo; um ID com hífen, como `US-65`, é "não verificado" até a primeira leitura) e registrar que um CR novo será criado **depois do portão 3**. **Nesta etapa não crie ChangeRequest nem branch**: `create-case` e `perform-action` do CR são escrita no Pega e só acontecem com o portão 3 aprovado por uma pessoa (ver "Portões humanos"). O agente confere a preferência de branch limpa imediatamente antes desse `create-case`.
3. **Registrar a escolha** na spec e em `specs/<id>/status.md`. Sem a resposta, o fluxo não avança.

## Regras

- Escrita de referência entre data objects: um "sim" da pessoa por referência, informando branch, propriedade e as views (detalhes em `pega-data-reference`).

- Saltar uma fase não é permitido.
- **Gate de clarify (antes de aprovar o plano):** o `speckit-clarify` é obrigatório. Ele só deixa de ser obrigatório se a pessoa pedir explicitamente para pular. Ler o Pega ou o Blueprint não substitui o clarify: decisões de negócio (tipos, referências, picklists, campos de exibição, valores) são perguntadas à pessoa por `AskUserQuestion`, e as respostas são registradas no `spec.md` antes de a aprovação do plano ser pedida. Sem isso registrado, o plano não é apresentado para aprovação e nenhuma escrita de authoring começa. Origem: caso US-18034, 2026-11-19, em que decisões de negócio foram para o plano sem clarify.
- Falha em qualquer critério: parar e reportar o bloqueio.
- A aprovação do plano (fase 4) é registrada no `status.md` com data e autor antes de qualquer escrita. Com os portões humanos do Spec Kit, a escrita só começa depois do portão 3 (Tasks + Analyze) registrado.
- **Afirmação técnica sem fonte não vale como critério de saída.** Comportamento de regra, campo, mapeamento ou limite do Pega precisa de fonte citada (documentação oficial, suporte, comunidade ou skill do catálogo do runtime) ou ficar marcado como não verificado. Ver `AGENTS.md`, seção "Dúvida técnica sobre o Pega".

- **Gate de branch (antes de qualquer escrita de regra):** a branch de authoring existe e é igual ao `pyBranchID` do ChangeRequest aprovado em Open-Authoring. Como verificar: (1) `get-case-details` no ChangeRequest, lendo o estado (deve ser `Open-Authoring`) e o `pyBranchID`; (2) confirmar que a branch está anexada à aplicação `<APP>` (`list-available-applications`, `pyBranchList`). **Gate antes da primeira escrita de regra:** o ruleset `<APP>_Branch_<ID>` pode estar ausente; isso é esperado, porque ele nasce na primeira escrita de regra (verificado na Core em LOCAL003, 2026-11-16 16:28:38, mesmo com a chamada falhando; em outra aplicação é lido, não assumido). **Gate depois da primeira escrita:** confirmar com `get-rule` (`RULE-RULESET-NAME <APP>_Branch_<ID>`, `detail` full) que o ruleset existe e que a regra caiu nele; se a regra caiu em ruleset base, parar e informar o ruleset e a versão exatos; (3) registrar o resultado no `status.md`. Se a ferramenta não permitir essa leitura, registrar "não verificável" e parar. Regra herdada do plugin 0.0.x, a confirmar no 0.2.2: o ID tem 3 a 16 caracteres, não começa com `px`, `py` ou `pz`, e branch, ruleset e versão usam o mesmo valor.
- **Criar branch de authoring exige "sim" explícito por caso.** A branch nasce do intake do CR: `create-case` (`PegaAccel-GenAI-ChangeRequest`, no contexto da aplicação da branch) e `perform-action` em `pyCaptureChangeRequest` com o `pyBranchID`. O agente não cria registro de branch (`Rule-RuleSet-Branch`) e não aciona a data page `D_pxCreateBranchAndAddToTopApplication`, porque ela muda a preferência de branch do operador (KI-029). Um "sim" anterior não vale para outro caso. **E9 validado** (PXC-6, LOCAL003, 2026-11-16): o registro da branch foi criado e anexado à aplicação (na Core); o ruleset `<APP>_Branch_<ID>` nasce na primeira escrita de regra, não no intake (decisão D2).
- **Preferência de branch do operador (antes de `create-case` de CR):** confirmar por leitura, no contexto da aplicação escolhida (`<APP>`), que `pyBranch` está vazio e `pyBranchDevToggle` = false (`get-application` ou `list-available-applications`). Se não estiver limpa, **parar** e pedir à pessoa que desligue "Branch development" na UI. Motivo: o CR copia a preferência na criação e ela tem precedência sobre o `pyBranchID` informado (PXC-6).
  - **Se a leitura não expuser os campos** (verificado no Onboarding em 2026-11-26: `get-application` e `list-available-applications` não trouxeram `pyBranch` nem `pyBranchDevToggle`; `get-rule` com `pxRecordManagementPreferences` foi rejeitado por falta de prefixo `RULE-`/`DATA-`; `D_pxOperatorInfo` exige `pyUserIdentifier`, que não aparece nas leituras): **não presumir "limpa"**. (1) Marcar "não verificado" e pedir à pessoa, por AskUserQuestion, que confirme na UI do App Studio que "Branch development" está desligado para esta aplicação ("Sim, está desligado" / "Não, vou desligar"). (2) **Verificação posterior, obrigatória:** depois do `create-case` do CR, ler o `pyBranchID` do CR com `get-case-details` e comparar com o ID pedido. Se diferir, a preferência vazou (KI-032): parar, não escrever, reportar o CR e a branch criados e o que a pessoa apaga pela UI.
- **Tudo sempre na branch (regra do mantenedor, 2026-11-16):** toda escrita de regra vai só em ruleset de branch (`<APP>_Branch_<ID>`). Escrita em ruleset base nunca é autorizada ao agente, nem com "sim" genérico.

## Contexto de authoring (início de cada fase)

- **Regra:** usar a aplicação do autor e do ChangeRequest e o access group dela. No início de cada fase, confirmar a aplicação atual (`list-available-applications` ou `get-application`) e informar.
- **Se não for a do ChangeRequest:** parar e avisar. Não trocar alias sozinho, nem escrever em outra aplicação.
- **Leitura pontual em outra aplicação:** só com a troca declarada, e com retorno ao contexto original (`clear-application-alias` ou a aplicação de origem) confirmado.
- **Por quê:** a sessão do MCP fica numa aplicação por vez; sem confirmar o contexto, uma leitura ou escrita pode cair na aplicação errada.

## Portão de ruleset base (antes de passo manual ou authoring)

Vale para as fases 3 a 6 e para qualquer passo manual no Data Designer (ver `context/data-object-playbook.md`).

- **Versão base aberta não bloqueia authoring em branch.** Uma versão de ruleset base (Core, Comp, Proc, BRC, qualquer versão da pilha) aberta (`pyVersionSecure` = `false`) é registrada no relatório, sem bloquear a escrita na branch.
- **Qualquer destino base bloqueia.** Se uma escrita cair em ruleset base, o agente **para**, informa o ruleset e a versão exatos e diz o que a pessoa apaga pela UI. Não há autorização do agente para escrever em base, nem com "sim" genérico.
- **Leitura:** pela skill `pega-preflight`, passo 4a. Somente leitura.
- **Mapa de modularidade (pré-requisito de decisão de camada):** antes de qualquer decisão de camada, o passo 4a exige o mapa local (`harness/local/pilha-de-aplicacoes.local.md`) para a aplicação escolhida: built-ons, rulesets com versão e estado, herança de classes-base e inventário de classes de dados e data objects por aplicação. Sem o mapa, o preflight não libera decisão de camada. Só leitura; sem nome real de ambiente em regra versionada.
- **Quem decide sobre base:** a pessoa, fora do agente. O agente nunca trava nem destrava ruleset.
- **Por quê:** em 2026-11-15 a base `Core 01-01-02`, aberta, recebeu uma atualização de Localization (`label pyFieldLabels`) ligada ao trabalho de País (KI-029). Hipótese não verificada, ver KI-029.

## Gate de existência (antes de cada regra criada ou alterada; planejamento e authoring)

**Regra:** nenhuma regra é criada sem antes provar, por leitura, que ela não existe. Se existe, o agente **para** e não cria uma segunda.

1. **Chave exata:** `get-rule` com a chave completa (tipo, classe, nome, e versão do ruleset quando o tipo exige). Resposta "não encontrada" só vale para essa chave.
2. **Busca por nome e função:** `search` ou `list-rules` por classe, com e sem acento e em caixa diferente (ex.: `PessoaFísica`, `PessoaFisica`). A busca precisa considerar a pilha inteira (`ownership` = `stack`) **e os rulesets de branch**, não só a branch do CR (a classe de Pessoa Física da US-65 estava em `Onboarding_Branch_BP-1`).
3. **Comparar a solicitação com o que existe:** campo a campo (nome, tipo, referência), com o ruleset e a versão de origem. Registrar a tabela "existe / diverge / falta".
3a. **Igual não se copia (decisão do mantenedor, 2026-11-28).** Se o que existe já corresponde ao confirmado (tabela "existe / diverge / falta" sem divergência nem falta), a decisão é **reutilizar sem mudar**: nenhuma escrita, nenhuma cópia para a branch, nenhuma tarefa de authoring para essa regra. Só entra no plano, no `tasks.md` e na branch o que **diverge ou falta**. A opção "alterar o existente" só é oferecida com diff real; `copy-rule` para a branch é feito apenas para a regra que será alterada naquele passo, nunca para "carregar o modelo inteiro".
4. **Decidir com a pessoa, por AskUserQuestion:** reutilizar sem mudar; alterar o existente (mostrar o diff e a branch onde a alteração cai); ou criar com outro nome (justificar). Não há quarta opção. Sem a resposta, não escreve.
5. **Lista incompleta é "não verificado".** Se uma leitura deu timeout ou a busca foi parcial, o resultado é "não verificado" e bloqueia a criação. Nunca concluir "não existe" por falha de busca.
6. **Registrar no plano e no `status.md`** o resultado por regra (existe? onde? decisão). O plano sem essa coluna não é aprovável.

**Por quê:** criar uma classe ou regra que já existe gera duplicata, esconde a original na pilha e pode sobrescrever trabalho de outra branch. O erro é silencioso: o Pega aceita.

## Gate de camada (antes de qualquer criação de regra; fases 3 e 4)

Pré-requisito: o mapa de modularidade (`harness/local/pilha-de-aplicacoes.local.md`) precisa existir, atualizado para a aplicação de decisão, com built-ons, rulesets e estado, herança e inventário por camada. Sem ele, não há decisão de camada.

Aplicar antes de criar qualquer regra, em `pega-spec-to-authoring-plan` (plano, fase 3), `pega-data-object` e `pega-data-reference` (fase 4). Fontes e estado da pesquisa: `harness/context/arquitetura-de-camadas.md`.

0. **Mapa de modularidade antes de decidir (obrigatório):** o arquivo local `harness/local/pilha-de-aplicacoes.local.md` (não versionado) precisa existir e estar atualizado para a aplicação de decisão: built-ons (todos, na ordem), rulesets com versão e estado aberto ou fechado, cadeia de herança das classes-base e inventário de classes de dados e data objects por aplicação, com o que está lido e o que está não verificado. Sem esse mapa, não há decisão de camada. Gerar ou atualizar pela leitura do servidor (`get-rule` full das aplicações e das classes) antes de perguntar. Não gravar nomes reais de ambiente em regra versionada; o mapa fica só no arquivo local.
1. **Ler a pilha da aplicação** (`get-application` ou `list-available-applications`, somente leitura) e as classes de cada camada da pilha, com a aplicação de origem de cada uma.
2. **Procurar objeto equivalente em camada inferior** da pilha (`search` ou `list-rules` com `ownership` = `stack`), para o mesmo nome e a mesma função. Registrar o que achou, ou "nada encontrado".
3. **Decidir por objeto**: reusar, estender ou criar na camada da aplicação. Cada decisão tem justificativa e fonte (trecho ou página da `arquitetura-de-camadas.md`, ou "não verificado").
4. **Aprovar no plano.** A decisão de camada entra no plano de authoring e é aprovada com o plano, antes de qualquer CR.
5. **Se a camada certa for outra aplicação**, a decisão vem **antes** do CR e da branch. Não criar o CR nem a branch na aplicação errada para resolver depois.
6. **Convenção do projeto** (qual camada leva o quê): colher pela seção "Coleta da convenção de camadas" abaixo. Não presumir.


**Por quê:** a pilha achatada decide qual regra vale (a mais inferior prevalece em duplicata, segundo o trecho de suporte). Criar um objeto que já existe embaixo gera duplicata e confusão de origem.

### Coleta da convenção de camadas (chamado pelo gate de camada)

Arquivo: `harness/local/convencao-de-camadas.local.md` (local, não versionado). Fontes das opções: o mapa `harness/local/pilha-de-aplicacoes.local.md` e as páginas em `harness/context/arquitetura-de-camadas.md`.

1. **Se o arquivo existir:** ler, mostrar um resumo das decisões (com a data de gravação) e confirmar em um clique com AskUserQuestion: "Esta convenção continua valendo?", opções "Sim" e "Não, quero revisar". Se "Não", seguir para a coleta abaixo, e substituir o arquivo só após novo "sim".
2. **Se não existir:** perguntar ao mantenedor, **uma pergunta por vez**, por AskUserQuestion (ADR-0010). Cada pergunta tem a opção recomendada primeiro, marcada "(Recomendada)", com o motivo na descrição, e a opção "Não decidido".
   - **P1. Papel da Core ("BRC Core")**: Organization (recomendada: a ECS v5, página ativa, lista Organization como camada, e a Core tem classes de dados compartilhados, como Customer, Account e Card); Enterprise leve (termo de Application structure v6 e Modular architecture v1, ambas ativas: camada enxuta só com ativos compartilhados); Implementation; Não decidido. Diverge: a ECS v5 não usa "Enterprise leve" e a Application structure v6 não usa "Organization". O conteúdo que descreve a Organization vem da ECS v1, arquivada, e não foi confirmado na v5. Não verificado: qual nome o Infinity 26 adota.
   - **P2. Onde ficam data objects novos**: Core, para dado de referência compartilhado (recomendada: ECS v1 põe dados corporativos na Organization, e a Core é a camada compartilhada do mapa); Aplicação de negócio (na branch do CR); Não decidido.
   - **P3. Onde ficam case types**: só em aplicações de negócio (recomendada: a página Modular v1 diz que módulos normalmente não têm case types, e no mapa só a Proc tem tipos de caso); em módulos reutilizáveis (a página Specialization v3 admite um ou dois case types em módulo); Não decidido.
   - **P4. Papel da Comp ("Componentes")**: módulo de reuso (recomendada: não tem case types e é dependida pela Proc, como descreve a página Modular v1); framework (ECS v1); Não decidido.
   - As demais dúvidas da lista do mapa (Constellation, divisão, unidade, versão 01-01-02) ficam **não decididas** se o mantenedor não souber, sem pergunta extra.
3. **Depois das respostas:** mostrar o resumo completo e pedir o "sim" de gravação por AskUserQuestion. Só depois do "sim", gravar `harness/local/convencao-de-camadas.local.md` com a data de hoje, a pergunta, a resposta, a fonte usada (mapa e página) e o status (decidido ou não decidido).
4. **Sem convenção gravada, o gate não libera decisão de camada.** O agente pode criar o plano com "a definir" apenas para os itens não decididos, e nunca cria regra nesses itens.

Limites: sem commit; sem escrita no Pega; a convenção não é presumida a partir de outra aplicação ou de outro projeto.

## Portão 3 e escrita no Pega (v0.3.2)

- A aprovação precisa de Quem (pessoa) **e** Data; em Observação, a versão aprovada (número de escritas e data do `tasks.md`).
- A linha "Dados necessários no ambiente" do `status.md` não pode estar `pendente`.
- O checklist é mostrado como "X de Y"; a pessoa sabe quando o X é zero.
- O portão aprova a lista de escritas com a classe de risco de cada uma. Em `tiered`, o lote de baixo risco tem um "sim" e para no primeiro desvio; risco individual pede "sim" por escrita; ruleset base é proibido.
- Mudança depois da aprovação (lista, chave, dependência, objeto de outra história, escopo): o agente declara o delta e a **pessoa** decide se reapresenta o portão.
