---
paths:
  - "services/**/db/migration/**"
  - "services/**/*.sql"
---

# Regras de migrações Flyway

- Nome obrigatório: `V{n}__{descricao}.sql` (dois underscores, descrição em `snake_case`). `n` sequencial dentro do serviço: confira a última versão existente antes de criar.
- Migração já commitada é **imutável**. Para corrigir, crie uma nova versão. Nunca renomeie, edite ou apague.
- Toda alteração de schema e carga inicial passa por Flyway; nada de `ddl-auto` ou scripts manuais.
- Uma migração por serviço, dentro do schema do próprio serviço. **Nunca** referencie tabelas de outro serviço (sem FK, view ou join cross-service).
- Mudanças destrutivas (drop de coluna/tabela, mudança de tipo) usam o padrão expand/contract em migrações separadas, para permitir rolling update e rollback no K8s.
- Novas colunas `NOT NULL` em tabelas existentes exigem `DEFAULT` ou backfill na mesma migração.
- Crie índices para FKs e para colunas usadas em filtros frequentes (ex.: item, lote, almoxarifado).
- Tabelas de auditoria e saldos de estoque preservam integridade ACID: constraints (`CHECK`, `UNIQUE`, `FOREIGN KEY`) no banco, não só na aplicação.
- Valide localmente contra PostgreSQL via Docker Compose antes de abrir PR.
