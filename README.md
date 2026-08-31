# Proyecto Final — Contenedores y Despliegue de Aplicaciones

Sistema multi-servicio para gestionar un catálogo de películas y series (**Media**),
compuesto por **4 tecnologías** independientes, cada una con su propio Dockerfile,
construidas y publicadas como imágenes propias en Docker Hub.

| # | Tecnología      | Descripción                                                  |
|---|------------------|---------------------------------------------------------------|
| 1 | **Frontend**     | Angular (standalone) servido por Nginx, que hace de proxy inverso hacia el backend |
| 2 | **Backend**      | API REST con Spring Boot 4.1.0 (Java 17) para el CRUD de `media` |
| 3 | **Base de datos**| PostgreSQL 16 con esquema y datos semilla precargados         |
| 4 | **Dashboard**    | Grafana 11.3.0 con datasource y dashboard "Media Analytics" pre-provisionados |

---

## Arquitectura

```
                                   ┌──────────────────────────┐
                                   │        Navegador          │
                                   └─────────────┬──────────────┘
                                                  │  http://localhost:4200
                                                  ▼
                                   ┌──────────────────────────┐
                                   │   angular-frontend        │
                                   │   (Angular + Nginx)        │
                                   │   puerto 4200 -> 80        │
                                   └─────────────┬──────────────┘
                                                  │  proxy_pass /api/
                                                  │  http://spring-backend:8080
                                                  ▼
                                   ┌──────────────────────────┐
                                   │   spring-backend          │
                                   │   (Spring Boot API REST)   │
                                   │   puerto 8081 -> 8080      │
                                   └─────────────┬──────────────┘
                                                  │  JDBC
                                                  │  postgres-db:5432
                                                  ▼
                                   ┌──────────────────────────┐
                     ┌────────────│   postgres-db              │
                     │  SQL       │   (PostgreSQL 16)           │
                     │            │   puerto 5432 -> 5432       │
                     │            └──────────────────────────┘
                     ▼
      ┌──────────────────────────┐
      │   grafana-dashboard        │   http://localhost:3000
      │   (Grafana 11.3.0)         │   (acceso anónimo, rol Viewer)
      │   puerto 3000 -> 3000      │
      └──────────────────────────┘

  Todos los servicios comparten la red bridge "media-network" y se
  comunican SIEMPRE por nombre de servicio (nunca localhost ni IP fija).
```

---

## Servicios

| Servicio            | Imagen Docker Hub                              | Puerto host | Puerto contenedor | Función                              |
|----------------------|-------------------------------------------------|:-----------:|:------------------:|----------------------------------------|
| `postgres-db`        | `oliver21dilan/proyecto_final_database:1.0`     | 5432        | 5432                | Base de datos PostgreSQL con datos semilla |
| `spring-backend`     | `oliver21dilan/proyecto_final_backend:1.0`      | 8081        | 8080                | API REST del CRUD de `media`          |
| `angular-frontend`   | `oliver21dilan/proyecto_final_frontend:1.0`     | 4200        | 80                  | Interfaz web + proxy inverso a la API |
| `grafana-dashboard`  | `oliver21dilan/proyecto_final_dashboard:1.0`    | 3000        | 3000                | Dashboard analítico "Media Analytics" |

---

## Requisitos previos

- **Docker Desktop** (incluye Docker Engine + Docker Compose v2)
- Nada más. No se necesita Java, Node, Angular CLI ni PostgreSQL instalados en la máquina.

---

## Opción A — Desarrollo (construye las imágenes localmente)

Usa esta opción si tienes el código fuente completo (este repositorio).

```bash
git clone https://github.com/polantamba/tallerunodockers.git
cd tallerunodockers
docker compose up --build
```

Esto construye las 4 imágenes desde `backend/`, `frontend/`, `database/` y `dashboard/`
y levanta todo el sistema. La primera vez tarda varios minutos (descarga de
dependencias Maven y npm). Las siguientes veces es más rápido gracias a la caché
de Docker.

Para bajar todo (sin borrar los datos):
```bash
docker compose down
```

Para bajar todo y borrar también los volúmenes (reinicia la base de datos y Grafana
desde cero):
```bash
docker compose down -v
```

---

## Opción B — Ejecutar desde Docker Hub (entrega / máquina del docente)

Esta opción **NO requiere el código fuente**, solo Docker. Es la forma en que se
evalúa la entrega.

1. Descarga únicamente estos dos archivos (no hace falta clonar el repo completo):
   - [`docker-compose.hub.yml`](docker-compose.hub.yml)
   - [`.env.example`](.env.example) (renómbralo a `.env`, opcional)

2. En una carpeta vacía, con esos dos archivos dentro:

```bash
docker compose -f docker-compose.hub.yml up -d
```

Docker descargará automáticamente las 4 imágenes públicas desde Docker Hub
(`oliver21dilan/proyecto_final_*:1.0`) y levantará el sistema completo.

3. Espera a que los 4 servicios estén `healthy`:
```bash
docker compose -f docker-compose.hub.yml ps
```

4. Para detener todo:
```bash
docker compose -f docker-compose.hub.yml down
```

---

## URLs de acceso

| Servicio            | URL                                                          |
|-----------------------|--------------------------------------------------------------|
| Frontend (app web)    | http://localhost:4200                                        |
| Backend (API REST)    | http://localhost:8081/api/media                              |
| Backend (health)      | http://localhost:8081/actuator/health                        |
| Base de datos         | `localhost:5432` (usuario/clave según `.env`)                |
| Grafana (dashboard)   | http://localhost:3000/d/media-analytics/media-analytics (acceso anónimo, sin login) |

---

## Comandos de verificación y monitoreo

```bash
docker ps                         # contenedores corriendo y su estado (healthy/unhealthy)
docker images                     # imágenes locales (incluye las 4 del proyecto)
docker compose logs -f            # logs en vivo de todos los servicios
docker compose logs -f spring-backend   # logs de un servicio en particular
docker stats                      # uso de CPU/memoria en tiempo real por contenedor
docker volume ls                  # volúmenes nombrados (postgres_data, grafana_data)
docker compose ps                 # estado de los servicios definidos en el compose
```

---

## Ejemplos de prueba del CRUD con curl

```bash
# Listar todos los registros
curl http://localhost:4200/api/media

# Obtener uno por id
curl http://localhost:4200/api/media/1

# Crear uno nuevo
curl -X POST http://localhost:4200/api/media \
  -H "Content-Type: application/json" \
  -d '{"titulo":"Oppenheimer","tipo":"pelicula","anio":2023,"calificacion":8.6,"visto":true}'

# Actualizar (reemplaza {id} por el id devuelto en el POST)
curl -X PUT http://localhost:4200/api/media/{id} \
  -H "Content-Type: application/json" \
  -d '{"titulo":"Oppenheimer","tipo":"pelicula","anio":2023,"calificacion":9.0,"visto":true}'

# Eliminar
curl -X DELETE http://localhost:4200/api/media/{id}
```

> Nota: se puede usar tanto `http://localhost:4200/api/media` (a través del proxy de
> Nginx, igual que lo hace la app Angular) como `http://localhost:8081/api/media`
> (directo al backend).

---

## Publicar las imágenes en Docker Hub (solo para el autor del proyecto)

Ver [`scripts/build-and-push.ps1`](scripts/build-and-push.ps1) (Windows) o
[`scripts/build-and-push.sh`](scripts/build-and-push.sh) (Linux/Mac). Ambos:

- Construyen las 4 imágenes con `--platform linux/amd64`
- Etiquetan cada una con `:1.0` y `:latest`
- Publican las 8 etiquetas resultantes en Docker Hub
- Abortan de inmediato si algún build o push falla

```powershell
# Windows (PowerShell)
docker login -u oliver21dilan
.\scripts\build-and-push.ps1
```

```bash
# Linux / Mac
docker login -u oliver21dilan
./scripts/build-and-push.sh
```

---

## Solución de problemas comunes

| Problema | Causa probable | Solución |
|----------|-----------------|----------|
| Un servicio queda en `unhealthy` o `starting` indefinidamente | El servicio del que depende (`postgres-db`, `spring-backend`) aún no está listo | Espera unos segundos más y revisa `docker compose logs -f <servicio>` |
| El frontend muestra "No se pudo conectar con la API" | El backend no está `healthy` todavía, o el proxy de Nginx no resuelve `spring-backend` | Verifica `docker compose ps` y que ambos estén en la misma red (`media-network`) |
| Puerto ya en uso (`port is already allocated`) | Ya tienes otro proceso u otro proyecto usando ese puerto (4200, 8081, 5432 o 3000) | Detén el otro proceso o cambia el mapeo de puertos en el `.env` / compose |
| Grafana pide login | `GF_AUTH_ANONYMOUS_ENABLED` no llegó como `"true"` al contenedor | Revisa las variables de entorno del servicio `grafana-dashboard` en el compose usado |
| El dashboard de Grafana muestra "No data" | El datasource no pudo conectar a `postgres-db`, o las credenciales no coinciden | Revisa `docker compose logs -f grafana-dashboard` y que `POSTGRES_USER`/`POSTGRES_PASSWORD` sean iguales en `postgres-db` y `grafana-dashboard` |
| `docker compose -f docker-compose.hub.yml up` falla con "pull access denied" | El repositorio de Docker Hub no es público o el nombre de imagen tiene un typo | Verifica que las 4 imágenes existan públicamente en https://hub.docker.com/u/oliver21dilan |
| Cambios en el código no se reflejan | Estás usando `docker-compose.hub.yml` (imágenes ya publicadas) en vez de `docker-compose.yml` (build local) | Usa `docker compose up --build` con el compose de desarrollo, o vuelve a publicar la imagen con los scripts de push |

---

## Estructura del repositorio

```
tallerunodockers/
├── backend/                  # Spring Boot 4.1.0 (Java 17) — API REST
├── frontend/                 # Angular + Nginx — interfaz web
├── database/                 # PostgreSQL 16 — esquema + datos semilla
├── dashboard/                # Grafana 11.3.0 — datasource + dashboard provisionados
├── scripts/
│   ├── build-and-push.ps1    # publicación en Docker Hub (Windows)
│   └── build-and-push.sh     # publicación en Docker Hub (Linux/Mac)
├── docker-compose.yml        # DESARROLLO: construye las 4 imágenes localmente
├── docker-compose.hub.yml    # ENTREGA: solo hace pull de Docker Hub, sin build
├── .env.example               # variables de entorno documentadas
└── README.md
```
