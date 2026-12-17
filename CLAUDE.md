# CLAUDE.md — Radar

Plataforma web responsiva (PWA) de gestão logística ponta a ponta: **Suprimentos** (Compras, Estoque, PCP) e **Transportes** (Recebimento, Expedição, Roteirização). Fontes de verdade: `docs/business/product.vision.md` (produto) e `docs/architecture/hla.md` (arquitetura). Em conflito, o HLA vence para decisões técnicas e a Visão para decisões de escopo.

## Estado atual

Fase de definição: **só existe `docs/`** (mais a configuração do Claude Code). A estrutura de código abaixo é a planejada no HLA. A seção [Comandos](#comandos) define o contrato padrão que todo serviço e o app web devem cumprir; só são executáveis depois que `/new-service` e o scaffold do Angular existirem.

## Stack (HLA §2)

- Backend: Java 25 + **Spring Boot 4.x** (microsserviços), build e dependências com **Gradle** (Kotlin DSL, wrapper `./gradlew` na raiz). Usar a versão estável mais recente: em 2026-12-17 o Spring Initializr indicava Boot **4.2.0** (Java 25 suportado). Confirme em `https://start.spring.io/metadata/client` ao gerar o primeiro serviço e fixe a versão no version catalog.
- Frontend: Angular 22 + Tailwind CSS, responsivo, PWA. Sem app nativo na V1. Dependências e scripts com **npm** (`package-lock.json` versionado).
- Dados: PostgreSQL + Flyway. Local: Docker Compose. Produção/homologação: Kubernetes.
- CI/CD: GitHub Actions. Monorepo no GitHub, Git Flow.

## Estrutura do monorepo

```text
apps/web-mobile/          Angular 22 + Tailwind
services/{servico}/       Java 25 + Spring (módulo Gradle; migrações Flyway próprias)
settings.gradle.kts       Build Gradle multi-projeto (inclui services:*)
gradle/libs.versions.toml Version catalog: única fonte das versões do backend
infra/docker/             Dockerfiles e docker-compose.yml
infra/k8s/                Manifestos Kubernetes
.devcontainer/            Dev Container: Java 25, Node, Docker CLI, PostgreSQL (um banco por serviço), Claude Code
docs/                     business/, architecture/ (HLA, ADRs, OpenAPI), ai/
.claude/                  Configuração do Claude Code (ver docs/ai/README.md)
```

## Bounded contexts (um microsserviço por contexto)

`gateway` (edge), `iam`, `compras`, `estoque`, `pcp`, `recebimento-expedicao`, `roteirizacao`. Não crie serviço fora desta lista sem ADR em `docs/architecture/adr/`.

## Regras inegociáveis

### DDD em camadas (dentro de cada serviço)
- `domain`: entidades, value objects, aggregates, domain events, interfaces de repositório. **Zero dependência de Spring, JPA ou banco.**
- `application`: casos de uso, orquestração transacional, DTOs.
- `infrastructure`: repositórios JPA, Flyway, clientes HTTP, mensageria.
- `interfaces`: controllers REST, validação de entrada, tratamento global de exceções, contratos OpenAPI.
- Dependências apontam para dentro: `interfaces`/`infrastructure` → `application` → `domain`. Nunca o contrário. Testes de arquitetura devem validar isso.

### Dados
- **Database per Service**: nenhum join, query ou acesso direto entre schemas de serviços distintos.
- Todo schema e carga inicial **só via Flyway**, `V{n}__{descricao}.sql`. Nunca edite migração já commitada; crie uma nova. Nunca use `ddl-auto` do Hibernate para alterar schema.
- Consistência entre domínios via **Domain Events**; integrações entre serviços devem ser **idempotentes**.

### Segurança
- Apenas HTTPS/TLS. RBAC via IAM; autenticação validada no gateway.
- Segredos só via Kubernetes Secrets / variáveis de ambiente. Nunca commite credenciais nem leia `.env*`.
- Operações críticas de estoque, compras e expedição geram **trilha de auditoria**.

### UX
- Desktop: visões densas e analíticas (Compras, PCP, Supply Chain). Mobile: fluxos simples, alvos de toque amplos, alto contraste (Recebimento, Conferência, Expedição, POD).

## Git e commits

- Git Flow: `main` (protegida), `develop`, `feature/*` (de `develop`), `release/*`, `hotfix/*` (de `main`).
- **Conventional Commits obrigatório.** Tipos definidos no HLA: `feat`, `chore`, `docs`, `test`. Escopo opcional = nome do serviço/app (ex.: `feat(estoque): ...`). Mensagem em português ou inglês, mas consistente com o histórico.
- Não faça push, force-push nem merge em `main`/`develop` sem pedido explícito. PR obrigatório com revisão e pipeline verde.
- Os tipos `fix`/`refactor` **não** constam no HLA; se forem necessários, proponha a atualização do HLA em vez de usá-los silenciosamente.

## Fora do escopo da V1 (não implementar)

App nativo iOS/Android; módulos financeiros/contábeis/folha; automação física de armazém ou WMS proprietário; IA autônoma para negociação de frete. Roadmap: Fase 1 Suprimentos básicos + Recebimento mobile → Fase 2 PCP + Expedição → Fase 3 Roteirização + Comex → Fase 4 Otimização/Integrações. Priorize a fase corrente.

## Como trabalhar aqui (Agent-First)

- **Mudança que toca mais de um arquivo, mais de um serviço, schema ou contrato de API → plan mode primeiro.** Correção localizada e óbvia → execução direta. Critérios completos em `docs/ai/plan-vs-direct.md`.
- Use os slash commands de `.claude/commands/` e os subagentes de `.claude/agents/` em vez de improvisar o fluxo. Lista em `docs/ai/README.md`.
- Explorar código desconhecido ou legado: delegue ao subagente `codebase-explorer` para não poluir o contexto principal.
- Antes de abrir PR: rode `/review-arch` (revisão contra as regras acima) e confirme que testes passam.
- Regras específicas por caminho ficam em `.claude/rules/` e só carregam ao tocar nesses arquivos.
- Documentação muda junto com o código: alterou arquitetura → atualize HLA/ADR; alterou escopo → atualize a Visão e o README (commit `docs`).
- Se um requisito for ambíguo ou conflitar com Visão/HLA, **pergunte** em vez de assumir.

## Comandos

Contrato padrão (Gradle + npm + Docker Compose). O backend é um **build Gradle multi-projeto na raiz**: `settings.gradle.kts` inclui cada `services/{servico}` como módulo (build, testes e imagem independentes), com wrapper único `./gradlew` e versões centralizadas em `gradle/libs.versions.toml`. Requer Java 25, Node (LTS compatível com Angular 22) e Docker. Os testes de integração usam Testcontainers, portanto precisam do Docker em execução.

### Ambiente local (raiz do repositório)

**Dentro do Dev Container** (`.devcontainer/`, recomendado) o PostgreSQL já sobe sozinho em `postgres:5432`, com um banco e usuário por serviço (`radar_estoque`/`estoque`, etc.; ver `.devcontainer/README.md`), e Java 25, Node, Docker e Claude Code já estão instalados. Os comandos `docker compose` abaixo são para quem trabalha **fora** do Dev Container.

```bash
docker compose -f infra/docker/docker-compose.yml up -d        # sobe PostgreSQL e dependências
docker compose -f infra/docker/docker-compose.yml ps           # estado
docker compose -f infra/docker/docker-compose.yml logs -f <svc>
docker compose -f infra/docker/docker-compose.yml down         # derruba (acrescente -v para apagar dados)
```

### Backend (raiz do repositório; `:services:estoque` é o exemplo de módulo)

```bash
./gradlew :services:estoque:bootRun --args='--spring.profiles.active=local'   # roda o serviço (aplica Flyway na inicialização)
./gradlew :services:estoque:test                               # testes unitários e de arquitetura
./gradlew :services:estoque:check                              # unitários + integração (Testcontainers) + análise estática
./gradlew :services:estoque:test --tests 'com.x.ClasseTest.metodo'   # um único teste
./gradlew :services:estoque:flywayInfo                         # estado das migrações (usa RADAR_DB_URL/USER/PASSWORD)
./gradlew :services:estoque:flywayMigrate                      # aplica migrações pendentes no banco local
./gradlew :services:estoque:bootJar -x test                    # empacota o jar para o Dockerfile
./gradlew check                                                # todos os serviços
```

### Dependências do backend (Gradle)

```bash
./gradlew :services:estoque:dependencies --configuration runtimeClasspath   # árvore de dependências
./gradlew :services:estoque:dependencyInsight --dependency <nome>           # por que/qual versão foi resolvida
./gradlew dependencies --write-locks                                        # regrava os lockfiles após mudar versões
```

### Frontend (`cd apps/web-mobile`)

```bash
npm ci                    # instala exatamente o que está no package-lock.json
npm start                 # ng serve (dev server)
npm test                  # testes unitários e de componente
npm run lint              # lint
npm run build             # build de produção
npm run e2e               # E2E dos fluxos críticos
```

### Dependências do frontend (npm)

```bash
npm install <pacote>      # adiciona e grava em package.json + package-lock.json
npm uninstall <pacote>    # remove
npm outdated              # pacotes desatualizados
npm audit                 # vulnerabilidades conhecidas
npm ls <pacote>           # quem depende de quê
```

### Gerenciamento de dependências

- **Backend (Gradle):** toda dependência e plugin é declarado uma vez no version catalog `gradle/libs.versions.toml` e referenciado como `libs.*` nos `build.gradle.kts` dos serviços; nunca escreva versão literal num serviço. Versões do ecossistema Spring vêm do BOM do Spring Boot. Use `dependencyLocking` com lockfiles versionados para builds reproduzíveis. O `domain` só pode ter dependências sem framework (ver regras DDD); dependências de Spring/JPA ficam em `application`/`infrastructure`/`interfaces`.
- **Frontend (npm):** `package-lock.json` é sempre versionado e commitado junto com `package.json`; CI e agentes usam `npm ci`, nunca `npm install` para reproduzir ambiente. `engines` em `package.json` fixa Node/npm. Versões de dependências de produção fixas (sem `^`/`~` soltos) ou controladas pelo lockfile, e atualizações Angular via `ng update`.
- **Ambos:** adicionar ou atualizar dependência é mudança deliberada: commit `chore` separado, com motivo no corpo; rode `./gradlew check` / `npm test && npm run lint && npm run build` e `npm audit` antes. Não adicione dependência para algo que a stack já cobre. Prefira dependências ativas e com licença compatível; na dúvida, pergunte.

### Regras para estes comandos

- Antes de dizer que algo funciona, rode `./gradlew :services:{servico}:check` (backend) ou `npm test && npm run lint && npm run build` (frontend) e relate o resultado real.
- Credenciais de banco vêm de variáveis de ambiente (`RADAR_DB_URL`, `RADAR_DB_USER`, `RADAR_DB_PASSWORD`) definidas fora do repositório; `.env.example` lista os nomes sem valores.
- Nunca rode `flywayMigrate`/`flywayClean` contra homologação ou produção: o deploy aplica as migrações via pipeline. `flywayClean` é proibido em qualquer ambiente compartilhado.
- Se um comando acima não existir no projeto, o scaffold está incompleto: corrija o scaffold (`/new-service`) ou este contrato, em vez de contornar.

## Idioma

Documentação e comunicação em **português (pt-BR)**, como nos docs atuais. Código (identificadores, pacotes, tabelas/colunas, nomes de eventos e endpoints) em **inglês**, mantendo termos de domínio sem tradução natural (ex.: `romaneio`, `PCP`). Decisão da equipe; não consta no HLA.
