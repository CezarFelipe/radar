#!/usr/bin/env bash
# Roda uma vez após a criação do contêiner de desenvolvimento.
set -uo pipefail

cd /workspaces/radar

git config --global --add safe.directory /workspaces/radar

echo "== Ferramentas =="
java -version 2>&1 | head -n 1
node --version
npm --version
docker --version 2>/dev/null || echo "docker: indisponível (docker-outside-of-docker não montou o socket)"
kubectl version --client 2>/dev/null | head -n 1 || true
command -v claude >/dev/null && echo "claude: $(claude --version 2>/dev/null)" || echo "claude: não instalado"

echo "== PostgreSQL =="
if pg_isready -h "${RADAR_DB_HOST:-postgres}" -p "${RADAR_DB_PORT:-5432}" >/dev/null 2>&1; then
  echo "ok em ${RADAR_DB_HOST:-postgres}:${RADAR_DB_PORT:-5432}"
else
  echo "indisponível em ${RADAR_DB_HOST:-postgres}:${RADAR_DB_PORT:-5432}"
fi

# Aquece o wrapper do Gradle (baixa a versão fixada) quando o build existir.
if [ -x ./gradlew ]; then
  echo "== Gradle =="
  ./gradlew --version | sed -n 3p
fi

# Instala dependências do frontend somente quando o app existir.
if [ -f apps/web-mobile/package-lock.json ]; then
  echo "== npm ci (apps/web-mobile) =="
  (cd apps/web-mobile && npm ci)
fi
