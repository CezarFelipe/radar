# Clonando o projeto Radar via Git (SSH)

Guia para obter o código-fonte do Radar, configurar a identidade Git e começar a trabalhar seguindo o fluxo do projeto (Git Flow e Conventional Commits, conforme o [HLA §5](../architecture/hla.md)).

**Repositório:** `git@github.com:CezarFelipe/radar.git`

## 1. Pré-requisitos

| Item | Observação |
| :--- | :--- |
| Git | Versão 2.40 ou superior (`git --version`) |
| Cliente SSH | OpenSSH (`ssh -V`). No Windows, use WSL2 |
| Conta no GitHub | Com **acesso ao repositório** (peça convite ao responsável se for privado) |
| Chave SSH cadastrada | Veja a seção 2 |
| Docker + VS Code com Dev Containers | Opcional, para o ambiente de desenvolvimento padronizado (seção 6) |

## 2. Chave SSH

Se você já tem uma chave cadastrada no GitHub e `ssh -T git@github.com` responde com seu usuário, pule para a seção 3.

### 2.1 Gerar

```bash
ssh-keygen -t ed25519 -C "seu-email@exemplo.com" -f ~/.ssh/id_ed25519_github
```

Defina uma **passphrase**. Nunca compartilhe o arquivo sem `.pub` (chave privada).

### 2.2 Cadastrar no GitHub

1. Copie o conteúdo de `~/.ssh/id_ed25519_github.pub`.
2. No GitHub: **Settings → SSH and GPG keys → New SSH key**.
3. Tipo **Authentication Key**, cole a chave e salve.

> O GitHub não aceita a mesma chave em duas contas. Use uma chave por conta, e **não reaproveite chaves corporativas** em contas pessoais.

### 2.3 Configurar o SSH

Edite `~/.ssh/config` (é um arquivo: use `nano ~/.ssh/config`, não `cd`):

```sshconfig
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github
    IdentitiesOnly yes
    AddKeysToAgent yes
```

`IdentitiesOnly yes` impede o SSH de oferecer outras chaves que você tenha, o que causa `Permission denied` quando há várias. Depois:

```bash
chmod 600 ~/.ssh/config
```

Se você usa `github.com` com **duas contas** na mesma máquina, crie um apelido por conta (`Host github-radar`, com `HostName github.com` e a respectiva chave) e use `git@github-radar:CezarFelipe/radar.git` no clone.

### 2.4 Testar

```bash
ssh -T git@github.com
```

Resposta esperada: `Hi <seu-usuario>! You've successfully authenticated, but GitHub does not provide shell access.`

Na primeira conexão o SSH pergunta se confia no host. Compare o fingerprint ED25519 exibido com o oficial publicado em [GitHub's SSH key fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) antes de digitar `yes`.

## 3. Clonar

```bash
git clone git@github.com:CezarFelipe/radar.git
cd radar
```

A branch padrão do repositório é `develop` (integração contínua). A `main` representa produção e só recebe código via `release/*` ou `hotfix/*`.

```bash
git branch -a        # lista as branches locais e remotas
git status           # deve informar "nothing to commit, working tree clean"
```

## 4. Configurar a identidade (por repositório)

Configure **dentro do clone**, sem alterar a configuração global. Isso evita que commits saiam com o e-mail errado (por exemplo o corporativo):

```bash
git config user.name  "Seu Nome"
git config user.email "seu-email-do-github@exemplo.com"
git config --local --list | grep user          # confira
```

Use o e-mail cadastrado na sua conta GitHub (ou o endereço `noreply` da conta, se você mantém o e-mail privado), para os commits serem associados ao seu perfil.

## 5. Fluxo de trabalho (Git Flow)

| Branch | Origem | Destino | Uso |
| :--- | :--- | :--- | :--- |
| `main` | | | Produção; protegida (PR com revisão e pipeline verde) |
| `develop` | | | Integração para a próxima release; protegida |
| `feature/*` | `develop` | `develop` | Novas funcionalidades |
| `release/*` | `develop` | `main` e `develop` | Estabilização da versão |
| `hotfix/*` | `main` | `main` e `develop` | Correção crítica em produção |

### 5.1 Começar uma tarefa

```bash
git switch develop
git pull --ff-only                              # atualiza sem criar merge acidental
git switch -c feature/estoque-saldo-por-lote    # feature/<contexto>-<descricao-curta>
```

Use minúsculas e hífens. O prefixo do contexto é o nome do serviço (`estoque`, `compras`, `recebimento-expedicao`) ou `web-mobile`, `infra`, `docs`.

### 5.2 Commitar (Conventional Commits, obrigatório)

Formato: `tipo(escopo opcional): resumo no imperativo`, com até 72 caracteres.

| Tipo | Uso |
| :--- | :--- |
| `feat` | Nova funcionalidade ou capacidade de negócio |
| `chore` | Manutenção, build, dependências ou infra sem mudança de comportamento |
| `docs` | Alterações exclusivas de documentação |
| `test` | Testes unitários, de integração ou E2E |

```bash
git add <arquivos>                 # prefira arquivos explícitos a "git add ." às cegas
git status                         # confirme que não há segredos (.env, chaves, tokens)
git commit -m "feat(estoque): registrar saldo por lote"
```

Mude documentação junto com o código e em commit `docs` quando for só documentação.

### 5.3 Publicar e abrir Pull Request

```bash
git push -u origin feature/estoque-saldo-por-lote
```

No GitHub, abra o PR **para `develop`** (ou, para `release/*`/`hotfix/*`, conforme a tabela acima). Todo PR exige revisão e pipeline verde antes do merge. Não faça push direto em `main` ou `develop`, nem `git push --force` em branches compartilhadas.

## 6. Ambiente de desenvolvimento

Depois do clone, o caminho recomendado é abrir o repositório no **Dev Container**, que já traz Java 25, Node, Docker CLI, PostgreSQL (um banco por serviço) e Claude Code:

1. Abra a pasta `radar` no VS Code.
2. Execute **Dev Containers: Reopen in Container**.

Detalhes em [`.devcontainer/README.md`](../../.devcontainer/README.md). Os comandos de build e teste ficam no [`CLAUDE.md`](../../CLAUDE.md) (seção Comandos). Para trabalhar com o Claude Code, veja o [guia Agent-First](../ai/README.md).

> Dentro do Dev Container, o Git usa o diretório do repositório do host. Se aparecer `detected dubious ownership`, rode `git config --global --add safe.directory /workspaces/radar` (o `post-create.sh` já faz isso). Para o push funcionar de dentro do contêiner, o agente SSH do host é encaminhado automaticamente pelo VS Code; confirme com `ssh -T git@github.com` no terminal do contêiner.

## 7. Segurança e boas práticas

- **Nunca** versione `.env`, chaves privadas, tokens ou credenciais. O `.gitignore` do repositório já bloqueia `.env*` (exceto `.env.example`), `*.pem` e `*.key`; mesmo assim, revise `git status` antes de cada commit.
- Se um segredo for commitado por engano, **considere-o vazado**: revogue-o imediatamente e avise o responsável. Remover o commit não basta.
- Guarde a chave privada com permissão restrita (`chmod 600 ~/.ssh/id_ed25519_github`) e use sempre passphrase.
- Remova do GitHub (Settings → SSH and GPG keys) chaves de máquinas que você não usa mais.

## 8. Problemas comuns

| Sintoma | Causa provável | Solução |
| :--- | :--- | :--- |
| `Permission denied (publickey)` | Chave não cadastrada, ou SSH oferecendo outra chave | Cadastre a `.pub` no GitHub e use `IdentitiesOnly yes` com o `IdentityFile` correto. Diagnóstico: `ssh -vT git@github.com` |
| `Repository not found` | Sem acesso ao repositório ou URL errada | Confirme a URL e peça acesso ao responsável (repositório privado) |
| `Host key verification failed` | Entrada antiga/divergente em `~/.ssh/known_hosts` | `ssh-keygen -R github.com`, reconecte e confira o fingerprint oficial |
| `Bad owner or permissions on ~/.ssh/config` | Permissões abertas demais | `chmod 700 ~/.ssh && chmod 600 ~/.ssh/config` |
| `Could not resolve hostname github.com` | Sem rede, DNS ou proxy | Teste a conexão; em rede corporativa, verifique proxy e se a porta 22 está liberada |
| Porta 22 bloqueada | Firewall | Use SSH sobre HTTPS: `Host github.com` com `HostName ssh.github.com` e `Port 443` |
| Commits aparecem com e-mail/usuário errado | Identidade global em vez da local | Siga a seção 4 e ajuste o último commit com `git commit --amend --reset-author` (apenas se ainda não publicado) |
| `detected dubious ownership` | Repositório pertence a outro usuário (comum em contêineres) | `git config --global --add safe.directory <caminho>` |
| Fim de linha `CRLF` em scripts `.sh` | Clone em Windows sem `.gitattributes` aplicado | O repositório normaliza para LF via `.gitattributes`; reclone ou rode `git add --renormalize .` |
