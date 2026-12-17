---
paths:
  - "apps/web-mobile/**"
---

# Regras do frontend (Angular 22 + Tailwind CSS)

- Dependências via **npm**: `package-lock.json` sempre versionado junto com `package.json`; reproduza ambiente com `npm ci`; adicione com `npm install <pkg>` em commit `chore` separado; rode `npm audit` ao atualizar; atualizações do Angular via `ng update`.
- Aplicação única responsiva (PWA). **Não** criar apps separados para desktop e mobile nem depender de código nativo.
- Mobile-first nos fluxos operacionais (Recebimento, Conferência, Expedição, POD): alvos de toque amplos, poucas etapas, alto contraste, funcional em coletor.
- Desktop: visões densas e analíticas (tabelas complexas, filtros, painéis) para Compras, PCP e Supply Chain, com navegação por teclado.
- Estilização via utilitários Tailwind; evite CSS customizado quando houver utilitário equivalente. Componentes reutilizáveis em módulo/pasta compartilhada.
- O frontend fala **somente com o API Gateway**; nunca chame microsserviços diretamente.
- Autenticação e papéis (RBAC) refletidos na UI (rotas e ações protegidas), sem substituir a validação no backend.
- Tipos de API derivados dos contratos OpenAPI em `docs/architecture/`; não duplique modelos à mão.
- Acessibilidade: rótulos, foco visível, contraste adequado para ambiente de armazém/pátio.
- Todo componente novo com teste; fluxos críticos com teste E2E.
