---
paths:
  - "services/**/*.java"
  - "services/**/build.gradle*"
  - "settings.gradle*"
  - "gradle/libs.versions.toml"
---

# Regras de backend (Java 25 + Spring) — DDD

- Estrutura de pacotes por serviço: `domain`, `application`, `infrastructure`, `interfaces`. Dependências sempre para dentro (`interfaces`/`infrastructure` → `application` → `domain`).
- `domain` **não importa** `org.springframework.*`, `jakarta.persistence.*` nem nada de infraestrutura. Interfaces de repositório vivem em `domain`; implementações JPA em `infrastructure`.
- Entidades JPA ficam em `infrastructure` e são mapeadas de/para aggregates do domínio; não anote o aggregate com JPA.
- Regras de negócio em aggregates/value objects, nunca em controllers nem em casos de uso "gordos".
- Casos de uso em `application`: um caso de uso por operação, transação demarcada ali, entrada/saída via DTOs. Controllers não expõem entidades de domínio.
- Efeitos entre serviços via Domain Events; consumidores **idempotentes** (chave de idempotência/deduplicação explícita).
- Nenhuma chamada a banco ou API de outro serviço a partir de `domain`.
- Erros: exceções de domínio tipadas, traduzidas em um handler global em `interfaces`. Contratos OpenAPI atualizados junto com o controller.
- Operações críticas (estoque, compras, expedição) registram trilha de auditoria: quem, quando, o quê, valor anterior/novo.
- Logs estruturados; nunca logar dados sensíveis. Expor health via Spring Actuator.
- Todo caso de uso novo vem com teste unitário (domínio sem Spring) e, se tocar persistência, teste de integração com PostgreSQL real (Testcontainers), não H2.
- Dependências (Gradle): declare tudo no version catalog `gradle/libs.versions.toml` e use `libs.*`; nunca versão literal em `build.gradle.kts`. O pacote `domain` não pode depender de Spring/JPA. Atualização de dependência = commit `chore` separado.
- Mantenha um teste de arquitetura (ex.: ArchUnit) que falha se as dependências entre camadas forem violadas.
