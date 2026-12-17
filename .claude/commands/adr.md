---
description: Redigir um ADR (Architecture Decision Record) em docs/architecture/adr/
argument-hint: <título da decisão>
allowed-tools: Read, Write, Glob, Grep
---

Crie um ADR para: $ARGUMENTS

1. Liste `docs/architecture/adr/` e use o próximo número `NNNN` (4 dígitos). Crie o diretório se não existir.
2. Arquivo: `docs/architecture/adr/NNNN-titulo-em-kebab-case.md`, em pt-BR, com: **Status** (Proposto), **Data**, **Contexto**, **Decisão**, **Alternativas consideradas**, **Consequências** (positivas e negativas).
3. Referencie as seções do HLA/Visão afetadas. Se a decisão contradiz o HLA, diga explicitamente e proponha o ajuste no HLA.
4. Não invente fatos: o que não for conhecido entra como "Questão em aberto".

Commit sugerido: `docs: adr NNNN <título>`.
