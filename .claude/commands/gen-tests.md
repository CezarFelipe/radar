---
description: Escrever testes para um alvo (classe, caso de uso ou componente) seguindo as camadas do Radar
argument-hint: <caminho ou nome do alvo>
allowed-tools: Read, Write, Edit, Glob, Grep, Agent
---

Escreva testes para: $ARGUMENTS

Delegue ao subagente `test-writer`. Requisitos:

- Domínio: testes unitários puros, sem Spring nem banco.
- Casos de uso: testes com repositórios substituídos por dublês.
- Persistência: testes de integração com PostgreSQL real (Testcontainers), nunca H2.
- Frontend: testes de componente; E2E para fluxos críticos de recebimento/expedição.
- Cubra caminho feliz, bordas de negócio (saldo insuficiente, lote vencido, divergência de conferência etc.) e idempotência de eventos.
- Não altere código de produção. Se achar um bug, reporte em vez de corrigir.
- Rode os testes criados e informe o resultado real. Se o comando de teste não estiver documentado no `CLAUDE.md`, descubra-o no build do serviço e sugira registrá-lo.

Commit sugerido: `test(<escopo>): ...`.
