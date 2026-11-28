# Convenções Pega (Infinity 26)

## Branch ID do ChangeRequest (proposta, a aprovar)

- 3 a 16 caracteres; não pode começar por `px`, `py` ou `pz` (sem distinção de maiúsculas).
- Derivado da história, nunca do nome de uma classe. Formato sugerido: `<APP>-<nº da história>` abreviado (ex.: `ORD-1234`).
- Confirmado com o usuário antes de criar o ChangeRequest.

## Tipo de regra

Declarativo primeiro; Activity só por exceção justificada. Escada de decisão e requisitos do plano em [`pega-best-practices.md`](pega-best-practices.md).

> Demais convenções a preencher na Parte 3: nomenclatura de regras, layering de aplicação, ruleset e versão, padrões de Case Type, Data Page e integração.
