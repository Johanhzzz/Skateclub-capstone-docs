# Evidencias de sistema — Base de datos

Base de datos de SkateClub: **PostgreSQL 15 + PostGIS 3.3**, alojada en **Supabase**. En local y en el pipeline de CI el esquema se crea con `scripts/init_local_db.py` del repositorio backend (`docker compose up -d`).

## Contenido

| Archivo | Qué muestra |
|---|---|
| `DER_Fisico_SkateClub_resumen.png` | DER físico de las 29 tablas con sus PK y FK, agrupadas por dominio (es el de la presentación final). |
| `DER_Fisico_SkateClub_completo.pdf` · `.svg` · `.png` | El mismo DER con **todos los atributos**, tipos y restricciones (PK, FK, UQ, NN). El PDF y el SVG se pueden ampliar sin perder calidad. |
| `esquema_skateclub.sql` | Estructura completa de la base (`pg_dump --schema-only`): tablas, índices, claves y restricciones. |
| `Modelo_Entidad_Relacion_SkateClub.png` | Modelo **conceptual** de la Fase 1 (Diseño y Arquitectura, DOC-06): 15 entidades principales, con nombres de diseño. |

**Conceptual vs. físico:** el DER de DOC-06 es el modelo conceptual con el que partió el diseño. La implementación agregó tablas de seguridad (tokens, sesiones), de gamificación y de tiendas, y algunos nombres cambiaron (`publicaciones` → `posts`, `recompensas` / `canjes` → `rewards` / `user_rewards`, `locales_asociados` → `tiendas_asociadas`). El DER físico de esta carpeta refleja la base tal como está implementada.

## Cifras del modelo físico

Obtenidas ejecutando el script del esquema sobre una base nueva (PostgreSQL 16 + PostGIS 3.4) y consultando el catálogo (`information_schema`, `pg_indexes`, `geometry_columns`):

| Elemento | Cantidad | Detalle |
|---|---|---|
| Tablas | 29 | Sin contar `spatial_ref_sys`, que crea PostGIS. |
| Índices | 53 | 29 de clave primaria · 10 UNIQUE · 12 B-tree · 2 GiST |
| Claves foráneas declaradas | 23 | Con `ON DELETE CASCADE` en las tablas de tokens y sesiones. |
| Columnas espaciales | 2 | `spots.coordenadas` y `usuarios.ubicacion_actual`, tipo `geometry(Point)` con puntos en SRID 4326. |

## Tablas por dominio

| Dominio | Tablas |
|---|---|
| Identidad y acceso | usuarios · email_verification_tokens · password_reset_tokens · login_sessions · refresh_tokens |
| Spots y mapa | spots · calificaciones · comentarios |
| Comunidad social | posts · post_likes · post_comments · mensajes · amistades · noticias · contacto_mensajes |
| Gamificación | duelos · game_sessions · transacciones_puntos · dias_activos · insignias · usuario_insignias |
| Eventos | eventos · evento_preguntas |
| Recompensas y tiendas | rewards · user_rewards · reward_delivery_tokens · tiendas_asociadas · productos_estrella |
| Asistente IA | ai_chat_usage |

## Decisiones del modelo

- **Geoespacial:** las coordenadas se guardan como `geometry(Point)` con `ST_SetSRID(ST_MakePoint(lng, lat), 4326)`; las búsquedas por cercanía usan `ST_DWithin` sobre `geography` (distancia en metros), apoyadas en los índices GiST `idx_spots_coordenadas_gist` e `idx_usuarios_ubicacion_gist`.
- **Integridad:** `UNIQUE (id_usuario, id_spot)` en calificaciones (una calificación por usuario y spot), `UNIQUE` en likes, amistades, códigos de canje y tokens; claves compuestas en `usuario_insignias` y `dias_activos`.
- **Seguridad:** contraseñas con hash **bcrypt** (la columna heredada `password` se vacía al migrar cada cuenta), tokens de refresh guardados como hash, con expiración y revocación, y **Row Level Security** en las tablas públicas de Supabase.
- **Pendiente para la versión 1.1:** 15 relaciones del dominio social, de duelos y de spots hoy se validan en la API (la identidad sale del token) pero no tienen constraint FK. Se formalizarán con `ALTER TABLE … ADD CONSTRAINT … NOT VALID` y luego `VALIDATE CONSTRAINT`, para no bloquear la tabla en producción. En el DER aparecen con línea punteada.
