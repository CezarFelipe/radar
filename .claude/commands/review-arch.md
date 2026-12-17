---
description: Revisar o diff atual contra as regras de DDD, Flyway, segurança e escopo do Radar
argument-hint: [branch ou caminho opcional]
allowed-tools: Read, Grep, Glob, Bash(git diff:*), Bash(git status), Bash(git log:*), Agent
---

Revise as mudanças atuais antes do PR. Escopo: $ARGUMENTS (se vazio, `git diff` contra `develop`; se `develop` não existir, contra a base disponível).

Delegue ao subagente `architecture-reviewer` e consolide o relatório com:

- **Violações bloqueantes** (arquivo:linha, regra violada, correção sugerida): dependências de camada, `domain` com Spring/JPA, join/acesso entre bancos de serviços, edição de migração Flyway existente, segredo versionado, falta de auditoria em operação crítica, evento sem idempotência.
- **Alertas**: testes ausentes, contrato OpenAPI desatualizado, UI sem tratamento mobile/desktop, fora do escopo da V1.
- **Conformidade de commits**: mensagens seguem Conventional Commits (`feat`, `chore`, `docs`, `test`)?
- **Documentação**: HLA/README/ADR precisam de atualização?

Somente leitura: não corrija nada, apenas reporte. Se não houver diff, diga isso.
