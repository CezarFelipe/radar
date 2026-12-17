# Dev Container do Radar

Ambiente de desenvolvimento reproduzível: toda pessoa (e todo agente Claude Code) trabalha com as mesmas versões de ferramentas e o mesmo banco local.

## O que vem pronto

| Item | Detalhe |
| :--- | :--- |
| SO | Ubuntu 24.04 (imagem `devcontainers/base:noble`) |
| Java | Temurin **25** em `/opt/java/openjdk` (Gradle via `./gradlew` da raiz; cache no volume `radar-gradle`) |
| Node | LTS (feature oficial), para Angular 22 + Tailwind |
| Docker CLI | docker-outside-of-docker: usa o daemon do host (necessário para Testcontainers e `docker compose`) |
| kubectl, GitHub CLI | kubectl só para consulta; GitHub CLI para PRs |
| Claude Code | CLI + extensão VS Code; configuração persistida no volume `radar-claude` |
| PostgreSQL 17 | serviço `postgres`, um banco e um usuário por serviço |
| Extensões | Java, Gradle, Spring Boot, Angular, Tailwind, ESLint, Prettier, Docker, Kubernetes, YAML, cliente de banco, Copilot, Claude Code |

## Como usar

1. Requisitos no host: Docker (ou Podman com socket compatível) e VS Code com a extensão **Dev Containers**.
2. Abra a pasta do repositório e execute **Dev Containers: Reopen in Container**.
3. Ao terminar, `post-create.sh` imprime as versões das ferramentas e testa o PostgreSQL.

No contêiner, `./gradlew`, `npm` e `claude` já funcionam conforme a seção **Comandos** do [`CLAUDE.md`](../CLAUDE.md).

## Bancos locais (database per service)

Credenciais descartáveis, **só para desenvolvimento local**. Host dentro do contêiner: `postgres:5432`. No host (DBeaver/Postman): `127.0.0.1:5432`.

| Serviço | Banco | Usuário / senha |
| :--- | :--- | :--- |
| iam | `radar_iam` | `iam` / `iam` |
| compras | `radar_compras` | `compras` / `compras` |
| estoque | `radar_estoque` | `estoque` / `estoque` |
| pcp | `radar_pcp` | `pcp` / `pcp` |
| recebimento-expedicao | `radar_recebimento_expedicao` | `recebimento_expedicao` / `recebimento_expedicao` |
| roteirizacao | `radar_roteirizacao` | `roteirizacao` / `roteirizacao` |
| (somente leitura) | todos | `radar_ro` / `radar_ro` |

O `gateway` é stateless e não tem banco. Cada usuário só conecta no banco do próprio serviço (`CONNECT` revogado de `PUBLIC`), o que reforça a regra de não acessar o schema de outro serviço. O `radar_ro` só lê.

Exemplo, para rodar o Flyway do `estoque`:

```bash
export RADAR_DB_URL=jdbc:postgresql://postgres:5432/radar_estoque
export RADAR_DB_USER=estoque
export RADAR_DB_PASSWORD=estoque
./gradlew :services:estoque:flywayInfo
```

Os scripts de `postgres/init/` só rodam com o volume vazio. Para recriar os bancos do zero: **Dev Containers: Rebuild Container** e, antes, `docker volume rm radar-devcontainer_radar-pgdata` no host (apaga os dados locais).

## Testcontainers

Os testes de integração sobem seus próprios PostgreSQL no Docker do host. O compose define `TESTCONTAINERS_HOST_OVERRIDE=host.docker.internal` e o mapeamento `host-gateway` para o workspace alcançar esses contêineres.

## Observações

- **Fila/mensageria**: o HLA prevê adaptadores de mensageria mas não escolhe o broker; por isso não há broker aqui. Adicione o serviço ao `docker-compose.yml` quando houver ADR.
- **`infra/docker/docker-compose.yml`** (ambiente local fora do Dev Container) ainda não existe. Dentro do Dev Container, o PostgreSQL já sobe automaticamente; os comandos `docker compose -f infra/docker/...` do `CLAUDE.md` valem para quem não usa o Dev Container.
- **SELinux** (Fedora/RHEL): os bind mounts usam `:z`, que reetiqueta o diretório do repositório no host.
- **Segredos**: nada aqui é segredo real. Credenciais reais nunca entram no Dev Container nem no repositório.
