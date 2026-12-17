---
description: Gerar o esqueleto DDD de um novo microsserviço do monorepo
argument-hint: <nome-do-servico: iam|compras|estoque|pcp|recebimento-expedicao|roteirizacao|gateway>
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls:*), Bash(git status)
---

Crie o esqueleto do microsserviço `$ARGUMENTS` em `services/$ARGUMENTS/`.

**Antes de escrever:**
- Confirme que o nome é um bounded context do HLA §3.1. Se não for, pare e pergunte.
- Se `services/$ARGUMENTS/` já existir, pare e avise.
- Build tool é **Gradle** (Kotlin DSL) em build multi-projeto na raiz, com wrapper `./gradlew`. Spring Boot 4.x estável mais recente (consulte `https://start.spring.io/metadata/client` e fixe a versão em `gradle/libs.versions.toml`; Java 25). Se faltarem, crie `settings.gradle.kts`, o wrapper e `gradle/libs.versions.toml` na raiz (**peça confirmação** antes de criar arquivos de raiz) e inclua o módulo com `include(":services:$ARGUMENTS")`. Se não houver serviço de referência, **peça confirmação apenas do pacote base** (ex.: `com.empresa.radar.{servico}`).

**Gere:**
- Pacotes `domain`, `application`, `infrastructure`, `interfaces` (veja `.claude/rules/backend-ddd.md`).
- `services/$ARGUMENTS/build.gradle.kts` usando só `libs.*` do version catalog (sem versão literal) e `dependencyLocking` ativo.
- Configuração Spring com Actuator (health), perfil local e datasource PostgreSQL próprio (database per service).
- Diretório de migrações Flyway com `V1__create_schema.sql` mínimo.
- Teste de arquitetura que valida a direção das dependências entre camadas.
- `Dockerfile` em `infra/docker/` e entrada no `docker-compose.yml` (sem segredos reais).
- OpenAPI inicial em `docs/architecture/`.

Não implemente regras de negócio: só a fundação. O `build.gradle.kts` deve habilitar os comandos do contrato da seção "Comandos" do `CLAUDE.md` (`test`, `check` com testes de integração via Testcontainers, `flywayInfo/flywayMigrate` lendo `RADAR_DB_URL/USER/PASSWORD`, `bootRun` com perfil `local`, `bootJar`). Ao final, rode `./gradlew :services:$ARGUMENTS:check` e relate o resultado; divergências do contrato devem ser corrigidas no scaffold ou apontadas. Commit sugerido: `feat($ARGUMENTS): scaffold do serviço`.
