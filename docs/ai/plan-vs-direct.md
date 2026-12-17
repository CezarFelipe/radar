# Plan mode ou execução direta?

Regra de bolso: **planeje quando errar o caminho é caro; execute direto quando o caminho é óbvio e a mudança é reversível e pequena.**

## Use plan mode (`/plan-feature`) quando

- A mudança toca **vários arquivos** ou **mais de um serviço** (ex.: Recebimento → evento → Estoque).
- Há **migração Flyway**, mudança de schema ou de **contrato OpenAPI/evento**.
- É um **novo bounded context**, aggregate ou fluxo de negócio (Compras, PCP, Roteirização).
- Existem **várias abordagens válidas** e a escolha tem consequência arquitetural (consistência entre domínios, idempotência, auditoria).
- O código é **desconhecido ou legado**: explore (`/explore`) antes de propor mudança.
- Impacta segurança (RBAC, segredos), infra (K8s, CI/CD) ou escopo da V1.
- O requisito é **ambíguo**: o plano é o momento de levantar perguntas.

## Execute direto quando

- Correção **localizada** com causa clara (stack trace aponta a linha; bug de uma função).
- Mudança em **um arquivo** com escopo explícito (renomear, ajustar validação, texto de tela).
- Adicionar **teste** para código existente (`/gen-tests`).
- Ajuste de **documentação** sem decisão nova.
- Boilerplate com padrão já definido (`/new-usecase`, `/new-migration` em serviço com exemplos).
- Você consegue descrever o diff em uma frase.

## Zona cinzenta

| Situação | Recomendação |
| :--- | :--- |
| Bug cuja causa é desconhecida | Comece em modo exploratório (`/explore`); vira plano se a causa estiver em mais de um lugar |
| Refatoração mecânica ampla | Plano curto (critério de equivalência + como validar), depois execução em lotes |
| Plano ficou grande | Quebre em passos entregáveis, um commit por passo |
| Execução direta revelou escopo maior | Pare, volte ao plan mode; não "continue por inércia" |

## Como combinar

1. Explorar em subagente (`codebase-explorer`) → contexto principal limpo.
2. Planejar (plan mode) → plano revisado por uma pessoa.
3. Executar em passos pequenos, testando a cada passo.
4. Revisar (`/review-arch`) e só então commitar.
