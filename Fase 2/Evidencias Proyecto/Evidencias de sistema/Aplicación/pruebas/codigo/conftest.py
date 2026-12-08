"""
Infraestructura de pruebas.

Se ejecutan contra la base de datos que indique `DATABASE_URL` — en la práctica,
la de `docker-compose`. No usan mocks: la autorización depende de lo que diga la
base (`es_admin` se consulta por petición), así que probarla con dobles no
demostraría nada.

Cada usuario de prueba lleva un sufijo aleatorio y se borra al terminar, para no
ensuciar la base ni chocar con datos existentes.

Ejecutar:
    pip install -r requirements.txt -r requirements-dev.txt
    pytest -q
"""
import os
import secrets
import sys

import pytest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Sin secreto no arranca fuera de DEBUG (S-2.3). Para las pruebas basta con uno
# fijo y propio, que además aísla los tokens de los de cualquier otro entorno.
os.environ.setdefault("JWT_SECRET_KEY", "clave-solo-para-pruebas-" + "x" * 32)
os.environ.setdefault("DEBUG", "")
os.environ["AUTH_ENFORCE"] = ""

# El rate limiting en memoria cuenta por IP, y la suite dispara decenas de
# peticiones desde la misma: sin esto empieza a devolver 429 y las pruebas
# fallan por un motivo que no tiene que ver con lo que quieren comprobar.
# Los limites se leen al importar la app, asi que hay que fijarlos antes.
os.environ["RL_GLOBAL_MAX"] = "100000"
os.environ["RL_WRITE_MAX"] = "100000"

from fastapi.testclient import TestClient  # noqa: E402

from app.core.database import get_db  # noqa: E402
from app.core.security import hash_password  # noqa: E402
from app.main import app  # noqa: E402


@pytest.fixture(scope="session")
def cliente():
    with TestClient(app) as c:
        yield c


def _crear_usuario(nickname_base: str, es_admin: bool = False):
    """Inserta un usuario de prueba y devuelve (id, nickname, password)."""
    sufijo = secrets.token_hex(4)
    nickname = f"{nickname_base}_{sufijo}"
    password = "Prueba1234"
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO usuarios (nickname, email, password_hash, email_verificado, es_admin)
            VALUES (%s, %s, %s, TRUE, %s)
            RETURNING id_usuario
            """,
            (nickname, f"{nickname}@pruebas.local", hash_password(password), es_admin),
        )
        id_usuario = cur.fetchone()[0]
        conn.commit()
        return id_usuario, nickname, password
    finally:
        conn.close()


def _borrar_usuario(id_usuario: int):
    """
    Borra el usuario de prueba y lo que cuelgue de el.

    game_sessions no tiene ON DELETE CASCADE, asi que hay que limpiarla a mano o
    el borrado falla por clave foranea. Es tambien un apunte sobre el esquema:
    ver MODELO_DATOS.md, integridad referencial.
    """
    conn = get_db()
    try:
        cur = conn.cursor()
        for tabla in ("game_sessions", "mensajes", "posts", "refresh_tokens"):
            try:
                if tabla == "mensajes":
                    cur.execute(
                        "DELETE FROM mensajes WHERE id_remitente = %s OR id_destinatario = %s",
                        (id_usuario, id_usuario),
                    )
                else:
                    cur.execute(f"DELETE FROM {tabla} WHERE id_usuario = %s", (id_usuario,))
                conn.commit()
            except Exception:
                conn.rollback()
        cur.execute("DELETE FROM usuarios WHERE id_usuario = %s", (id_usuario,))
        conn.commit()
    finally:
        conn.close()


class Usuario:
    """Un usuario de prueba con su sesión ya iniciada."""

    def __init__(self, cliente, id_usuario, nickname, password):
        self.id = id_usuario
        self.nickname = nickname
        self.password = password
        r = cliente.post("/api/login/", json={"username": nickname, "password": password})
        assert r.status_code == 200, f"login de prueba fallido: {r.text}"
        datos = r.json()
        self.access = datos.get("access_token", "")
        self.refresh = datos.get("refresh_token", "")

    @property
    def cabecera(self):
        return {"Authorization": f"Bearer {self.access}"}


@pytest.fixture
def usuario(cliente):
    uid, nick, pwd = _crear_usuario("pruebas_normal")
    try:
        yield Usuario(cliente, uid, nick, pwd)
    finally:
        _borrar_usuario(uid)


@pytest.fixture
def otro_usuario(cliente):
    uid, nick, pwd = _crear_usuario("pruebas_otro")
    try:
        yield Usuario(cliente, uid, nick, pwd)
    finally:
        _borrar_usuario(uid)


@pytest.fixture
def admin(cliente):
    uid, nick, pwd = _crear_usuario("pruebas_admin", es_admin=True)
    try:
        yield Usuario(cliente, uid, nick, pwd)
    finally:
        _borrar_usuario(uid)


@pytest.fixture
def estricto():
    """
    Activa grupos en AUTH_ENFORCE durante una prueba y los desactiva al salir.

    Uso:  estricto("admin")  /  estricto("mensajeria", "perfil")
    """
    previo = os.environ.get("AUTH_ENFORCE", "")

    def _activar(*grupos):
        os.environ["AUTH_ENFORCE"] = ",".join(grupos)

    yield _activar
    os.environ["AUTH_ENFORCE"] = previo
