# Constitution do Harness Pega Infinity 26

> Rascunho v0.1. Base: constitution do `brc_pega_sdd` (v1.0.0), ampliada com os princípios VIII a X. Aguarda decisão do mantenedor.

## Princípios

### I. Um registro SDD canônico
GitHub Spec Kit é a única fonte de especificação, plano e tarefas. Não manter artefatos canônicos paralelos em outro sistema.

### II. Confirmar o contexto Pega antes de orientar
Antes de qualquer orientação específica da aplicação, carregar a skill relevante e confirmar aplicação e versão do Infinity pelo Pega MCP. Parar se a autenticação ou o contexto estiver ausente ou ambíguo.

### III. Authoring somente via ChangeRequest
Todo create, update, withdraw ou block de regra ocorre dentro de um ChangeRequest (caso do tipo `PegaAccel-GenAI-ChangeRequest`) e da branch associada a ele. O `branchID` das escritas é o `pyBranchID` do ChangeRequest aprovado em Open-Authoring. O ID da branch é derivado da história, nunca do nome de uma classe. Nunca no ruleset base. A criação de uma branch de authoring exige autorização humana explícita, por caso, informando o ID. Regra herdada do plugin 0.0.x, a confirmar no 0.2.2: o ID tem 3 a 16 caracteres, não começa com `px`, `py` ou `pz`, e branch, ruleset e versão usam o mesmo valor. A branch nasce do intake do CR: `create-case` (`PegaAccel-GenAI-ChangeRequest`) em contexto Core e `perform-action` em `pyCaptureChangeRequest` com o `pyBranchID`. O agente não cria `Rule-RuleSet-Branch` nem aciona `D_pxCreateBranchAndAddToTopApplication`. E9 validado em 2026-11-16 (PXC-6, LOCAL003): o registro da branch foi criado e anexado à Core; o ruleset `Core_Branch_<ID>` nasce na primeira escrita de regra, não no intake. Antes da primeira escrita, o ruleset pode estar ausente; depois, a regra deve cair nele. Cada caso exige o "sim" explícito. Tudo sempre na branch: escrita em ruleset base nunca é autorizada ao agente, nem com "sim" genérico; se uma escrita cair em base, o agente para e informa o ruleset e a versão. Antes de criar um CR, a preferência de branch do operador deve estar limpa (o CR a copia e ela tem precedência sobre o `pyBranchID`). Antes de qualquer escrita, a branch deve existir e ser igual ao `pyBranchID` do ChangeRequest, confirmado por leitura do ChangeRequest (estado `Open-Authoring`) e do ruleset de branch; se a leitura não for possível, a condição é "não verificável" e a escrita para.

### IV. Autorização humana explícita
Apresentar o plano de authoring e aguardar aprovação antes de escrever. No estágio de revisão, apresentar o resumo e aguardar a decisão. Nunca auto-aprovar nem fazer merge. O agente nunca cria `Rule-RuleSet-Name`, `Rule-RuleSet-Version` ou `Rule-Admin-System-Settings`, nem trava, destrava, aprova ou mescla ruleset ou branch. A criação de branch segue a autorização do Artigo III.

### V. Testar o que é testável
Criar e executar um PegaUnit para cada tipo de regra autorada que o PegaUnit suporte antes de submeter o estágio de authoring. Se não for possível, parar e reportar.

### VI. Credenciais fora do repositório
GitHub e Pega OAuth são conexões individuais. Nunca guardar tokens, senhas, códigos de callback, URLs de ambientes pessoais ou clientIds em arquivos versionados, nem pedir que sejam colados no chat. O ambiente Pega é sempre o de quem está usando o harness (princípio XI).

### VII. Apenas o tooling relevante
Instalar só os plugins e MCPs que um fluxo concreto exige.

### VIII. Fonte única, vários agentes
Todo conteúdo do harness nasce em `harness/` e é projetado para GitHub Copilot, Claude Code e Codex. Adaptadores são gerados e nunca editados à mão. O Copilot é o alvo principal; nenhum recurso exclusivo de outra ferramenta entra no núcleo.

### IX. Enforcement em camadas
Nenhuma regra crítica depende só de instrução textual ou de um hook de uma ferramenta. As garantias ficam, em ordem de força: (1) permissões e credenciais do lado Pega, (2) proteções de Git e CI, (3) instruções e constitution, (4) hooks nativos como reforço.

### X. Contexto sob demanda e versionado
Carregar apenas o contexto exigido pela fase. Todo conhecimento de plataforma declara a versão do Infinity a que se aplica (hoje, 26).

### XI. Ambiente por pessoa
O harness é compartilhado e não fixa nenhum ambiente Pega. Cada pessoa informa e confirma o seu ambiente (rótulo e aplicação) no preflight, e o harness confere que o MCP está conectado ao ambiente declarado antes de qualquer discovery ou escrita. Dados do ambiente ficam em `harness/local/` (ignorado pelo Git).

### XII. Todo problema resolvido vira conhecimento
Problema enfrentado e resolvido é registrado em `harness/knowledge/` (assinatura, causa, diagnóstico, correção por nível de autonomia, verificação). Os agentes consultam essa base antes de investigar do zero e tratam sozinhos o que for seguro; passos que alteram configuração do usuário pedem confirmação, e credenciais, aprovação e merge nunca são automáticos. As entradas não contêm dados de ambiente, segredos nem dados pessoais.

### XIII. O harness é somente leitura para quem o usa
O repositório oficial do harness só recebe mudanças do mantenedor. Quem usa o harness trabalha em um repositório próprio (fork ou repositório criado a partir do oficial), recebe atualizações do oficial e nunca faz push nele. A garantia vem em camadas: permissões no GitHub (sem acesso de escrita para os usuários), push bloqueado no clone local e verificação no preflight; instruções ao agente sozinhas não bastam.

## Fluxo de trabalho

1. Acordar um resultado delimitado e critérios de aceitação.
2. Escrever e revisar spec, plano e tarefas antes de implementar.
3. Fazer o discovery no Pega por MCP e confirmar o contexto.
4. Escolher um fluxo de authoring determinístico quando existir; caso contrário, usar as skills de authoring do runtime.
5. Obter aprovação, confirmar que a branch existe e é igual ao `pyBranchID` do ChangeRequest aprovado, trabalhar só nessa branch e parar na revisão humana.
6. Validar manifests, referências, testes e tratamento de segredos antes de propor publicação.

## Governança

Esta constitution vale para todo agente, skill, workflow e contribuição. Mudanças exigem decisão explícita do mantenedor e atualização deste arquivo. A aprovação de um ChangeRequest não autoriza merge automático. A criação de branch de authoring exige autorização humana explícita por caso (Artigo III). E9 validado em 2026-11-16 (ver Artigo III): a branch nasce do intake do CR, com o "sim" explícito por caso.
