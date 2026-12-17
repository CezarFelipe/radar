---
description: Planejar uma feature ou mudança multi-arquivo/multi-serviço sem alterar código
argument-hint: <descrição da feature ou mudança>
allowed-tools: Read, Grep, Glob, Agent
---

Planeje: $ARGUMENTS

**Não edite arquivos.** Este comando só produz um plano. Idealmente execute em plan mode.

1. Leia `CLAUDE.md`, os trechos relevantes de `docs/business/product.vision.md` e `docs/architecture/hla.md`, e as regras de `.claude/rules/` aplicáveis.
2. Se houver código existente envolvido, delegue o mapeamento ao subagente `codebase-explorer`.
3. Identifique: bounded contexts afetados, aggregates/eventos de domínio, migrações Flyway, contratos OpenAPI, impacto no frontend e fase do roadmap.
4. Aponte conflitos com Visão/HLA e itens fora do escopo da V1.
5. Entregue o plano com:
   - **Objetivo e critérios de aceite**
   - **Passos ordenados**, cada um com arquivos a criar/alterar e camada DDD
   - **Riscos e decisões em aberto** (perguntas para o usuário, não suposições)
   - **Estratégia de testes**
   - **Commits sugeridos** (Conventional Commits)
6. Pare e aguarde aprovação antes de qualquer implementação.
