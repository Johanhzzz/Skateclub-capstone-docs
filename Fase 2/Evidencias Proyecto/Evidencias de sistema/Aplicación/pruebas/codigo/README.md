# Pruebas

Suite de seguridad del backend. Cubre **HDU-24** (pruebas negativas) y sirve de
red de seguridad para activar el enforcement por grupos sin hacerlo a ciegas.

## Ejecutar

Necesitan una base de datos real: la autorizacion depende de lo que diga la BD
(`es_admin` se consulta en cada peticion), asi que probarla con dobles no
demostraria nada.

```bash
# Con el entorno de docker-compose levantado
docker compose up -d
docker compose exec backend pip install -r requirements-dev.txt
docker compose exec -w /app backend python3 -m pytest tests -q
```

En local sin Docker: exporta `DATABASE_URL` y `JWT_SECRET_KEY` y lanza `pytest -q`.

## Que hay dentro

`test_autenticacion.py` — emision y ciclo de vida de credenciales (HDU-22):
el login emite el par, la contrasena en claro ya no autentica, el legacy se
migra a bcrypt, el refresh rota, reutilizar uno rotado cierra todas las
sesiones, y el logout invalida de inmediato.

`test_seguridad_negativa.py` — lo que **no** debe poder hacerse (HDU-24):
ruta admin sin token, usuario comun intentando accion admin, lectura de
mensajes ajenos, escalada declarando el id o el nickname de un admin,
suplantacion al enviar mensajes, edicion de perfil ajeno, partidas y posts a
nombre de otro, y que los endpoints publicos sigan abiertos con todos los
grupos estrictos.

Las tres que exige el backlog estan marcadas con `[HDU-24]` en su docstring.

## Notas

- Los usuarios de prueba llevan sufijo aleatorio y se borran al terminar.
- El rate limiting se desactiva por variables de entorno: la suite dispara
  muchas peticiones desde la misma IP y si no empieza a devolver 429, haciendo
  fallar pruebas por un motivo que no tiene que ver con lo que comprueban.
- El fixture `estricto(...)` activa grupos en `AUTH_ENFORCE` durante una prueba
  y los restaura al salir.

## Que encontro al escribirla

Dos bugs reales que las pruebas manuales no vieron:

1. `POST /api/messages` seguia insertando el remitente **declarado en el body**
   en vez del que sale del token: una sustitucion de texto que no encajo y que
   nadie verifico. La suplantacion seguia abierta en ese endpoint.
2. Varios endpoints devolvian **422** a un cliente que se identificaba solo con
   el token, porque el parametro de identidad seguia siendo obligatorio.
