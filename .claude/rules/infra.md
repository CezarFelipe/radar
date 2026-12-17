---
paths:
  - "infra/**"
  - ".devcontainer/**"
  - ".github/**"
---

# Regras de infraestrutura e CI/CD

- `.devcontainer/`: ambiente de desenvolvimento (Dockerfile, compose, PostgreSQL com um banco/usuário por serviço). Credenciais ali são descartáveis e só para uso local; nunca coloque segredos reais. Mantenha versões (Java, Node, PostgreSQL) alinhadas ao HLA e aos Dockerfiles de `infra/docker/`.
- `infra/docker/`: Dockerfiles e `docker-compose.yml` para ambiente local (PostgreSQL, serviços e dependências). Qualquer dev deve subir tudo com um comando.
- `infra/k8s/`: Deployments, Services, Ingress e ConfigMaps. Todo Deployment define health checks (Spring Actuator: liveness/readiness), requests/limits de recursos e estratégia `RollingUpdate` (zero-downtime).
- **Segredos nunca em ConfigMap, imagem ou repositório**: usar Kubernetes Secrets. Em `infra/` só templates/placeholders (ex.: `.env.example`).
- Tráfego externo apenas HTTPS/TLS via Ingress; TLS terminado no gateway/edge.
- Pipelines GitHub Actions: build (Java 25 / Angular 22), testes unitários e de integração, análise estática e imagens Docker **apenas dos pacotes alterados** no monorepo.
- Promoção automatizada para homologação/produção com rollback rápido. Deploy em produção nunca por comando manual do agente: `kubectl apply/delete` sempre exige confirmação humana.
- Logs estruturados, métricas e rastreamento distribuído padronizados entre serviços.
