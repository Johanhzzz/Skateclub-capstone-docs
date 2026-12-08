# Docker — SkateClub

Contenerización del backend de SkateClub (API FastAPI + PostgreSQL 15 / PostGIS 3.3).
Copia de los archivos del repositorio backend (`skate-app-backend`) al cierre de la Fase 2, para revisión.

| Archivo | Qué hace |
|---|---|
| [`Dockerfile`](Dockerfile) | Imagen de la API: Python 3.10-slim, dependencias de `requirements.txt` y Gunicorn con workers Uvicorn en el puerto 8000 (configurable con `PORT`). |
| [`docker-compose.yml`](docker-compose.yml) | Levanta dos servicios: `db` (PostGIS 15-3.3, con healthcheck y volumen persistente) y `backend` (la API, que espera a que la base esté sana, crea el esquema con `scripts/init_local_db.py` y arranca Gunicorn). |
| [`.env.example`](.env.example) | Plantilla de variables de entorno: base de datos, JWT, correo, Supabase, Google/Gemini y `DEBUG`. Se copia a `.env` y se completa; el `.env` real nunca se sube. |

## Cómo levantar el sistema

Requisitos: Docker Desktop (o Docker Engine + Compose v2) y el repositorio backend clonado.

```bash
git clone https://github.com/vbvsoneprojects/skate-app-backend.git
cd skate-app-backend
cp .env.example .env          # completar POSTGRES_PASSWORD y JWT_SECRET_KEY como mínimo
docker compose up -d --build  # base + API
docker compose ps             # ambos servicios en estado "running" / "healthy"
```

- API: http://localhost:8000 · documentación interactiva (Swagger): http://localhost:8000/docs
- Base de datos desde el equipo: `localhost:5433` (usuario `postgres`, base `skate_app`).
- Detener: `docker compose down` · borrar también los datos: `docker compose down -v`.

## Ejecutar las pruebas dentro del contenedor

```bash
docker compose exec backend pip install -r requirements-dev.txt
docker compose exec -w /app backend python3 -m pytest tests -v --ignore=tests/rendimiento
```

Detalle de la suite y resultados en [`../pruebas/`](../pruebas/).

## Docker y el despliegue en producción

Docker se usa como **entorno local reproducible** para desarrollo y pruebas (el mismo esquema que en la nube).
Producción corre en **Vercel** (serverless) con la base en **Supabase** (PostgreSQL + PostGIS); este ajuste está
justificado como A3 en el Informe Final. El paso a paso completo está en el
[Manual Técnico y Guía de Despliegue (DOC-09)](../../../Evidencias%20de%20documentaci%C3%B3n/Manual_Despliegue_Docker_SkateClub_v1.1.docx).
