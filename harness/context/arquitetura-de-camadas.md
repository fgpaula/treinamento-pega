# Arquitetura de camadas: o que a Pega recomenda e o que a Proc tem

Estado: 2026-11-18. Leitura de páginas da Academy com ferramenta de leitura direta (HTTP 200, texto completo, em três lotes). Os resumos abaixo são do agente de leitura, conferidos pelas afirmações pedidas. Não há citação longa: cada recomendação traz uma citação curta ou paráfrase marcada. Convenção do projeto: não definida aqui; deve ser perguntada ao mantenedor no gate de camada (`harness/gates/phase-gates.md`, por AskUserQuestion).

## 1. Páginas lidas

| # | Página (URL) | Título e versão | Estado da página | Camadas citadas |
|---|---|---|---|---|
| A | academy.pega.com/topic/enterprise-class-structure/v5 | Enterprise Class Structure, v5 | ativa | Implementation, Unit, Division, Organization, Pega Platform (nessa ordem); Unit e Division são opcionais |
| B | academy.pega.com/topic/enterprise-class-structure/v1 | Enterprise Class Structure, v1 | **arquivada** ("não é mais atualizado") | Pega Platform, Organization, Division, Framework, Implementation (sem Unit como camada própria) |
| C | academy.pega.com/module/organizing-applications-enterprise-class-structure/v1 | Organizing Applications with Enterprise Class Structure, v1 | módulo ativo, "Pega Platform '26" | Implementation, Unit, Division, Organization, Pega Platform (só no objetivo de aprendizagem) |
| D | academy.pega.com/topic/application-structure/v6 | Application structure, v6 | ativa | Enterprise Layer, Module Layer, Application Layer |
| E | academy.pega.com/module/application-structure-design/v1 | Application structure design, v1 | **arquivada** (Platform '23; aponta para v2 e v3) | não nomeia camadas |
| F | academy.pega.com/topic/application-inheritance/v1 | Application inheritance, v1 | aviso de versão; aponta para v2 | Pega Platform layer (demais camadas da figura não lidas como texto) |
| G | academy.pega.com/topic/modular-architecture-and-enterprise-reuse/v1 | Modular architecture and Enterprise reuse, v1 | ativa | Innovation applications, Business applications, Modular applications, Enterprise layer, Pega Platform (figura); Module application layer |
| H | academy.pega.com/topic/specialization-design-considerations/v3 | Specialization design considerations, v3 | ativa (a página sugere a v6) | Enterprise (Org/Div/Unit), Division, Production Apps Layer, framework layer (7.2 e antes), Situational Layer Cake |
| I | academy.pega.com/node/102296 | título observado: **Modular reuse architecture** | sem versão na URL | Enterprise Layer, Division Layer, Application Layer, Implementation Layer |
| J | docs.pega.com/.../designing-app-reuse-extension | — | **não lida** (página vazia sem JavaScript) | — |

Observação sobre a página I: o pedido a tratava como "Situational Layer Cake". O título observado é "Modular reuse architecture"; "Situational Layer Cake" é uma seção dela. Registrado como divergência de nome.

## 2. Recomendações por página

**A (ECS v5).** Qualquer regra em uma camada ECS pode ser compartilhada entre aplicações. Division e Unit são opcionais, e Unit só existe se Division estiver habilitada. Citação: "Typically, a lead system architect (LSA) designs the ECS." Confirmação pedida: a lista de cinco camadas, nessa ordem, está confirmada pela página.

**B (ECS v1, arquivada).** Organization guarda lógica de negócio corporativa (propriedades padrão, decision tables, regras de nível de serviço) e dados corporativos (classes e conectores). Division é nível intermediário opcional, para reuso por divisão. Framework contém ativos que podem ser estendidos; Implementation define a aplicação customizada para uma divisão ou linha de negócio. A página diz que a separação é relativa: a mesma aplicação pode ser Implementation para uma divisão e Framework para outra.

**C (módulo ECS v1, Platform '26).** Organiza ativos para reuso máximo, com requisitos corporativos e de divisão. Lista as responsabilidades das cinco camadas, sem detalhar. Remete ao tópico ECS v5.

**D (Application structure v6).** Indicadores para separar aplicações: resultados de negócio distintos, modelos de dados ou integrações não compartilhados, personas diferentes, fluxos de valor independentes (orientação, não regra). Módulos reutilizáveis alinhados a entidades de negócio, integrações ou utilitários. Citação: "Keep the Enterprise Layer lightweight, containing only shared assets". Business applications na camada de cima, referenciando módulos como built-on. Confirmação pedida: Enterprise leve, confirmado; "módulos de data object, integração e utilitário" como tipos nomeados, só parcialmente (a página fala em entidades, integrações e utilitários); case types fora dos módulos, **não consta**; regras Final com Configuration Sets, **não consta**.

**E (Application structure design, arquivada).** Objetivos: identificar camadas necessárias; quando usar Framework ou Implementation; built-on applications para reuso modular. Não nomeia camadas. Arquivada para Platform '23.

**F (Application inheritance, v1).** Reuso por hierarquia de classes (ECS): qualquer regra em uma camada ECS pode ser compartilhada. Exemplo de multi-tenant com um produto. Camada citada: Pega Platform, com conteúdo integrado. Demais camadas da figura não lidas como texto.

**G (Modular architecture v1).** Regras agrupadas em Modules para reuso. Módulo é "a self-contained application" que entrega capacidade de negócio, integração ou utilitário. Enterprise layer "stays lightweight", com assets compartilhados. Confirmação pedida: Enterprise leve, **confirmado**; módulos de data object, de integração e utilitário, **confirmado** (Data object Module, Integration Module, Utility Module); case types fora dos módulos, **confirmado** (citação: "Modules usually do not include Case Types because Case Types align with specific workflows"); regras Final com Configuration Sets, **confirmado** ("mark most Rules in a Module as Final"; "Use Configuration Sets to support behavior that requires customization").

**H (Specialization v3).** Specialization layer não precisa ser específica de um tipo de aplicação. Circumstancing, pattern-inheritance e modelagem de dados podem eliminar a necessidade dela. Uma specialization layer pode ter várias built-on. Módulos coesos, com propósito único. Citação: "avoid repeating the same application on the same path". Afirma que um módulo "might only encompass one or two reusable case types" (**diverge de G**).

**I (node 102296, título "Modular reuse architecture").** Princípios: Interoperable, Updateable, Configurable, Modular, Governed. Citação: "Avoid large, monolithic layers that are hard to maintain." Camadas: Enterprise, Division, Application e Implementation. Diz que a estrutura permite mudanças em camadas superiores sem afetar as inferiores.

## 3. Divergências entre as páginas

1. **Número e nome de camadas.** ECS v5 (A) tem cinco camadas com Unit. ECS v1 (B) tem cinco com Framework e sem Unit. Application structure (D) tem três: Enterprise, Module, Application. Modular architecture (G) tem a figura Innovation, Business, Modular, Enterprise, Pega Platform. Node 102296 (I) tem quatro: Enterprise, Division, Application, Implementation.
2. **Case types em módulos.** G diz que módulos normalmente não contêm case types. H diz que um módulo pode ter um ou dois case types reutilizáveis. Não resolvido pelas páginas.
3. **Versão.** B e E estão arquivadas. A e C são as ativas, e C diz "Pega Platform '26".

**Qual vale para o Infinity 26.** A versão mais aderente é a ECS v5 (A), porque o módulo ECS v1 (C) que a referencia é marcado como "Pega Platform '26". Isso é indício, não confirmação direta da versão do Infinity 26. Para o tratamento de case types em módulos, a página G (ativa) é a mais atual entre as que tratam do assunto, mas a divergência com H não foi resolvida. **Não verificado** qual dessas leituras vale para o Infinity 26.

## 4. Comparação com a pilha real da Proc

Pilha observada (verificada em leitura de aplicação e de regras de ruleset): aplicação **Proc 01.01.01** ("Processos Core"), que depende de **Comp 01.01.01** (Componentes). A pilha inclui também **Core 01.01.01** ("BRC Core"), **Constellation 01.01** e **PegaRULES 8** ("Pega Platform"). Todas as camadas têm `pyLayerClassification` = `Standard`, exceto PegaRULES, que é `PegaPlatform`. Ruleset de Proc exige Comp 01-01-02, Core 01-01-02, BRC 01-01-01 e Constellation 01-01-01 (divergente da pilha, ver abaixo).

| Camada da pilha (observada) | Camada descrita nas páginas | Bate? |
|---|---|---|
| PegaRULES 8 ("Pega Platform") | Pega Platform (A, B, C, F, G) | **Bate** no nome e na função. |
| Core 01.01.01 ("BRC Core") | Organization (B, A, C) ou Enterprise (D, G, H, I) | **Não verificado**: o nome "BRC Core" não diz em qual camada ela cai. Não presumo Organization. |
| Comp 01.01.01 ("Componentes") | módulo de reuso (G) ou Framework (B) | **Parcial**: funciona como reuso de componentes, mas a página não diz qual camada ela é. |
| Proc 01.01.01 ("Processos Core") | Implementation (A, B, C) ou Application (D, I) | **Parcial**: é a aplicação de negócio no topo da pilha, o que bate com Implementation/Application. Não confirmei o nome da camada. |
| Constellation 01.01 (UI) | nenhuma das camadas descritas | **Não bate**: nenhuma página lida descreve uma camada de UI. |
| Division e Unit | Division e Unit (A, B, C) | **Não bate**: não há aplicação de divisão nem de unidade na pilha da Proc. Pode ser que não existam; não verificado. |

Divergências internas da pilha, observadas e não resolvidas:
- Proc exige Comp e Core 01-01-02; a pilha tem 01.01.01. Já registrado no backlog do ROADMAP (item 3, mapeamento de versão).
- O `pyLayerClassification` `Standard` não aparece em nenhuma página lida. Não sei o que o campo significa para a camada de reuso.

**Resumo:** bate a camada de plataforma (PegaRULES) e a ideia de aplicação de negócio no topo. Não batem a camada de UI (Constellation) e a ausência de divisão ou unidade. Não consigo dizer qual camada é Core e Comp sem a convenção do projeto, que é pergunta ao mantenedor.

## 5. O que não foi verificado

- Página J (docs.pega.com, designing-app-reuse-extension): não lida, por ser renderizada por JavaScript. Precisa de navegador.
- A figura de camadas de F (ECS) não foi lida como texto.
- Qual versão de ECS vale para o Infinity 26, em definitivo.
- Se Core, Comp e BRC correspondem a Organization, Division ou Implementation no projeto.
- O significado de `pyLayerClassification` `Standard`.
- Se a pilha da Proc tem ou não camadas de Division e Unit em outra aplicação.
- Se case types podem ficar em módulos reutilizáveis (divergência entre G e H).
