---
description: Criar uma migração Flyway versionada para um serviço
argument-hint: <servico> <descrição curta da mudança>
allowed-tools: Read, Write, Glob, Grep
---

Crie uma migração Flyway. Argumentos: $ARGUMENTS (primeiro token = serviço; o resto = descrição).

1. Leia `.claude/rules/flyway-migrations.md`.
2. Liste as migrações existentes do serviço e determine a próxima versão `n`. **Não** edite nenhuma migração existente.
3. Crie `V{n}__{descricao_em_snake_case}.sql` no diretório de migrações do serviço.
4. Respeite: sem referência a tabelas de outros serviços; expand/contract para mudanças destrutivas; `NOT NULL` com `DEFAULT`/backfill; constraints no banco; índices para FKs.
5. Se a mudança exigir alteração em entidade JPA/aggregate, liste o que muda, mas não altere sem eu pedir.
6. Mostre o SQL final e explique brevemente o impacto em rolling update/rollback.

Commit sugerido: `feat(<servico>): <descrição>` (ou `chore` se não houver mudança de comportamento).
