# Evidencias — Fase 2 (Informe de Avance)

Evidencias que respaldan el *Informe de Avance Fase 2* (`../../Evidencias de documentación/Informe_Avance_Fase2_SkateClub_v2.0.docx`, corte 12-10-2026) y el *Informe Final Fase 2* (`../../../Evidencias Grupales/`, corte 23-11-2026). El código de las pruebas está en [`../Pruebas/`](../Pruebas/) y la configuración Docker en [`../Docker/`](../Docker/).

## Capturas (`capturas/`)

| Archivo | Qué muestra | Historia |
|---|---|---|
| `01_app_login.jpg` | Pantalla de inicio de sesión en skateclub.cl | HDU-03 |
| `02_app_perfil_HDU-05.jpg` | Perfil skater: avatar, puntos y racha | HDU-05 |
| `03_app_perfil_editar_HDU-05.jpg` | Insignias, amigos, búsqueda y edición de perfil | HDU-05 |
| `04_app_mapa_sin_sesion.jpg` | Mapa público e invitación a iniciar sesión | — |
| `05_jira_backlog_sprint1.jpg` | Backlog de Jira durante el Sprint 1 (antes del cierre) | EP-01 |
| `06_jira_evidencia_HDU-03.png` | Comentario de verificación en SCRUM-13 | HDU-03 |
| `07_jira_sprint1_cerrado.png` | Sprint 1 cerrado: historias finalizadas y responsables | Sprint 1 |
| `08_jira_tablero_sprint2.png` | Tablero del Sprint 2 (13-10 a 18-10) | Sprint 2 |
| `09_aporte_commits_por_integrante.png` | Commits propios por integrante y repositorio | — |
| `10_pytest_backend_2026-11-23.png` | Ejecución de la suite: 61 pruebas aprobadas | HDU-24, HDU-25 |
| `11_jira_sprint1_cerrado.png` | Sprint 1 cerrado en Jira | Sprint 1 |
| `12_jira_sprint2_cerrado.png` | Sprint 2 cerrado en Jira | Sprint 2 |
| `13_jira_sprint3_cerrado.png` | Sprint 3 cerrado en Jira | Sprint 3 |
| `14_jira_sprint4_cerrado.png` | Sprint 4 cerrado en Jira | Sprint 4 |
| `15_jira_sprint5_cerrado.png` | Sprint 5 cerrado en Jira | Sprint 5 |

## Pruebas (`pruebas/`)

| Archivo | Qué muestra |
|---|---|
| `pytest_backend_2026-11-23.txt` | Suite completa al cierre del informe final: **61 casos, 61 aprobados**. |
| `pytest_backend_2026-10-12.txt` | Suite del Sprint 1 (Informe de Avance): 35 casos, 34 aprobados, 1 omitido. |
| `pytest_backend_2026-11-17.txt` | Suite completa al cierre de la Fase 2: **61 casos, 61 aprobados**, sobre una base nueva creada con `scripts/init_local_db.py` (PostgreSQL 16 + PostGIS 3.4). |
| `locust_resumen_2026-11-17.txt` · `locust_stats_2026-11-17.csv` | Prueba de carga con Locust: 50 usuarios, 2 minutos, p95 agregado 28 ms, 2 errores de conexión en 2.883 solicitudes (0,07 %). API local con Gunicorn + Uvicorn; no incluye la latencia de Vercel. |

Ejecutar la suite:

```bash
docker compose up -d
docker compose exec -w /app backend python3 -m pytest tests -v --ignore=tests/rendimiento
```

## Jira

Cada historia del Sprint 1 (SCRUM-11 a SCRUM-15 y SCRUM-32 a SCRUM-34) tiene un comentario de verificación con criterios de aceptación, commits y pruebas: https://skateclub-dev.atlassian.net (espacio GrindOps).
