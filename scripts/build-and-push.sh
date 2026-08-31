#!/usr/bin/env bash
# Construye y publica en Docker Hub las 4 imagenes del proyecto final.
# Requiere haber ejecutado antes: docker login -u oliver21dilan

set -euo pipefail

DOCKER_USER="oliver21dilan"
VERSION="1.0"
PLATFORM="linux/amd64"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

SERVICES=(
    "frontend:frontend:proyecto_final_frontend"
    "backend:backend:proyecto_final_backend"
    "database:database:proyecto_final_database"
    "dashboard:dashboard:proyecto_final_dashboard"
)

echo "============================================================"
echo " Recuerda haber ejecutado antes: docker login -u $DOCKER_USER"
echo "============================================================"

echo ""
echo "--- FASE 1: build de las 4 imagenes (--platform $PLATFORM) ---"
echo ""

for entry in "${SERVICES[@]}"; do
    IFS=":" read -r name path repo <<< "$entry"
    image="$DOCKER_USER/$repo"

    echo "==> Construyendo $name: $image:$VERSION y $image:latest"

    if ! docker build --platform "$PLATFORM" -t "$image:$VERSION" -t "$image:latest" "$path"; then
        echo ""
        echo "ERROR: el build de '$name' fallo. Abortando."
        exit 1
    fi

    echo "==> Build de $name OK"
    echo ""
done

echo "--- FASE 2: push de las 8 etiquetas a Docker Hub ---"
echo ""

for entry in "${SERVICES[@]}"; do
    IFS=":" read -r name path repo <<< "$entry"
    image="$DOCKER_USER/$repo"

    for tag in "$VERSION" "latest"; do
        echo "==> Publicando $image:$tag"

        if ! docker push "$image:$tag"; then
            echo ""
            echo "ERROR: el push de '$image:$tag' fallo. Abortando."
            exit 1
        fi
    done
done

echo ""
echo "============================================================"
echo " Las 8 etiquetas se publicaron correctamente en Docker Hub."
echo "============================================================"
