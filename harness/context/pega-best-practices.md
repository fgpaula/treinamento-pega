# Boas práticas de authoring Pega (Infinity 26)

Versão da plataforma: 26. Base de decisão do **plano de authoring** (fase 4) e do authoring (fase 5). Origem: princípios gerais de Pega, alinhados à instruction `pega-best-practices` do acervo Wicked (adaptada; revisar licença antes de publicar).

## Regra de ouro: declarativo primeiro, Activity só por exceção

Em Pega moderno, **Activity é exceção**, não padrão. Antes de propor qualquer Activity, percorra a escada abaixo e pare no primeiro degrau que resolve.

| Necessidade | Preferir | Evitar |
|---|---|---|
| Mapear ou preencher dados | Data Transform | Activity com Property-Set |
| Condição de negócio | When rule | Condição embutida em Activity |
| Decisão por regras | Decision Table, Decision Tree, Decision Map | Activity com if/else |
| Validar dados | Regras de validação (Validate) e obrigatoriedade na propriedade | Activity que valida |
| Cálculo reativo | Declare Expression | Activity recalculando |
| Cálculo reutilizável | Função (Function) | Activity |
| Acesso a dados | Data page (com escopo e atualização adequados) | Obj-Browse, Obj-Open ou chamada direta em Activity |
| Consulta e listas | Report Definition ou data page com fonte de dados | Obj-Browse em Activity |
| Ciclo de vida e passos | Case type, etapas, flows e ações | Activity orquestrando fluxo |
| Cadastro simples de dados (data object) | Recursos nativos do data object e do Constellation (chaves, unicidade, relacionamentos) | Regra procedural customizada |

## Quando uma Activity é aceitável

Só quando **não existe alternativa declarativa nem recurso nativo** que cubra o requisito. Nesse caso o plano de authoring DEVE trazer, para cada Activity:

1. o requisito (FR) que a exige;
2. as alternativas declarativas consideradas e por que não servem;
3. como ela é testada (PegaUnit) e como é chamada (qual regra a dispara).

Sem essas três linhas, o plano não está completo e não pode ser aprovado. Java em Activity só com decisão explícita do mantenedor.

## Outras diretrizes

- Siga o layering da aplicação e a resolução de regras; nomes significativos e consistentes com as classes existentes (descobertos no discovery, somente leitura).
- Use recursos nativos antes de construir algo customizado; reaproveite o que o discovery encontrar.
- Acesso a dados sempre por data pages; defina escopo e atualização; não carregue na clipboard mais do que o necessário.
- UI: Constellation, dirigida por metadados e configurável; sem UI customizada sem requisito.
- Todo requisito testável tem PegaUnit; o que não é testável por PegaUnit (por exemplo, criação de classes pelo Data Designer) vira teste manual descrito no plano.
- Segurança: menor privilégio, validar entradas externas, não gravar segredos.

## O que o agente deve fazer

1. Ler este arquivo antes de montar o plano de authoring.
2. Para cada regra proposta, indicar o degrau da escada em que parou.
3. Se propuser Activity, incluir a justificativa de três linhas e destacar o item para o aprovador.
4. Se achar que o requisito só se resolve com Activity, parar e perguntar antes de seguir.
