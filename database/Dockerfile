FROM postgres:16-alpine

LABEL maintainer="oliver21dilan"
LABEL project="proyecto-final-tallerunodockers"
LABEL version="1.0"
LABEL description="PostgreSQL con esquema e datos semilla precargados para la app Media"

COPY init/01-schema.sql /docker-entrypoint-initdb.d/01-schema.sql

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=5 \
    CMD pg_isready -U "${POSTGRES_USER:-mediauser}" -d "${POSTGRES_DB:-mediadb}" || exit 1
