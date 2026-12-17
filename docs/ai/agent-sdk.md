# Ferramentas de desenvolvedor com o Claude Agent SDK

Diretrizes para quem for construir agentes internos do Radar com o Claude Agent SDK, por exemplo: orientar engenheiros em base de código desconhecida ou legado, gerar boilerplate DDD e automatizar tarefas repetitivas (migrações, scaffolding, testes). Ainda **não há código de agente no repositório**; este documento define o padrão antes de existir.

## Princípios

1. **Reaproveite a configuração do projeto.** O agente deve carregar `CLAUDE.md` e `.claude/` (regras, comandos, subagentes) em vez de duplicar regras num prompt próprio. Uma única fonte de verdade para humanos e agentes.
2. **Ferramentas integradas primeiro.** `Read`, `Grep`, `Glob` para navegar; `Write`/`Edit` para gerar; `Bash` para build/test. Só crie ferramenta customizada (MCP) para o que elas não alcançam.
3. **Menor privilégio.** Cada agente declara `allowedTools` mínimas. Agentes de exploração e revisão são somente leitura. `Bash` restrito a prefixos conhecidos (`git diff`, comando de teste do serviço).
4. **Orquestração por especialistas.** Um agente principal coordena subagentes de contexto isolado (explorador, scaffolder, revisor, testes), cada um devolvendo um resumo curto, nunca dumps de arquivos.
5. **Verificação antes de concluir.** O agente roda testes/build e reporta o resultado real. Sem execução, não declara sucesso.
6. **Humano no ciclo para ações irreversíveis.** Push, merge, `kubectl apply/delete`, alterações em migrações já aplicadas exigem aprovação explícita.

## Desenho de ferramentas MCP

- **Uma ferramenta, uma responsabilidade**, com nome verbo-objeto (`get_stock_balance`, `list_flyway_migrations`).
- **Descrição escrita para o modelo**: o que faz, quando usar, quando *não* usar, formato esperado de entrada.
- **Esquema de entrada estrito** (tipos, enums, obrigatórios) e saída enxuta e estruturada.
- **Erros acionáveis**: retorne a causa e o próximo passo (`"serviço 'estoque' não existe; opções: iam, compras, ..."`), não um stack trace.
- **Somente leitura por padrão.** O servidor `radar-postgres` (modelo em [`mcp.postgres.example.json`](mcp.postgres.example.json)) deve usar um usuário de banco **read-only** apontando para o ambiente **local** (Docker). Nunca aponte para homologação/produção.
- **Sem segredos no repositório.** Use `RADAR_DB_READONLY_URL` (variável de ambiente). O valor padrão do modelo é um placeholder local.
- **Respeite database-per-service**: ferramentas de dados consultam um serviço por vez; não exponha consultas que cruzem schemas.

> O modelo **não está ativo** de propósito: ele só funciona onde houver Node (`npx`) e o PostgreSQL local, e ainda não existem serviços com schema. O [Dev Container](../../.devcontainer/README.md) já fornece os dois; dentro dele, copie `mcp.postgres.example.json` para `.mcp.json` na raiz. O modelo aponta para `radar_estoque` com o usuário `radar_ro` (somente leitura); troque o nome do banco para consultar outro serviço, um por vez.

## Fluxos-alvo

| Fluxo | Ferramentas | Observações |
| :--- | :--- | :--- |
| Orientação em legado | `Read`, `Grep`, `Glob` | Somente leitura; resposta com `arquivo:linha` |
| Boilerplate DDD | `Read`, `Write`, `Edit` | Copia estilo de exemplo existente; só fundação |
| Migrações Flyway | `Glob`, `Write` + MCP de banco read-only | Calcula próxima versão; nunca edita migração existente |
| Automação repetitiva | `Bash` restrito | Idempotente, com dry-run quando possível |

## Gestão de contexto em agentes longos

- Divida tarefas grandes entre subagentes; cada um começa com contexto limpo.
- Persista estado intermediário em arquivo (plano, checklist), não só na conversa.
- Em exploração extensa, resuma por etapa e descarte o bruto.
- Defina limite de turnos e critério de parada; em falha repetida, devolva o controle ao humano em vez de insistir.

## Referências

- Regras do projeto: [`CLAUDE.md`](../../CLAUDE.md)
- Estrutura e fluxo da equipe: [README](README.md)
- Quando planejar vs. executar: [plan-vs-direct.md](plan-vs-direct.md)
