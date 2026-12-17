# Documento de Visão do Produto — Aplicativo Radar

**Versão:** 1.0  
**Data:** Dezembro de 2026  
**Status:** Rascunho Inicial para Alinhamento de Stakeholders

---

## 1. Resumo Executivo e Declaração de Visão

### 1.1 Declaração de Visão (Elevator Pitch — Modelo Geoffrey Moore)

- **Para** empresas industriais, operadores logísticos e gestores de cadeia de suprimentos que atuam em operações nacionais e internacionais;
- **Que** necessitam de visibilidade integrada, controle rigoroso e previsibilidade desde o desenvolvimento do produto até a entrega final;
- **O** Aplicativo Radar é uma plataforma web responsiva de gerenciamento logístico ponta a ponta (*end-to-end*);
- **Que** centraliza e orquestra a gestão de suprimentos (compras, estoque e PCP) e a gestão de transportes (recebimento, expedição e roteirização);
- **Diferentemente de** sistemas legados fragmentados, planilhas manuais e ERPs rígidos de difícil operação em campo;
- **Nosso produto** oferece uma experiência moderna, unificada e acessível tanto em desktop quanto em dispositivos móveis, conectando a cadeia produtiva ao transporte internacional com rastreabilidade em tempo real.

---

## 2. Contexto e Declaração do Problema

Organizações com cadeias logísticas complexas frequentemente enfrentam:

1. **Silos de Informação:** Desconexão entre as áreas de Compras, Estoque, Planejamento e Controle de Produção (PCP) e Transporte, gerando rupturas de estoque ou excessos custosos.
2. **Baixa Visibilidade no Transporte Internacional e Nacional:** Dificuldade em consolidar status de recebimento, expedição e roteirização em uma única visão gerencial e operacional.
3. **Atrito na Operação em Campo:** Sistemas exclusivamente desktop dificultam o trabalho de conferentes, operadores de pátio e motoristas durante o recebimento e a expedição.
4. **Tomada de Decisão Reativa:** Falta de indicadores consolidados e alertas antecipados para gargalos produtivos e desvios de rota.

---

## 3. Objetivos do Produto e Métricas de Sucesso (KPIs)

| Objetivo Estratégico | Métrica / KPI | Meta Inicial (12 meses) |
| :--- | :--- | :--- |
| Reduzir rupturas e excessos de estoque | Acuracidade de Inventário | $\ge 98\%$ |
| Otimizar a eficiência de entregas | OTIF (*On-Time In-Full*) | $\ge 95\%$ |
| Agilizar operações de pátio | Tempo médio de *dock-to-stock* (Recebimento) | Redução de $25\%$ |
| Reduzir custos de frete e deslocamento | Custo por tonelada/km roteirizado | Redução de $15\%$ |
| Garantir adoção móvel em campo | % de movimentações registradas via mobile | $\ge 70\%$ |

---

## 4. Público-Alvo e Personas

1. **Gestor de Cadeia de Suprimentos (Supply Chain Manager):** Foco em indicadores macro, planejamento estratégico, performance de fornecedores e otimização de custos logísticos e internacionais. *(Uso predominante: Desktop)*
2. **Analista de Compras e PCP:** Responsável por cotações, pedidos de compra, acompanhamento de *lead time*, balanceamento de estoque e programação da produção. *(Uso predominante: Desktop)*
3. **Coordenador de Logística e Transporte:** Gerencia janelas de recebimento, consolidação de expedição, roteirização de frotas e acompanhamento de embarques internacionais. *(Uso híbrido: Desktop e Tablet)*
4. **Operador de Estoque / Conferente de Pátio:** Executa recebimento físico, conferência de cargas, endereçamento, separação (*picking*) e expedição. *(Uso predominante: Mobile / Coletor)*

---

## 5. Escopo Funcional e Pilares da Solução

O Aplicativo Radar é estruturado em dois grandes domínios logísticos integrados:

### 5.1 Gestão de Suprimentos

- **Compras:**
  - Gestão de requisições e ordens de compra.
  - Cadastro e homologação de fornecedores (nacionais e internacionais).
  - Controle de cotações, contratos e *lead times* de fornecimento.
  - Acompanhamento de pedidos em trânsito e alertas de atraso.
- **Estoque:**
  - Controle em tempo real de saldos, lotes, validade e endereçamento.
  - Políticas de estoque mínimo, ponto de pedido e estoque de segurança.
  - Gestão de inventários rotativos e ajustes com trilha de auditoria.
  - Suporte a múltiplos almoxarifados/centros de distribuição.
- **Planejamento e Controle de Produção (PCP):**
  - Explosão de necessidades de materiais (MRP simplificado) integrada ao estoque.
  - Programação e acompanhamento de ordens de produção (OPs).
  - Gestão de capacidade de recursos produtivos e matérias-primas.
  - Controle de apontamentos de produção e integração direta com o estoque de produtos acabados.

### 5.2 Gestão de Transportes

- **Recebimento:**
  - Agendamento de docas e janelas de descarga.
  - Conferência física e fiscal (documental) com registro ágil via mobile.
  - Registro de divergências, avarias e geração automática de ocorrências.
  - Integração imediata com a entrada de estoque (*dock-to-stock*).
- **Expedição:**
  - Consolidação de pedidos, separação (*picking*) e embalagem (*packing*).
  - Geração de romaneios, listas de carga e documentação de embarque (incluindo suporte a processos de exportação/transporte internacional).
  - Controle de carregamento, lacres e liberação de veículos.
- **Roteirização:**
  - Planejamento e otimização de rotas com base em janelas de entrega, capacidade do veículo e restrições geográficas.
  - Monitoramento do status de entregas e rastreabilidade de cargas.
  - Gestão de ocorrências em trânsito e comprovação de entrega digital (POD) via mobile.

---

## 6. Diretrizes de Plataforma, Experiência do Usuário e Requisitos Não Funcionais

- **Arquitetura Web Responsiva (*Mobile-First* para Operação):** Interface web única que se adapta fluidamente a monitores widescreen (visões analíticas e tabelas complexas), tablets e smartphones (fluxos simplificados de conferência, apontamento e consulta).
- **Usabilidade e Acessibilidade:** Design limpo, focado em produtividade, alto contraste para leitura em ambientes de armazém/pátio e navegação otimizada por teclado (desktop) e toque (mobile).
- **Segurança e Governança:** Controle de acesso baseado em papéis (RBAC), autenticação centralizada e trilha de auditoria completa para todas as movimentações de estoque, compras e expedição.
- **Escalabilidade e Integração:** Arquitetura preparada para integração via APIs (REST/eventos) com ERPs corporativos, sistemas fiscais, transportadoras e operadores de comércio exterior.

---

## 7. Escopo Fora de Foco Inicial (Não-Objetivos da V1)

Para garantir foco e agilidade na entrega inicial, não fazem parte do escopo da primeira versão:

- Desenvolvimento de aplicativo nativo dedicado (iOS/Android) — a versão inicial será exclusivamente Web Responsiva / PWA.
- Substituição completa de módulos financeiros/contábeis ou folha de pagamento (ERP).
- Automação física de armazéns via robótica ou integração direta com hardware WMS proprietário de grande porte.
- Inteligência artificial autônoma para negociação de fretes internacionais.

---

## 8. Roadmap de Alto Nível

| Fase | Foco Principal | Entregáveis-Chave |
| :--- | :--- | :--- |
| **Fase 1 — Fundação & MVP** | Suprimentos Básicos e Recebimento | Cadastro de materiais/fornecedores, Compras essenciais, Controle de Estoque e Recebimento Mobile. |
| **Fase 2 — Operação Integrada** | PCP e Expedição | Ordens de Produção (PCP), apontamentos, Separação/Expedição e painéis gerenciais. |
| **Fase 3 — Mobilidade & Rotas** | Roteirização e Comércio Exterior | Motor de roteirização, comprovante de entrega digital (POD) e visibilidade de transporte internacional. |
| **Fase 4 — Otimização** | Inteligência e Integrações | APIs avançadas de integração com ERPs/transportadoras, alertas preditivos e analytics avançado. |

---

## 9. Riscos e Premissas

### 9.1 Premissas

- As operações de armazém e pátio possuem conectividade Wi-Fi ou 4G/5G estável para uso da aplicação web responsiva.
- Haverá patrocínio executivo para alinhamento dos processos entre as áreas de Suprimentos, Produção e Transporte.

### 9.2 Principais Riscos e Mitigações

- **Resistência à adoção em campo:** Mitigar com design simplificado no mobile, testes de usabilidade com operadores reais e treinamento prático.
- **Qualidade dos dados legados:** Mitigar com etapa dedicada de saneamento e padronização de cadastros (SKUs, fornecedores, rotas) antes do *go-live*.
- **Complexidade do transporte internacional:** Mitigar tratando os fluxos de importação/exportação em marcos incrementais (visibilidade documental e status antes de integrações alfandegárias complexas).