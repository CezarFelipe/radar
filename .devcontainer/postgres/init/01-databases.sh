#!/usr/bin/env bash
# Executado pelo entrypoint do PostgreSQL apenas na primeira inicialização do volume
# (diretório de dados vazio). Cria um banco e um usuário por microsserviço, seguindo
# "Database per Service" (HLA §3.3). Credenciais descartáveis, SOMENTE para uso local.
set -euo pipefail

# Nomes de serviço com "_" (hífen não é bom em identificadores SQL).
# O gateway é stateless e não tem banco.
SERVICES="iam compras estoque pcp recebimento_expedicao roteirizacao"

for svc in $SERVICES; do
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres <<SQL
CREATE ROLE ${svc} LOGIN PASSWORD '${svc}';
CREATE DATABASE radar_${svc} OWNER ${svc};
-- Isolamento: só o dono (e o papel somente leitura) conecta no banco do serviço.
REVOKE CONNECT ON DATABASE radar_${svc} FROM PUBLIC;
SQL
done

# Papel somente leitura para inspeção (DBeaver, MCP do Claude), sem escrita.
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres <<SQL
CREATE ROLE radar_ro LOGIN PASSWORD 'radar_ro' IN ROLE pg_read_all_data;
SQL

for svc in $SERVICES; do
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
    -c "GRANT CONNECT ON DATABASE radar_${svc} TO radar_ro;"
done
