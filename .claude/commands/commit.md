---
description: Criar commit Conventional Commits (feat, chore, docs, test) a partir das mudanças atuais
argument-hint: [dica de escopo ou mensagem]
allowed-tools: Bash(git status), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---

Faça o commit das mudanças atuais. Dica do usuário: $ARGUMENTS

1. Rode `git status`, `git diff` (staged e unstaged) e `git log -5 --oneline` para ver o estilo do histórico.
2. Escolha **um** tipo do HLA: `feat` (capacidade de negócio), `chore` (build/deps/infra sem mudança de comportamento), `docs` (só documentação), `test` (só testes). Escopo opcional = serviço/app.
3. Se o diff mistura tipos ou serviços, proponha dividir em commits separados e peça confirmação.
4. Nunca inclua `.env*`, chaves ou segredos; se aparecerem no diff, pare e avise.
5. Estando em `main` ou `develop`, **não commite**: sugira criar `feature/*` a partir de `develop`.
6. Mensagem: `tipo(escopo): resumo imperativo` (≤ 72 caracteres), corpo opcional explicando o porquê.
7. Não faça push.
