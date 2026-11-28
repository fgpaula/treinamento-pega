# KI-024: host ou URL do ambiente aparece em spec.md, plan.md ou outros artefatos versionados

- **Status:** resolvido
- **Aplica-se a:** todos os clientes; fase spec e plano
- **Fase:** spec
- **Observado em:** 2026-11

## Assinatura
`grep -rniE "https?://|pegademo|pegacloud" specs/` encontra o host do ambiente em `spec.md`, `plan.md`, `research.md` ou `status.md`.

## Causa
O agente copia o ambiente do preflight para a seção "Assumptions" da spec. Os artefatos de `specs/` são versionados, e a constitution (VI e XI) proíbe dados de ambiente em arquivos versionados.

## Diagnóstico (nível A)
`grep -rniE "https?://|\.pegademo|\.pegacloud" specs/ .specify/feature.json`.

## Correção
- **A (sozinho):** trocar o host por "ambiente da pessoa" ou pelo rótulo de `env.local.yaml`, e repetir o grep até não restar nada.

## Prevenção
Regra em `pega-speckit-flow` ("Nada do ambiente nos artefatos") e item (e) da autorrevisão de `pega-spec-to-authoring-plan`.

## Verificação
O grep acima não retorna nada.
