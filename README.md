# SkateClub 🛹 — Documentación Capstone

Repositorio oficial de documentación, arquitectura y entregables del Proyecto de Titulación **SkateClub.cl** (CAPSTONE PTY4614).

SkateClub es una plataforma social y colaborativa para la comunidad skater: mapa colaborativo de spots georreferenciados, red social (feed y mensajería) y una capa de gamificación (duelos, puntos, insignias y recompensas).

Desarrollado por **itería SYSTEMS** (estudio *GrindOps*) como proyecto **CAPSTONE (PTY4614)** de Ingeniería en Informática, Duoc UC — sede Plaza Norte.

> **Estado:** Fase 2 cerrada (informe final entregado) · próxima etapa: Fase 3, presentación a comisión · arquitectura modular por dominios (ADR 0001).

---

## ✅ Dónde está cada elemento de la pauta

| Elemento | Dónde está |
|---|---|
| Documento de inicio de proyecto | [Definición del Proyecto APT (DOC-02)](Fase%201/Evidencias%20Grupales/Documentos%20de%20apoyo/Definicion_Proyecto_APT_SkateClub.docx) · [Guía 1.5](Fase%201/Evidencias%20Grupales/) |
| Metodología declarada y justificada | Scrum — sección 4 del [Informe Final](Fase%202/Evidencias%20Grupales/) y [Plan de Sprints (DOC-05)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Plan_Sprints_SkateClub_v1.2.docx) |
| Product Vision | [Documento de Visión del Producto (DOC-01)](Fase%201/Evidencias%20Grupales/Documentos%20de%20apoyo/Documento_Vision_Producto_SkateClub.docx) |
| Product Backlog | [Backlog e Historias de Usuario (DOC-04)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Backlog_HDU_SkateClub_v1.1.docx) · [export de Jira (CSV)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/SkateClub_Jira_Historias.csv) |
| Sprint Backlog | [Plan de Sprints (DOC-05)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Plan_Sprints_SkateClub_v1.2.docx) · capturas de Jira de cada sprint en [`Aplicación/capturas/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/capturas/) |
| Definition of Done | [Backlog e Historias de Usuario (DOC-04)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Backlog_HDU_SkateClub_v1.1.docx) · sección 4.3 del Informe Final |
| **Retrospectivas** | [Retrospectivas de los Sprints (DOC-13)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Retrospectivas_Sprints_SkateClub_v1.0.docx) — Sprints 0 a 5 |
| README del repositorio | Este archivo · README en cada carpeta de evidencias |
| Arquitectura · Diagramas UML | [Diseño y Arquitectura Técnica (DOC-06)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Diseno_Arquitectura_SkateClub_v1.0.docx) |
| Modelo de datos | [DER](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Base%20de%20datos/Modelo_Entidad_Relacion_SkateClub.png) · diccionario de datos en DOC-06 |
| Requisitos no funcionales | [RNF (DOC-08)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/RNF_SkateClub_v1.0.docx) |
| **Docker** | [`Evidencias de sistema/Aplicación/docker/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/docker/) — Dockerfile, docker-compose.yml, .env.example y cómo levantarlo |
| **Pruebas** | [`Evidencias de sistema/Aplicación/pruebas/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/pruebas/) — plan, código (61 pruebas pytest + Locust), pipeline CI y resultados · [Plan de Pruebas y QA (DOC-07)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Plan_Pruebas_QA_SkateClub_v1.0.docx) |
| Manual técnico | [Manual Técnico y Guía de Despliegue (DOC-09)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Manual_Despliegue_Docker_SkateClub_v1.1.docx) |
| Evaluación económica (VAN, TIR, ROI) | [Planilla Excel con fórmulas, sensibilidad y cuadre con el informe](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Evaluacion_Economica_SkateClub_v1.0.xlsx) · sección 10 del Informe Final |
| Innovación | Sección 11 del Informe Final · [UX/UI Kit (DOC-10)](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/UXUI_Kit_SkateClub_v1.0.docx) |

---

## 🗂️ ¿Dónde está cada documento?

```
Skateclub-capstone-docs/
├── README.md                              ← este archivo (índice general)
├── Fase 1/                                # Definición del proyecto
│   ├── Evidencias Individuales/           # 1.1, 1.2 y 1.3 de cada integrante
│   └── Evidencias Grupales/               # Presentación, 1.4, 1.5 y planilla de evaluación
│       └── Documentos de apoyo/           # Visión del producto, Definición APT y Carta Gantt
├── Fase 2/                                # Desarrollo del proyecto
│   ├── Evidencias Individuales/           # 2.1 Diario de reflexión de cada integrante
│   ├── Evidencias Grupales/               # 2.4, 2.6 y planillas de evaluación
│   └── Evidencias Proyecto/
│       ├── Evidencias de documentación/   # ERS, backlog, sprints, retrospectivas, diseño, QA, RNF, manual, UX/UI, informes
│       └── Evidencias de sistema/
│           ├── Aplicación/                # Capturas de la app y de Jira
│           │   ├── docker/                # Dockerfile, docker-compose.yml y .env.example
│           │   └── pruebas/               # Código de las pruebas (pytest, Locust), pipeline CI y resultados
│           └── Base de datos/             # Modelo de datos y evidencias de la BD
└── Fase 3/                                # Presentación a comisión
    ├── Evidencias Individuales/           # 3.1 Diario de reflexión de cada integrante
    └── Evidencias Grupales/               # Presentación final y planilla de evaluación
```

### 📚 Documentación formal itería SYSTEMS

| Código | Documento | Ubicación |
|---|---|---|
| ITS-SKC-DOC-01 | Documento de Visión del Producto | [`Fase 1/Evidencias Grupales/Documentos de apoyo/Documento_Vision_Producto_SkateClub.docx`](Fase%201/Evidencias%20Grupales/Documentos%20de%20apoyo/Documento_Vision_Producto_SkateClub.docx) |
| ITS-SKC-DOC-02 | Definición del Proyecto APT | [`Fase 1/Evidencias Grupales/Documentos de apoyo/Definicion_Proyecto_APT_SkateClub.docx`](Fase%201/Evidencias%20Grupales/Documentos%20de%20apoyo/Definicion_Proyecto_APT_SkateClub.docx) |
| ITS-SKC-DOC-03 | Especificación de Requerimientos de Software (ERS) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/ERS_SkateClub_v1.1.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/ERS_SkateClub_v1.1.docx) |
| ITS-SKC-DOC-04 | Product Backlog e Historias de Usuario | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Backlog_HDU_SkateClub_v1.1.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Backlog_HDU_SkateClub_v1.1.docx) |
| ITS-SKC-DOC-05 | Plan de Sprints | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Plan_Sprints_SkateClub_v1.2.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Plan_Sprints_SkateClub_v1.2.docx) |
| ITS-SKC-DOC-06 | Diseño y Arquitectura Técnica (UML, DER, API) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Diseno_Arquitectura_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Diseno_Arquitectura_SkateClub_v1.0.docx) |
| ITS-SKC-DOC-07 | Plan de Pruebas y QA | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Plan_Pruebas_QA_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Plan_Pruebas_QA_SkateClub_v1.0.docx) |
| ITS-SKC-DOC-08 | Requisitos No Funcionales (RNF) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/RNF_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/RNF_SkateClub_v1.0.docx) |
| ITS-SKC-DOC-09 | Manual Técnico y Guía de Despliegue (Docker) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Manual_Despliegue_Docker_SkateClub_v1.1.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Manual_Despliegue_Docker_SkateClub_v1.1.docx) |
| ITS-SKC-DOC-13 | Retrospectivas de los Sprints | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Retrospectivas_Sprints_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Retrospectivas_Sprints_SkateClub_v1.0.docx) |
| ITS-SKC-DOC-14 | Evaluación económica (VAN, TIR, ROI) — Excel | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Evaluacion_Economica_SkateClub_v1.0.xlsx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Evaluacion_Economica_SkateClub_v1.0.xlsx) |
| ITS-SKC-DOC-10 | UX/UI Kit & Brand Guidelines | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/UXUI_Kit_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/UXUI_Kit_SkateClub_v1.0.docx) |
| — | Carta Gantt (Excel) | [`Fase 1/Evidencias Grupales/Documentos de apoyo/Carta_Gantt_SkateClub.xlsx`](Fase%201/Evidencias%20Grupales/Documentos%20de%20apoyo/Carta_Gantt_SkateClub.xlsx) |

### 📁 Fase 1 — Definición del proyecto

| Tipo | Documento | Ubicación |
|---|---|---|
| Grupal | Formativa Fase 1 (1.4) | [`Fase 1/Evidencias Grupales/1.4_APT122_FormativaFase1.docx`](Fase%201/Evidencias%20Grupales/1.4_APT122_FormativaFase1.docx) |
| Grupal | Guía del Estudiante Fase 1 (1.5) | [`Fase 1/Evidencias Grupales/1.5_GuiaEstudiante_Fase 1_Definicion Proyecto APT (Español).docx`](Fase%201/Evidencias%20Grupales/1.5_GuiaEstudiante_Fase%201_Definicion%20Proyecto%20APT%20(Espa%C3%B1ol).docx) |
| Grupal | Planilla de Evaluación Fase 1 | [`Fase 1/Evidencias Grupales/PLANILLA DE EVALUACION FASE 1.xlsx`](Fase%201/Evidencias%20Grupales/PLANILLA%20DE%20EVALUACION%20FASE%201.xlsx) |
| Grupal | Presentación del Proyecto | [`Fase 1/Evidencias Grupales/Presentación Proyecto.pptx`](Fase%201/Evidencias%20Grupales/Presentaci%C3%B3n%20Proyecto.pptx) |
| Individual | Autoevaluación de Competencias (1.1) | [`Fase 1/Evidencias Individuales/`](Fase%201/Evidencias%20Individuales/) — Hernández / Herrera |
| Individual | Diario de Reflexión Fase 1 (1.2) | [`Fase 1/Evidencias Individuales/`](Fase%201/Evidencias%20Individuales/) — Hernández / Herrera |
| Individual | Autoevaluación Fase 1 (1.3) | [`Fase 1/Evidencias Individuales/`](Fase%201/Evidencias%20Individuales/) — Hernández / Herrera |

### 📁 Fase 2 — Desarrollo del proyecto

| Tipo | Documento | Ubicación |
|---|---|---|
| Proyecto | Presentación del Informe Final (Fase 2) | [`.pptx`](Fase%202/Evidencias%20Proyecto/Presentaci%C3%B3n%20Proyecto.pptx) |
| Grupal | Planilla de Evaluación Avance Fase 2 (la entrega el docente) | [`.xlsx`](Fase%202/Evidencias%20Grupales/PLANILLA%20DE%20EVALUACION%20AVANCE%20FASE%202.xlsx) |
| Grupal | Planilla de Evaluación Final Fase 2 (la entrega el docente) | [`.xlsx`](Fase%202/Evidencias%20Grupales/PLANILLA%20DE%20EVALUACION%20FINAL%20FASE%202.xlsx) |
| Grupal | Informe Final Fase 2 (2.6) | [`.docx`](Fase%202/Evidencias%20Grupales/2.6_GuiaEstudiante_Fase%202_Informe%20Final%20Proyecto%20APT%20%28Espa%C3%B1ol%29.docx) · [`.pdf`](Fase%202/Evidencias%20Grupales/2.6_GuiaEstudiante_Fase%202_Informe%20Final%20Proyecto%20APT%20%28Espa%C3%B1ol%29.pdf) |
| Grupal | Informe de Avance Fase 2 v2.0 | [`.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Informe_Avance_Fase2_SkateClub_v2.0.docx) · [`.pdf`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Informe_Avance_Fase2_SkateClub_v2.0.pdf) |
| Grupal | Informe de Avance Fase 2 v1.0 (histórico) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/Informe_Avance_Fase2_SkateClub_v1.0.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Informe_Avance_Fase2_SkateClub_v1.0.docx) |
| Grupal | Historias de usuario exportadas a Jira (CSV) | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/SkateClub_Jira_Historias.csv`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/SkateClub_Jira_Historias.csv) |
| Grupal | README técnico del proyecto | [`Fase 2/Evidencias Proyecto/Evidencias de documentación/README.md`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/README.md) |
| Individual | Diario de Reflexión Fase 2 (2.1) | [`Fase 2/Evidencias Individuales/`](Fase%202/Evidencias%20Individuales/) — Hernández / Herrera |
| Grupal | Guía del Estudiante Fase 2 (2.4) | [`.docx`](Fase%202/Evidencias%20Grupales/2.4_GuiaEstudiante_Fase%202_DesarrolloProyecto%20APT%20%28Espa%C3%B1ol%29.docx) |
| Evidencias | Capturas de la app, de Jira (Sprints 1 a 5) y de pruebas (15) | [`Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/capturas/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/capturas/) |
| Evidencias | Salida de pytest del backend (23-11-2026, 61 pruebas) | [`Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/pruebas/pytest_backend_2026-11-23.txt`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/pruebas/pytest_backend_2026-11-23.txt) · ejecuciones anteriores y prueba de carga (Locust) en la misma carpeta |
| Evidencias | Docker: Dockerfile, docker-compose.yml y .env.example | [`Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/docker/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/docker/) |
| Evidencias | Pruebas: código (pytest y Locust), pipeline CI y resultados | [`Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/pruebas/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/pruebas/) |
| Grupal | Retrospectivas de los Sprints (DOC-13) | [`.docx`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Retrospectivas_Sprints_SkateClub_v1.0.docx) |
| Evidencias | Detalle de cada evidencia | [`Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/README.md`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/README.md) |

### 📁 Fase 3 — Presentación a comisión

| Tipo | Documento | Ubicación |
|---|---|---|
| Grupal | Planilla de Evaluación Fase 3 (la entrega el docente) | [`.xlsx`](Fase%203/Evidencias%20Grupales/PLANILLA%20DE%20EVALUACI%C3%93N%20FASE%203.xlsx) |
| Grupal | Presentación Final del proyecto (Español) | [`.pptx`](Fase%203/Evidencias%20Grupales/Presentaci%C3%B3n%20Final%20del%20proyecto%20%28Espa%C3%B1ol%29.pptx) |
| Individual | Diario de Reflexión Fase 3 (3.1) | [`Fase 3/Evidencias Individuales/`](Fase%203/Evidencias%20Individuales/) — Hernández |

---

## 📋 Descripción del sistema

SkateClub resuelve la falta de una plataforma digital especializada para la comunidad skater, centralizando en un solo lugar:

- **Descubrimiento de spots:** mapa colaborativo con spots georreferenciados, búsqueda, calificaciones y comentarios.
- **Comunidad:** feed social, mensajería privada, amistades y perfiles skater.
- **Gamificación:** duelos S.K.A.T.E., puntos, insignias, ranking y un minijuego.
- **Recompensas:** canje de puntos por premios validados en locales asociados mediante código QR.
- **Administración:** panel para gestionar contenido, usuarios, eventos y recompensas.

Dirigido a skaters que buscan dónde patinar, conectar con otros y competir dentro de la comunidad.

---

## 👥 Integrantes y roles

| Integrante | Rol | Responsabilidades |
|---|---|---|
| **Johan Hernández Correa** | Tech Lead · Backend | Arquitectura, backend (FastAPI), base de datos (PostgreSQL/PostGIS), seguridad y despliegue. |
| **Álvaro Herrera Robles** | Product Owner · Frontend | Cliente Flutter, experiencia de usuario, diseño de producto y relación con la comunidad. |

---

## 🔄 Metodología de trabajo

Marco **Scrum** con gestión en **Jira**, complementado con prácticas **DevOps**.

- **Artefactos:** Product Backlog e historias de usuario priorizadas (MoSCoW), Sprint Backlog y *Definition of Done*.
- **Ceremonias:** Sprint Planning, Daily Scrum, Refinement, Sprint Review y Retrospective.
- **Trazabilidad:** cada cambio se asocia a una historia/tarea en Jira → rama → commit → Pull Request.

---

## 🧱 Stack tecnológico

| Capa | Tecnología |
|---|---|
| **Frontend** | Flutter (Android · Web · base para iOS) |
| **Backend** | FastAPI (Python), autenticación JWT (python-jose) + bcrypt |
| **Base de datos** | PostgreSQL + PostGIS (Supabase) |
| **Almacenamiento** | Supabase Storage |
| **Infraestructura** | Vercel (frontend web y API) · Supabase (PostgreSQL y Storage) · Docker (entorno local) |
| **Integraciones** | Google Gemini (IA) · Gmail SMTP (verificación) · Google Sign-In |
| **Gestión / QA** | Jira · GitHub · GitHub Actions · pytest · Locust · flutter test |

---

## 🏗️ Arquitectura de la solución

Arquitectura **cliente-servidor**. El cliente Flutter se comunica vía HTTP/JSON con una API REST en FastAPI, organizada por dominios bajo el patrón **Router → Service → Repository** (objetivo del ADR 0001). La persistencia usa PostgreSQL con PostGIS para geolocalización.

```
Cliente Flutter  ──HTTPS/JSON──►  API FastAPI (Router → Service → Repository)  ──SQL──►  PostgreSQL + PostGIS
                                          │
                                          ├─► Supabase Storage (archivos)
                                          ├─► Google Gemini (IA)
                                          └─► Gmail SMTP (verificación)
```

El detalle (diagramas UML, DER y contratos de API) está en [ITS-SKC-DOC-06 — Diseño y Arquitectura Técnica](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Diseno_Arquitectura_SkateClub_v1.0.docx).

---

## 🚀 Despliegue local (Docker)

> Estos pasos aplican al **repositorio de código del backend** (no a este repositorio de documentación). Una copia del `Dockerfile`, el `docker-compose.yml` y el `.env.example` está en [`Evidencias de sistema/Aplicación/docker/`](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/docker/). La guía completa está en ITS-SKC-DOC-09 — Manual Técnico y Guía de Despliegue v1.1.

**Prerrequisitos:** Docker Engine 24+, Docker Compose v2, Flutter 3.38.5, Git.

```bash
cp .env.example .env                    # completar POSTGRES_PASSWORD y JWT_SECRET_KEY (sin credenciales reales en el repo)
docker compose up --build -d            # PostgreSQL 15 + PostGIS 3.3 y la API; crea el esquema
curl http://localhost:8000/api/ping     # verificar la API (Swagger en /docs)
docker compose exec -w /app backend python3 -m pytest tests -v --ignore=tests/rendimiento
```

Cliente Flutter (repositorio del frontend): `flutter pub get && flutter run -d chrome`.

---

## 🌿 Estrategia de ramas y commits

- `main` — código estable desplegado · `develop` — integración · `feature/US-XX-descripcion` — una rama por historia · `fix/…` — corrección de bugs.
- Commits convencionales ([Conventional Commits](https://www.conventionalcommits.org/)): `feat:`, `fix:`, `docs:`, `test:`…
- Todo Pull Request ejecuta validaciones automáticas; un PR con fallos no se fusiona.

---

## 📄 Licencia

Proyecto académico desarrollado con fines educativos en el marco de CAPSTONE — Duoc UC.
© 2026 itería SYSTEMS · GrindOps.
