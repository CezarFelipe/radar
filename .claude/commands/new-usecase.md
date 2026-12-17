---
description: Gerar boilerplate DDD de um caso de uso (domain, application, infrastructure, interfaces)
argument-hint: <servico> <CasoDeUso> [descrição]
allowed-tools: Read, Write, Edit, Glob, Grep
---

Gere o boilerplate de um caso de uso. Argumentos: $ARGUMENTS.

1. Leia `.claude/rules/backend-ddd.md` e um caso de uso já existente no serviço para copiar o estilo. Se não houver nenhum, siga as regras e avise.
2. Crie, por camada:
   - `domain`: aggregate/value objects/eventos necessários e interface de repositório (sem Spring/JPA).
   - `application`: caso de uso + DTOs de entrada/saída, transação demarcada.
   - `infrastructure`: implementação do repositório e mapeamento JPA (e migração Flyway **via `/new-migration`**, se houver schema novo).
   - `interfaces`: controller REST, validação de entrada e atualização do OpenAPI.
3. Gere testes: unitário do domínio (sem Spring) e do caso de uso; integração com PostgreSQL real se tocar persistência.
4. Operações críticas (estoque/compras/expedição): inclua trilha de auditoria. Efeitos entre serviços: Domain Event + consumidor idempotente.
5. Não implemente regra de negócio que eu não tenha descrito: deixe `TODO` explícito e liste as dúvidas.

Commits sugeridos: `feat(<servico>): ...` e `test(<servico>): ...`.
