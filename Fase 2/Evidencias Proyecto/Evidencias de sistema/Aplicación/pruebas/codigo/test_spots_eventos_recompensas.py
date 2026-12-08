"""
Pruebas de integración de los Sprints 2 a 4.

Spots (HDU-06, 07, 08), recuperación de contraseña (HDU-04), eventos (HDU-16,
17, 21) y recompensas (HDU-19). Igual que el resto de la suite, corren contra
una base PostgreSQL + PostGIS real.
"""
import secrets

import pytest

from app.core.database import get_db

FOTO = "https://example.com/spot.jpg"


def _spot_payload(nombre, id_creador=0):
    return {
        "nombre": nombre, "tipo": "Plaza", "descripcion": "Spot de prueba",
        "ubicacion": "Santiago Centro", "imagenes": [FOTO], "lat": -33.4372, "lon": -70.6506,
        "id_creador": id_creador, "dificultad": 3, "horarios": "Tarde",
        "region": "Metropolitana", "comuna": "Santiago",
    }


def _sql(query, params=(), fetch=False):
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(query, params)
        fila = cur.fetchone() if fetch else None
        conn.commit()
        return fila
    finally:
        conn.close()


@pytest.fixture
def spot(cliente, usuario):
    """Spot creado por `usuario` a través de la API."""
    nombre = f"Plaza pruebas {secrets.token_hex(3)}"
    r = cliente.post("/api/spots/", json=_spot_payload(nombre), headers=usuario.cabecera)
    assert r.status_code == 200, r.text
    id_spot = _sql("SELECT id_spot FROM spots WHERE nombre = %s", (nombre,), fetch=True)[0]
    yield id_spot, nombre
    _sql("DELETE FROM calificaciones WHERE id_spot = %s", (id_spot,))
    _sql("DELETE FROM spots WHERE id_spot = %s", (id_spot,))


# ---------------------------------------------------------------- HDU-06 · crear spot

def test_crear_spot_sin_token_da_401(cliente):
    r = cliente.post("/api/spots/", json=_spot_payload("Sin token"))
    assert r.status_code == 401


def test_el_creador_del_spot_sale_del_token(cliente, usuario, otro_usuario):
    nombre = f"Suplantado {secrets.token_hex(3)}"
    r = cliente.post("/api/spots/", json=_spot_payload(nombre, id_creador=otro_usuario.id),
                     headers=usuario.cabecera)
    assert r.status_code == 200, r.text
    try:
        creador = _sql("SELECT id_creador FROM spots WHERE nombre = %s", (nombre,), fetch=True)[0]
        assert creador == usuario.id, "el spot quedó a nombre del id declarado por el cliente"
    finally:
        _sql("DELETE FROM spots WHERE nombre = %s", (nombre,))


def test_spot_sin_foto_o_tipo_invalido_se_rechaza(cliente, usuario):
    sin_foto = _spot_payload("Sin foto"); sin_foto["imagenes"] = []
    assert cliente.post("/api/spots/", json=sin_foto, headers=usuario.cabecera).status_code == 400
    tipo_malo = _spot_payload("Tipo malo"); tipo_malo["tipo"] = "Volcán"
    assert cliente.post("/api/spots/", json=tipo_malo, headers=usuario.cabecera).status_code == 400


def test_el_spot_creado_aparece_en_el_mapa(cliente, spot):
    id_spot, _ = spot
    r = cliente.get("/api/spots")
    assert r.status_code == 200
    assert any(s.get("id") == id_spot for s in r.json())


def test_solo_el_creador_cambia_la_imagen_del_spot(cliente, spot, usuario, otro_usuario):
    id_spot, _ = spot
    r = cliente.put(f"/api/spots/{id_spot}/image", json={"image": FOTO}, headers=otro_usuario.cabecera)
    assert r.status_code == 403
    r = cliente.put(f"/api/spots/{id_spot}/image", json={"image": FOTO}, headers=usuario.cabecera)
    assert r.status_code == 200


# ---------------------------------------------------------------- HDU-07 · buscar spots

def test_la_busqueda_exige_al_menos_dos_caracteres(cliente, spot):
    assert cliente.get("/api/spots/search?q=P").json() == []


def test_la_busqueda_encuentra_el_spot_por_nombre(cliente, spot):
    id_spot, nombre = spot
    r = cliente.get(f"/api/spots/search?q={nombre[-6:]}")
    assert r.status_code == 200
    resultado = r.json()
    assert any(s["id_spot"] == id_spot for s in resultado)
    assert {"nombre", "ubicacion"} <= set(resultado[0].keys())


# ---------------------------------------------------------------- HDU-08 · calificar spot

def test_la_calificacion_debe_estar_entre_1_y_5(cliente, spot, usuario):
    id_spot, _ = spot
    for estrellas in (0, 6):
        r = cliente.post("/api/rate/", json={"id_spot": id_spot, "estrellas": estrellas}, headers=usuario.cabecera)
        assert r.status_code == 422


def test_calificar_dos_veces_actualiza_en_vez_de_duplicar(cliente, spot, usuario):
    id_spot, _ = spot
    for estrellas in (2, 5):
        r = cliente.post("/api/rate/", json={"id_spot": id_spot, "estrellas": estrellas}, headers=usuario.cabecera)
        assert r.status_code == 200
    n, valor = _sql("SELECT COUNT(*), MAX(estrellas) FROM calificaciones WHERE id_spot = %s AND id_usuario = %s",
                    (id_spot, usuario.id), fetch=True)
    assert (n, valor) == (1, 5)


# ---------------------------------------------------------------- HDU-04 · recuperar contraseña

def _email_valido(usuario):
    """El validador de email rechaza el dominio .local de los usuarios de prueba."""
    email = f"{usuario.nickname}@example.com"
    _sql("UPDATE usuarios SET email = %s WHERE id_usuario = %s", (email, usuario.id))
    return email


def test_si_el_correo_falla_se_responde_error_y_se_invalida_el_codigo(cliente, usuario, monkeypatch):
    import app.routers.auth as auth

    monkeypatch.setattr(auth, "EMAIL_USER", "smtp@pruebas.local")
    monkeypatch.setattr(auth, "EMAIL_PASSWORD", "x")
    monkeypatch.setattr(auth.email_service, "send_password_reset_email", lambda **kw: False)
    r = cliente.post("/api/auth/forgot-password", json={"email": _email_valido(usuario)})
    assert r.status_code == 503
    vivos = _sql("SELECT COUNT(*) FROM password_reset_tokens WHERE id_usuario = %s AND usado = FALSE",
                 (usuario.id,), fetch=True)[0]
    assert vivos == 0, "quedó un código de recuperación vivo aunque el correo no se envió"
    _sql("DELETE FROM password_reset_tokens WHERE id_usuario = %s", (usuario.id,))


def test_si_el_correo_sale_se_confirma_el_envio(cliente, usuario, monkeypatch):
    import app.routers.auth as auth

    monkeypatch.setattr(auth, "EMAIL_USER", "smtp@pruebas.local")
    monkeypatch.setattr(auth, "EMAIL_PASSWORD", "x")
    monkeypatch.setattr(auth.email_service, "send_password_reset_email", lambda **kw: True)
    r = cliente.post("/api/auth/forgot-password", json={"email": _email_valido(usuario)})
    assert r.status_code == 200
    _sql("DELETE FROM password_reset_tokens WHERE id_usuario = %s", (usuario.id,))


def test_recuperar_con_email_inexistente_no_revela_si_existe(cliente):
    r = cliente.post("/api/auth/forgot-password", json={"email": f"nadie_{secrets.token_hex(4)}@example.com"})
    assert r.status_code == 200


# ---------------------------------------------------------------- Eventos

def test_crear_evento_sin_token_da_401(cliente):
    r = cliente.post("/api/eventos/", json={"titulo": "x", "descripcion": "x", "ubicacion": "x",
                                            "fecha_evento": "2026-12-01 18:00"})
    assert r.status_code == 401


def test_el_creador_del_evento_sale_del_token(cliente, usuario, otro_usuario):
    titulo = f"Evento {secrets.token_hex(3)}"
    r = cliente.post("/api/eventos/", headers=usuario.cabecera,
                     json={"id_creador": otro_usuario.id, "titulo": titulo, "descripcion": "Prueba",
                           "ubicacion": "Parque", "fecha_evento": "2026-12-01 18:00"})
    assert r.status_code == 200, r.text
    try:
        creador = _sql("SELECT id_creador FROM eventos WHERE titulo = %s", (titulo,), fetch=True)[0]
        assert creador == usuario.id
        assert any(e.get("titulo") == titulo for e in cliente.get("/api/eventos").json())
    finally:
        _sql("DELETE FROM eventos WHERE titulo = %s", (titulo,))


# ---------------------------------------------------------------- Recompensas (HDU-19)

def test_validar_entrega_exige_sesion(cliente):
    assert cliente.post("/api/rewards/scan-qr", json={"codigo_canje": "ABC"}).status_code == 401
    assert cliente.post("/api/rewards/confirm-delivery",
                        json={"codigo_canje": "ABC", "codigo_verificacion": "123456"}).status_code == 401
    assert cliente.post("/api/vendor/redeem-qr", json={"codigo_canje": "ABC"}).status_code == 401


def test_un_usuario_comun_no_canjea_como_vendedor_declarando_otro_id(cliente, usuario, admin):
    r = cliente.post("/api/vendor/redeem-qr", json={"codigo_canje": "ABC", "vendor_id": admin.id},
                     headers=usuario.cabecera)
    assert r.status_code == 403


def test_subir_imagenes_exige_sesion(cliente):
    archivo = {"file": ("x.jpg", b"\xff\xd8\xff", "image/jpeg")}
    for ruta in ("/api/spots/upload-image", "/api/posts/upload-image", "/api/rewards/upload-image"):
        assert cliente.post(ruta, files=archivo).status_code == 401, ruta
