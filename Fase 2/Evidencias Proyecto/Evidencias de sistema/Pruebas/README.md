# Pruebas — SkateClub

Evidencia de pruebas del Proyecto APT: plan, código de las pruebas, pipeline y resultados.

## 1. Plan de pruebas

[Plan de Pruebas y QA (DOC-07)](../../Evidencias%20de%20documentaci%C3%B3n/Plan_Pruebas_QA_SkateClub_v1.0.docx): alcance, tipos de prueba, criterios de aceptación y entorno.
Los resultados se resumen en la sección 7 del Informe Final de la Fase 2.

## 2. Código de las pruebas ([`codigo/`](codigo/))

Copia de la carpeta `tests/` del repositorio backend al cierre de la Fase 2. **61 casos automatizados con pytest** contra una base PostgreSQL + PostGIS real.

| Archivo | Tipo | Casos | Qué verifica |
|---|---|---|---|
| [`test_autenticacion.py`](codigo/test_autenticacion.py) | Unitarias / integración | 11 | Registro y login con bcrypt, emisión de JWT de acceso y refresh, rotación, revocación y detección de reutilización (HDU-22). |
| [`test_perfil.py`](codigo/test_perfil.py) | Integración | 7 | Perfil skater: lectura, edición propia y que el email solo lo vea el dueño o un admin (HDU-05). |
| [`test_seguridad_negativa.py`](codigo/test_seguridad_negativa.py) | Seguridad (negativas) | 26 | Lo que **no** debe poder hacerse: rutas admin sin token, escalada de privilegios, leer o escribir a nombre de otro, suplantar al rival en un duelo, amistades y calificaciones ajenas (HDU-24, OWASP API1/API5). |
| [`test_spots_eventos_recompensas.py`](codigo/test_spots_eventos_recompensas.py) | Integración / funcionales | 17 | Spots (crear, buscar, calificar), recuperación de contraseña, eventos y canje de recompensas sin saldo ni stock negativo (HDU-04, 06, 07, 08, 19). |
| [`conftest.py`](codigo/conftest.py) | Configuración | — | Cliente de prueba, usuarios temporales con sufijo aleatorio (se borran al terminar) y fixtures. |
| [`rendimiento/locustfile.py`](codigo/rendimiento/locustfile.py) | Rendimiento | — | Prueba de carga con Locust sobre los endpoints más usados. |

Más detalle de cada suite y de los bugs que encontraron: [`codigo/README.md`](codigo/README.md).

## 3. Pipeline de validación ([`pipeline/backend-ci.yml`](pipeline/backend-ci.yml))

GitHub Actions en cada push y Pull Request a `main` (HDU-25): levanta PostgreSQL 15 + PostGIS 3.3, crea el esquema,
verifica que la API importe y ejecuta la suite. Un PR con el pipeline en rojo no se fusiona.

## 4. Resultados ([`../Aplicación/pruebas/`](../Aplicaci%C3%B3n/pruebas/))

| Archivo | Resultado |
|---|---|
| `pytest_backend_2026-11-23.txt` | Suite completa al cierre: **61 aprobadas, 0 fallidas**. Captura: `../Aplicación/capturas/10_pytest_backend_2026-11-23.png`. |
| `pytest_backend_2026-11-17.txt` | 61 aprobadas sobre una base nueva creada con `scripts/init_local_db.py`. |
| `pytest_backend_2026-10-12.txt` | Suite del Sprint 1: 35 casos (34 aprobados, 1 omitido). |
| `locust_resumen_2026-11-17.txt` · `locust_stats_2026-11-17.csv` | Carga: 50 usuarios durante 2 minutos, p95 agregado 28 ms, 0,07 % de errores (2 de 2.883 solicitudes). |

## 5. Cómo ejecutarlas

```bash
# En el repositorio backend, con Docker levantado (ver ../Docker/README.md)
docker compose exec backend pip install -r requirements-dev.txt
docker compose exec -w /app backend python3 -m pytest tests -v --ignore=tests/rendimiento

# Rendimiento (API levantada en localhost:8000)
locust -f tests/rendimiento/locustfile.py --host http://localhost:8000 --headless -u 50 -r 5 -t 2m
```
