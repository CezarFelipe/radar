---
paths:
  - "docs/**"
  - "README.md"
  - "CLAUDE.md"
---

# Regras de documentação

- Idioma: português (pt-BR). Manter o tom e a formatação dos documentos existentes (tabelas Markdown, termos em *itálico* quando estrangeiros).
- `docs/business/product.vision.md` = escopo e produto. `docs/architecture/hla.md` = decisões técnicas. Não duplique conteúdo entre eles: referencie.
- Decisões arquiteturais novas ou que alterem o HLA viram ADR em `docs/architecture/adr/NNNN-titulo.md` (contexto, decisão, consequências, status).
- Contratos de API (OpenAPI) em `docs/architecture/`, versionados junto ao código do serviço correspondente.
- Mudou escopo, stack ou fluxo → atualize o README e, se aplicável, o `CLAUDE.md` no mesmo PR.
- Commits que tocam só documentação usam o tipo `docs`.
- Não invente métricas, prazos ou decisões: se faltar informação, sinalize como pendência.
