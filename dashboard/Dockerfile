FROM grafana/grafana:11.3.0

LABEL maintainer="oliver21dilan"
LABEL project="proyecto-final-tallerunodockers"
LABEL version="1.0"

COPY provisioning/ /etc/grafana/provisioning/

EXPOSE 3000

HEALTHCHECK --interval=10s --timeout=5s --start-period=15s --retries=5 \
    CMD wget --no-verbose --tries=1 --spider http://127.0.0.1:3000/api/health || exit 1
