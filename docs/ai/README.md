# Radar com Claude Code: guia Agent-First

Como a equipe usa o Claude Code no Radar. A filosofia vem do HLA §4.1; as regras que os agentes seguem estão no [`CLAUDE.md`](../../CLAUDE.md) da raiz.

## Estrutura

```text
CLAUDE.md                      Regras do projeto, carregadas em toda sessão (mantenha curto)
CLAUDE.local.md                Preferências pessoais (ignorado pelo git)
.devcontainer/                 Ambiente isolado e reproduzível (Java 25, Node, Docker, PostgreSQL, Claude Code)
.claude/
├── settings.json              Permissões compartilhadas (allow / ask / deny)
├── settings.local.json        Ajustes pessoais (ignorado pelo git)
├── rules/                     Regras por caminho, carregadas só ao tocar nesses arquivos
│   ├── backend-ddd.md         services/**/*.java
│   ├── flyway-migrations.md   migrações SQL
│   ├── frontend-angular.md    apps/web-mobile/**
│   ├── infra.md               infra/** e .github/**
│   └── docs.md                docs/**, README, CLAUDE.md
├── commands/                  Slash commands do time
└── agents/                    Subagentes com contexto e ferramentas isolados
docs/ai/                       Este guia (inclui mcp.postgres.example.json, modelo de MCP para ativar depois)
```

Princípio: **o `CLAUDE.md` guarda só o que vale para qualquer tarefa**. Regra específica de uma camada vai em `.claude/rules/` com `paths:`, para não gastar contexto à toa.

## Slash commands

| Comando | Quando usar |
| :--- | :--- |
| `/plan-feature <desc>` | Feature ou mudança que cruza arquivos/serviços. Só planeja, não edita |
| `/explore <área>` | Orientar-se em código desconhecido ou legado (delega ao `codebase-explorer`) |
| `/new-service <nome>` | Esqueleto DDD de um bounded context do HLA |
| `/new-usecase <serv> <Caso>` | Boilerplate de caso de uso nas 4 camadas + testes |
| `/new-migration <serv> <desc>` | Próxima migração Flyway `V{n}__{descricao}.sql` |
| `/gen-tests <alvo>` | Testes unitários, integração (PostgreSQL real) ou E2E |
| `/review-arch` | Revisão arquitetural do diff antes do PR |
| `/adr <título>` | Registrar decisão arquitetural |
| `/commit` | Commit em Conventional Commits |

## Subagentes

| Agente | Ferramentas | Papel |
| :--- | :--- | :--- |
| `codebase-explorer` | Read, Grep, Glob | Mapear código sem poluir o contexto principal |
| `architecture-reviewer` | Read, Grep, Glob, Bash (git read-only) | Revisar contra DDD/Flyway/segurança/escopo |
| `ddd-scaffolder` | Read, Write, Edit, Glob, Grep | Gerar boilerplate |
| `test-writer` | + Bash | Escrever e rodar testes sem tocar produção |
| `docs-writer` | Read, Write, Edit, Glob, Grep | Manter documentação consistente |

Cada agente recebe o **mínimo de ferramentas** para sua função: o explorador e o revisor não conseguem editar nada.

## Ciclo de trabalho recomendado

1. `/plan-feature` (plan mode) → aprovar o plano.
2. Implementar por passos pequenos (`/new-usecase`, `/new-migration`, ...).
3. `/gen-tests` e rodar a suíte.
4. `/review-arch`.
5. `/commit` e abrir PR a partir de `feature/*` (revisão humana obrigatória).

Decidir entre planejar e executar direto: [plan-vs-direct.md](plan-vs-direct.md).
Criar agentes próprios com o Agent SDK: [agent-sdk.md](agent-sdk.md).

## Gestão de contexto e confiabilidade

- **Uma tarefa por sessão.** `/clear` ao trocar de assunto; `/compact` quando a sessão longa precisar continuar.
- **Exploração em subagente.** Ler 30 arquivos para responder uma pergunta é trabalho do `codebase-explorer`; o contexto principal recebe só o resumo.
- **Cite fontes.** Peça sempre `arquivo:linha`; afirmação sem fonte é suspeita.
- **Estado em arquivo, não na memória da conversa.** Planos longos e decisões vão para um `.md` (plano, ADR); assim sobrevivem a `/clear` e a compactações.
- **Verificação objetiva.** Testes, build e o teste de arquitetura são o árbitro. "Parece certo" não conta.
- **Ambiente reproduzível.** Agentes e pessoas rodam no mesmo Dev Container (`.devcontainer/`): mesmas versões de ferramentas, banco local por serviço, e o Claude Code instalado com a configuração do projeto.
- **Permissões explícitas.** `settings.json` bloqueia segredos e operações destrutivas e pede confirmação para push/merge/`kubectl apply`.
- **Revisão humana sempre** antes de `main` (HLA §5.2). O agente propõe, a equipe aprova.
- **Mantenha o `CLAUDE.md` vivo.** Se um agente errou por falta de regra, adicione a regra (commit `docs`). Se uma regra nunca é usada, remova.

## Manutenção desta estrutura

- Alterou convenção do HLA → atualize `CLAUDE.md` e `.claude/rules/` no mesmo PR.
- Novo comando/agente → documente nas tabelas acima.
- Preencher a seção **Comandos** do `CLAUDE.md` assim que o primeiro serviço e o app web existirem.
