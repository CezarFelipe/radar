# Radar

Plataforma web responsiva de gerenciamento logístico ponta a ponta (*end-to-end*), que integra **Gestão de Suprimentos** (Compras, Estoque e PCP) e **Gestão de Transportes** (Recebimento, Expedição e Roteirização) em uma única experiência, tanto em desktop quanto em dispositivos móveis.

> **Status:** fase de definição. O repositório contém, por ora, a visão do produto e a arquitetura de alto nível. A estrutura de código descrita abaixo é a **planejada** no HLA.

## Sumário

- [Por que o Radar](#por-que-o-radar)
- [Público-alvo](#público-alvo)
- [Escopo funcional](#escopo-funcional)
- [Metas de sucesso](#metas-de-sucesso)
- [Arquitetura](#arquitetura)
- [Stack tecnológica](#stack-tecnológica)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Fluxo de trabalho](#fluxo-de-trabalho)
- [Roadmap](#roadmap)
- [Fora do escopo da V1](#fora-do-escopo-da-v1)
- [Riscos e premissas](#riscos-e-premissas)
- [Documentação](#documentação)

## Por que o Radar

Empresas industriais, operadores logísticos e gestores de cadeia de suprimentos costumam lidar com:

- **Silos de informação** entre Compras, Estoque, PCP e Transporte, gerando rupturas ou excessos de estoque.
- **Baixa visibilidade** de recebimento, expedição e roteirização, nacionais e internacionais.
- **Atrito na operação em campo**, com sistemas exclusivamente desktop.
- **Decisão reativa**, sem indicadores consolidados nem alertas antecipados.

O Radar se propõe a substituir sistemas legados fragmentados, planilhas manuais e ERPs rígidos por uma plataforma moderna e unificada, com rastreabilidade em tempo real da cadeia produtiva até o transporte internacional.

## Público-alvo

| Persona | Foco | Uso predominante |
| :--- | :--- | :--- |
| Gestor de Cadeia de Suprimentos | Indicadores macro, fornecedores, custos logísticos | Desktop |
| Analista de Compras e PCP | Cotações, pedidos, *lead time*, programação da produção | Desktop |
| Coordenador de Logística e Transporte | Janelas de recebimento, expedição, frotas, embarques internacionais | Desktop e tablet |
| Operador de Estoque / Conferente de Pátio | Recebimento, conferência, endereçamento, *picking*, expedição | Mobile / coletor |

## Escopo funcional

### Gestão de Suprimentos

- **Compras:** requisições, ordens de compra, homologação de fornecedores (nacionais e internacionais), cotações, contratos e *lead times*, alertas de atraso.
- **Estoque:** saldos em tempo real, lotes, validade, endereçamento, estoque mínimo/ponto de pedido/segurança, inventários rotativos com trilha de auditoria e múltiplos almoxarifados.
- **PCP:** MRP simplificado, ordens de produção, capacidade de recursos, apontamentos integrados ao estoque de produtos acabados.

### Gestão de Transportes

- **Recebimento:** agendamento de docas, conferência física e fiscal via mobile, registro de divergências e avarias, integração imediata com o estoque (*dock-to-stock*).
- **Expedição:** consolidação de pedidos, *picking* e *packing*, romaneios, listas de carga e documentação de embarque (incluindo exportação), controle de carregamento e lacres.
- **Roteirização:** planejamento e otimização de rotas, rastreabilidade de cargas, ocorrências em trânsito e comprovação de entrega digital (POD).

## Metas de sucesso

Metas iniciais para os primeiros 12 meses:

| Objetivo | KPI | Meta |
| :--- | :--- | :--- |
| Reduzir rupturas e excessos de estoque | Acuracidade de inventário | ≥ 98% |
| Otimizar entregas | OTIF (*On-Time In-Full*) | ≥ 95% |
| Agilizar o pátio | Tempo médio de *dock-to-stock* | −25% |
| Reduzir custos de frete | Custo por tonelada/km roteirizado | −15% |
| Garantir adoção em campo | Movimentações registradas via mobile | ≥ 70% |

## Arquitetura

O Radar é construído com **microsserviços** alinhados a domínios de negócio, organizados internamente com **Domain-Driven Design (DDD)** e desenvolvidos sob uma filosofia **DevOps** e **Agent-First (Claude)**.

### Bounded contexts

| Serviço | Responsabilidade |
| :--- | :--- |
| API Gateway / Edge | Entrada única para web e mobile: roteamento, TLS, *rate limiting*, validação de autenticação |
| Identity & Access (IAM) | Usuários, papéis (RBAC) e políticas de acesso |
| Compras (Procurement) | Requisições, cotações, ordens de compra, fornecedores |
| Estoque (Inventory) | Saldos, lotes, validade, endereçamento, inventários |
| PCP | MRP simplificado, ordens de produção, capacidade, apontamentos |
| Recebimento & Expedição (Warehouse/Dock) | Docas, conferência, *picking*, *packing*, romaneios |
| Roteirização (Routing & Tracking) | Rotas, rastreabilidade, ocorrências, POD |

### Estrutura interna de cada serviço

- **Domain:** entidades, *value objects*, *aggregates*, *domain events* e interfaces de repositório, sem dependência de framework ou banco.
- **Application:** casos de uso, orquestração transacional e DTOs.
- **Infrastructure:** repositórios JPA/PostgreSQL, migrações Flyway, clientes HTTP e adaptadores de mensageria.
- **Interfaces:** controllers REST, validação de entrada, tratamento de exceções e contratos OpenAPI.

### Dados

- **Database per Service:** cada microsserviço tem seu próprio schema/banco lógico no PostgreSQL, sem *joins* entre domínios.
- **Flyway exclusivo:** toda evolução de schema e carga inicial via migrações `V{n}__{descricao}.sql`.
- **Consistência entre domínios:** *Domain Events*, idempotência nas integrações e contratos bem definidos.

### Segurança e plataforma

- Comunicação exclusivamente via HTTPS/TLS.
- RBAC, autenticação centralizada e trilha de auditoria em operações críticas de estoque, compras e expedição.
- Segredos gerenciados via Kubernetes Secrets.
- Interface única responsiva: visões analíticas densas no desktop e fluxos simplificados com alvos de toque amplos no mobile (PWA).
- Preparado para integração via APIs (REST/eventos) com ERPs, sistemas fiscais, transportadoras e operadores de comércio exterior.

## Stack tecnológica

| Aspecto | Tecnologia |
| :--- | :--- |
| Backend | Java 25 e Spring Boot 4.x |
| Build e dependências | Gradle (backend, Kotlin DSL) e npm (frontend) |
| Frontend (web e mobile) | Angular 22 e Tailwind CSS |
| Banco de dados | PostgreSQL |
| Migrações | Flyway |
| Ambiente local | Docker / Docker Compose |
| Orquestração | Kubernetes |
| Repositório | GitHub (monorepo), Git Flow |
| CI/CD | GitHub Actions |
| Design | Figma |
| Desenvolvimento e IA | VS Code, Claude Code, GitHub Copilot |
| Apoio técnico | DBeaver e Postman |

## Estrutura do repositório

Monorepo. Estrutura planejada:

```text
radar/
├── apps/
│   └── web-mobile/          # Angular 22 + Tailwind CSS (responsivo)
├── services/
│   └── {nome-do-servico}/   # Microsserviço Java 25 + Spring Boot 4.x (com migrações Flyway)
├── infra/
│   ├── docker/              # Dockerfiles e docker-compose.yml (ambiente local)
│   └── k8s/                 # Manifestos Kubernetes
├── docs/
│   ├── business/            # Visão do produto
│   ├── architecture/        # HLA, ADRs e especificações de API
│   ├── governance/          # Governança do repositório (clone, versionamento)
│   └── ai/                  # Guia Agent-First (Claude Code, Agent SDK)
├── .claude/                 # Regras, slash commands e subagentes do Claude Code
├── .devcontainer/           # Dev Container (Java 25, Node, Docker, PostgreSQL por serviço)
└── CLAUDE.md                # Regras do projeto para agentes de IA
```

Hoje existem apenas `docs/` e a configuração Agent-First (`CLAUDE.md`, `.claude/`, `.devcontainer/`).

## Fluxo de trabalho

### Git Flow

| Branch | Uso |
| :--- | :--- |
| `main` | Código estável em produção; revisão obrigatória e pipeline verde |
| `develop` | Integração contínua para a próxima release |
| `feature/*` | Novas funcionalidades, a partir de `develop` |
| `release/*` | Estabilização antes do merge em `main` e `develop` |
| `hotfix/*` | Correções críticas, a partir de `main` |

### Conventional Commits (obrigatório)

| Tipo | Uso |
| :--- | :--- |
| `feat` | Nova funcionalidade ou capacidade de negócio |
| `chore` | Manutenção, build, dependências ou infra sem mudança de comportamento |
| `docs` | Alterações exclusivas de documentação |
| `test` | Testes unitários, de integração ou E2E |

### CI/CD e observabilidade

- Pipelines no GitHub Actions: build (Java 25 / Angular 22), testes, análise estática e imagens Docker apenas dos pacotes alterados.
- Deploy em Kubernetes com *health checks* (Spring Actuator), *rolling updates* e *rollback* rápido.
- Logs estruturados, métricas e rastreamento distribuído.

### Agent-First

O desenvolvimento é centrado no Claude Code, com apoio do GitHub Copilot. O repositório manterá contexto estruturado para os agentes (`CLAUDE.md`, especificações de arquitetura e contratos OpenAPI), de modo que respeitem os limites de DDD, os padrões de commit e as convenções de código. Todo PR passa por revisão obrigatória e testes automatizados.

## Roadmap

| Fase | Foco | Entregáveis-chave |
| :--- | :--- | :--- |
| 1 — Fundação e MVP | Suprimentos básicos e recebimento | Cadastro de materiais e fornecedores, compras essenciais, estoque e recebimento mobile |
| 2 — Operação integrada | PCP e expedição | Ordens de produção, apontamentos, separação/expedição e painéis gerenciais |
| 3 — Mobilidade e rotas | Roteirização e comércio exterior | Motor de roteirização, POD e visibilidade de transporte internacional |
| 4 — Otimização | Inteligência e integrações | APIs avançadas com ERPs e transportadoras, alertas preditivos e analytics |

## Fora do escopo da V1

- Aplicativo nativo iOS/Android (a V1 é Web Responsiva / PWA).
- Substituição de módulos financeiros, contábeis ou de folha de pagamento do ERP.
- Automação física de armazéns (robótica ou WMS proprietário de grande porte).
- IA autônoma para negociação de fretes internacionais.

## Riscos e premissas

**Premissas**

- Armazém e pátio têm conectividade Wi-Fi ou 4G/5G estável.
- Há patrocínio executivo para alinhar os processos de Suprimentos, Produção e Transporte.

**Principais riscos**

| Risco | Mitigação |
| :--- | :--- |
| Resistência à adoção em campo | Design simplificado no mobile, testes de usabilidade com operadores reais e treinamento |
| Qualidade dos dados legados | Saneamento e padronização de cadastros antes do *go-live* |
| Complexidade do transporte internacional | Marcos incrementais: visibilidade documental e status antes de integrações alfandegárias |
| Complexidade operacional de microsserviços e K8s | Limites de domínio claros, Docker local e templates de CI/CD e manifests |
| Inconsistência de dados entre domínios | *Domain Events*, idempotência e contratos bem definidos |
| *Drift* arquitetural com desenvolvimento acelerado por IA | Regras explícitas no `CLAUDE.md`, revisão de PRs e testes das camadas DDD |
| Evolução desalinhada de schema | Migrações exclusivamente via Flyway, executadas na inicialização/pipeline |

## Documentação

- [Visão do Produto](docs/business/product.vision.md)
- [Arquitetura de Alto Nível (HLA)](docs/architecture/hla.md)
- [Clonando o projeto via Git (SSH)](docs/governance/clone-do-projeto.md)
- [Guia Agent-First (Claude Code)](docs/ai/README.md), com [plan mode vs. execução direta](docs/ai/plan-vs-direct.md) e [Agent SDK](docs/ai/agent-sdk.md)
- [`CLAUDE.md`](CLAUDE.md): regras do projeto para agentes de IA
