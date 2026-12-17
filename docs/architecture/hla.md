# Documento de Arquitetura de Alto Nível (HLA) — Aplicativo Radar

**Versão:** 1.0

**Data:** Dezembro de 2026

**Documento de Referência:** Documento de Visão do Produto (Product Vision) — Aplicativo Radar v1.0

## 1. Introdução e Objetivos Arquiteturais

Este documento define a Arquitetura de Alto Nível (HLA) do Aplicativo Radar, plataforma web responsiva (com suporte a uso em dispositivos móveis) destinada ao gerenciamento logístico ponta a ponta (*end-to-end*), abrangendo **Gestão de Suprimentos** (Compras, Estoque e PCP) e **Gestão de Transportes** (Recebimento, Expedição e Roteirização).

A arquitetura foi projetada para suportar os seguintes direcionadores:

* **Escalabilidade Modular:** Separação clara de responsabilidades por meio de **microsserviços** alinhados aos domínios de negócio.
* **Isolamento de Domínio:** Adoção de **Domain-Driven Design (DDD)** para garantir que regras complexas de suprimentos, produção e transporte internacional permaneçam coesas e desacopladas da infraestrutura.
* **Agilidade Operacional e Qualidade:** Cultura **DevOps** aliada a uma filosofia **Agent-First (Claude)** para acelerar implementação, revisão, testes e documentação mantendo alta governança técnica.
* **Experiência Unificada Web e Mobile:** Interface responsiva única para operação em desktop (gestores e analistas) e mobile (conferentes e operadores de pátio).

## 2. Stack Tecnológica

| Camada / Aspecto | Tecnologia / Ferramenta | Finalidade e Justificativa |
| :--- | :--- | :--- |
| **Backend** | Java 25 & Spring Boot 4.x | Linguagem moderna e framework corporativo maduro para microsserviços de alta performance e manutenibilidade. |
| **Frontend (Web & Mobile)** | Angular 22 & Tailwind CSS | Aplicação SPA/responsiva (*mobile-first* nos fluxos operacionais) com componentes reutilizáveis e estilização ágil. |
| **Build e Dependências** | Gradle (backend) & npm (frontend) | Gradle multi-projeto com *version catalog* centraliza versões do backend e garante builds reproduzíveis por módulo; npm com `package-lock.json` versionado gerencia o frontend Angular. |
| **Banco de Dados** | PostgreSQL | SGBD relacional robusto, com forte integridade transacional (ACID) para saldos de estoque, ordens de compra e rastreabilidade. |
| **Versionamento de Banco** | Flyway | Controle automatizado e versionado de migrações de schema por microsserviço. |
| **Ambiente Local** | Docker (Docker Compose) | Padronização do ambiente de desenvolvimento local (bancos, serviços e dependências). |
| **Hospedagem e Orquestração** | Kubernetes (K8s) | Orquestração de contêineres em produção/homologação, garantindo escalabilidade, resiliência e *zero-downtime deployments*. |
| **Repositório e Versionamento** | GitHub (Monorepo) | Centralização do código-fonte (backend, frontend, infraestrutura e documentação) com governança via Git Flow. |
| **Design e Prototipação** | Figma | Prototipação de interfaces web e mobile e validação de UX com stakeholders. |
| **Desenvolvimento e IA** | VS Code, Claude Code, GitHub Copilot | Ambiente principal de desenvolvimento potencializado por fluxo *Agent-First*. |
| **Apoio Técnico (DB/API)** | DBeaver & Postman | Inspeção de banco de dados PostgreSQL, validação de migrações e testes de contratos REST. |

## 3. Arquitetura de Microsserviços e Domain-Driven Design (DDD)

### 3.1 Bounded Contexts (Contextos Delimitados)

Com base nos pilares definidos no *Product Vision*, a solução é decomposta nos seguintes microsserviços/contextos:

1. **API Gateway / Edge Service:** Ponto único de entrada para clientes Web e Mobile, responsável por roteamento, terminação TLS, *rate limiting* e validação centralizada de autenticação.
2. **Identity & Access Service (IAM):** Gestão de usuários, papéis (RBAC) e políticas de acesso para gestores, analistas, coordenadores e operadores de pátio.
3. **Compras Service (Procurement):** Requisições, cotações, ordens de compra, homologação de fornecedores (nacionais e internacionais) e acompanhamento de *lead time*.
4. **Estoque Service (Inventory):** Controle em tempo real de saldos, lotes, validade, endereçamento, múltiplos almoxarifados e inventários rotativos.
5. **PCP Service (Production Planning & Control):** MRP simplificado, ordens de produção (OPs), capacidade de recursos produtivos e apontamentos integrados ao estoque.
6. **Recebimento & Expedição Service (Warehouse/Dock):** Agendamento de docas, conferência física/documental via mobile (*dock-to-stock*), separação (*picking*), embalagem (*packing*) e romaneios de embarque/exportação.
7. **Roteirização Service (Routing & Tracking):** Planejamento e otimização de rotas, rastreabilidade de entregas, gestão de ocorrências em trânsito e comprovação digital de entrega (POD).

### 3.2 Estrutura Interna dos Microsserviços (DDD)

Cada microsserviço Java 25 / Spring Boot 4.x segue uma organização orientada ao domínio, isolando as regras de negócio de detalhes técnicos:

* **Domain Layer:** Entidades, *Value Objects*, *Aggregates*, *Domain Events* e interfaces de repositório (zero dependência de frameworks ou banco).
* **Application Layer:** Casos de uso (*Use Cases* / *Application Services*), orquestração transacional e DTOs de entrada/saída.
* **Infrastructure Layer:** Implementações de repositórios JPA/PostgreSQL, scripts **Flyway**, clientes HTTP e adaptadores de mensageria/integração.
* **Interfaces / Presentation Layer:** Controllers REST, validação de entrada, tratamento global de exceções e contratos OpenAPI.

### 3.3 Estratégia de Banco de Dados (Database per Service)

* Cada microsserviço possui seu próprio schema ou banco lógico no **PostgreSQL**, evitando acoplamento direto via *joins* entre domínios distintos.
* Todas as evoluções de estrutura e cargas iniciais são gerenciadas exclusivamente via **Flyway** (`V{n}__{descricao}.sql`), garantindo rastreabilidade e reprodutibilidade entre ambientes (local, homologação e produção).

## 4. Filosofia DevOps e Agent-First (Claude)

### 4.1 Estratégia Agent-First

O desenvolvimento do Aplicativo Radar adota uma abordagem **Agent-First** centrada no **Claude (Claude Code)**, complementada pelo **GitHub Copilot** no **VS Code**:

* **Contexto Estruturado no Monorepo:** O repositório manterá arquivos de diretrizes técnicas e de domínio (ex.: `CLAUDE.md`, especificações de arquitetura e contratos OpenAPI) para orientar agentes de IA a respeitar os limites de DDD, padrões de commit e convenções de código.
* **Fluxo de Trabalho Assistido:** Uso do Claude Code para geração de *boilerplate* alinhado ao DDD, criação de migrações Flyway, escrita de testes automatizados e revisão arquitetural antes da abertura de Pull Requests.

### 4.2 Cultura DevOps e CI/CD

* **Automação de Build e Testes:** Pipelines automatizados no GitHub Actions executando compilação (Java 25 / Angular 22), testes unitários e de integração, análise estática e geração de imagens Docker apenas para os pacotes alterados no monorepo.
* **Deploy Contínuo em Kubernetes (K8s):** Promoção automatizada de imagens para ambientes de homologação e produção com *health checks* (Spring Actuator), *rolling updates* e capacidade de *rollback* rápido.
* **Observabilidade:** Padronização de logs estruturados, métricas e rastreamento distribuído entre microsserviços para diagnóstico ágil de gargalos.

## 5. Estratégia de Repositório, Versionamento e Qualidade

### 5.1 Padrão Monorepo

Todo o ecossistema do Aplicativo Radar reside em um único repositório no **GitHub**, facilitando o gerenciamento de contratos compartilhados, documentação viva e trabalho coordenado de agentes de IA:

* `/apps/web-mobile` — Aplicação **Angular 22 + Tailwind CSS** (responsiva).
* `/services/{nome-do-servico}` — Microsserviços **Java 25 + Spring Boot 4.x** (cada um com suas migrações **Flyway**).
* `/infra/docker` — Arquivos Docker e `docker-compose.yml` para o ambiente local.
* `/infra/k8s` — Manifestos Kubernetes (Deployments, Services, Ingress, ConfigMaps).
* `/docs` — Product Vision, HLA, ADRs e especificações de API.

### 5.2 Fluxo de Versionamento (Git Flow) e Padrão de Commits

* **Git Flow:**
  * `main`: Código estável em produção, protegido por revisão obrigatória e pipeline verde.
  * `develop`: Branch de integração contínua para a próxima release.
  * `feature/*`: Novas funcionalidades derivadas de `develop`.
  * `release/*`: Estabilização e fechamento de versões antes do merge em `main` e `develop`.
  * `hotfix/*`: Correções críticas originadas de `main`.
* **Conventional Commits (Obrigatório):**
  * `feat`: Nova funcionalidade ou capacidade de negócio.
  * `chore`: Tarefas de manutenção, configuração de build, dependências ou infra sem alteração de comportamento de negócio.
  * `docs`: Alterações exclusivas em documentação (ex.: Product Vision, HLA, `CLAUDE.md`, READMEs).
  * `test`: Adição ou refatoração de testes unitários, de integração ou E2E.

## 6. Diretrizes de Plataforma (Web & Mobile) e Segurança

* **Frontend Responsivo Único (Angular 22 + Tailwind CSS):** Layout adaptativo com visões densas e analíticas em monitores desktop (Compras, PCP, Supply Chain) e fluxos simplificados com alvos de toque amplos em dispositivos móveis (Recebimento, Conferência, Expedição e POD).
* **Segurança:** Comunicação exclusivamente via HTTPS/TLS, controle de acesso granular baseado em papéis (RBAC), gerenciamento seguro de segredos via Kubernetes Secrets e trilha de auditoria nas operações críticas de estoque, compras e expedição.
* **Ambiente Local Padronizado:** Qualquer desenvolvedor pode subir a infraestrutura necessária via **Docker**, inspecionar dados com **DBeaver** e validar endpoints REST com **Postman**.

## 7. Riscos Arquiteturais e Mitigações

| Risco Arquitetural | Impacto | Estratégia de Mitigação |
| :--- | :--- | :--- |
| Complexidade operacional de microsserviços e K8s no início do projeto | Alto | Iniciar com limites de domínio claros no monorepo, automação completa via Docker local e templates padronizados de CI/CD e manifests K8s. |
| Inconsistência de dados entre domínios distribuídos (ex.: Recebimento e Estoque) | Alto | Adotar *Domain Events*, idempotência nas operações de integração e contratos bem definidos entre microsserviços. |
| Drift arquitetural em desenvolvimento acelerado por IA | Médio | Manter regras explícitas no `CLAUDE.md`, revisão obrigatória de PRs e testes automatizados validando as camadas DDD. |
| Evolução desalinhada de schema no PostgreSQL | Médio | Uso rigoroso e exclusivo de migrações versionadas via **Flyway** executadas na inicialização/pipeline. |