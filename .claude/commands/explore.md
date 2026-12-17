---
description: Mapear uma área do código (ou legado) e devolver um resumo orientado
argument-hint: <área, serviço, módulo ou pergunta>
allowed-tools: Read, Grep, Glob, Agent
---

Quero me orientar em: $ARGUMENTS

Delegue a exploração ao subagente `codebase-explorer` (mantém o contexto principal limpo) e devolva:

1. **Mapa**: pastas/pacotes relevantes e a responsabilidade de cada um.
2. **Fluxo principal**: do ponto de entrada (controller/consumer/rota) até a persistência, citando `arquivo:linha`.
3. **Contratos**: endpoints, eventos publicados/consumidos, tabelas tocadas.
4. **Aderência a DDD**: onde as camadas estão respeitadas e onde há violações.
5. **Pontos de atenção**: dívida técnica, código morto, testes ausentes.
6. **Por onde começar** para a mudança que eu pretendo fazer, se eu a tiver citado.

Somente leitura. Se algo não puder ser confirmado no código, diga explicitamente em vez de supor.
