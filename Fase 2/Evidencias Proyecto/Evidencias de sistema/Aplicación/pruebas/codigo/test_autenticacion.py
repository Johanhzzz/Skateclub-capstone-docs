"""
Emisión y ciclo de vida de las credenciales (Fases 0 y 1).

Cubre HDU-22: el login emite token, el backend lo valida, y la sesión se puede
renovar y cerrar.
"""


def test_login_correcto_devuelve_el_par_de_tokens(cliente, usuario):
    r = cliente.post(
        "/api/login/", json={"username": usuario.nickname, "password": usuario.password}
    )
    assert r.status_code == 200
    datos = r.json()
    assert datos["access_token"]
    assert datos["refresh_token"]
    assert datos["token_type"] == "bearer"
    # El perfil de siempre sigue viniendo: el cambio es aditivo.
    assert datos["id_usuario"] == usuario.id
    assert datos["username"] == usuario.nickname


def test_login_con_password_incorrecta_no_emite_nada(cliente, usuario):
    r = cliente.post(
        "/api/login/", json={"username": usuario.nickname, "password": "NoEsLaClave1"}
    )
    assert r.status_code == 401


def test_password_en_claro_no_autentica(cliente, usuario):
    """
    S-4.1: antes, si la columna guardaba la contraseña sin hashear, `plain ==
    hashed` la daba por buena. Se simula ese estado y se comprueba que ya no.
    """
    from app.core.database import get_db

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "UPDATE usuarios SET password_hash = %s, password = NULL WHERE id_usuario = %s",
            ("ClaveEnClaro1", usuario.id),
        )
        conn.commit()
    finally:
        conn.close()

    r = cliente.post(
        "/api/login/", json={"username": usuario.nickname, "password": "ClaveEnClaro1"}
    )
    assert r.status_code == 401


def test_password_legacy_se_migra_a_bcrypt_en_el_login(cliente, usuario):
    """F0-3: el usuario entra con su clave de siempre y la fila queda hasheada."""
    from app.core.database import get_db

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "UPDATE usuarios SET password_hash = NULL, password = %s WHERE id_usuario = %s",
            ("ClaveVieja1", usuario.id),
        )
        conn.commit()
    finally:
        conn.close()

    r = cliente.post(
        "/api/login/", json={"username": usuario.nickname, "password": "ClaveVieja1"}
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT password_hash, password FROM usuarios WHERE id_usuario = %s", (usuario.id,)
        )
        password_hash, legacy = cur.fetchone()
    finally:
        conn.close()

    assert password_hash and password_hash.startswith("$2"), "no se hasheó"
    assert legacy is None, "la contraseña en claro sigue ahí"


def test_token_con_firma_alterada_no_vale(cliente, usuario):
    from app.core.security import id_usuario_de_token

    manipulado = usuario.access[:-4] + "aaaa"
    assert id_usuario_de_token(manipulado) is None


def test_token_expirado_no_vale():
    from app.core.security import create_access_token, decode_token

    caducado = create_access_token(1, minutos=-1)
    assert decode_token(caducado) is None


def test_refresh_entrega_un_par_nuevo_y_rota(cliente, usuario):
    r = cliente.post("/api/auth/refresh", json={"refresh_token": usuario.refresh})
    assert r.status_code == 200
    nuevo = r.json()
    assert nuevo["access_token"]
    assert nuevo["refresh_token"] != usuario.refresh, "el refresh no rotó"


def test_refresh_desconocido_da_401(cliente):
    r = cliente.post("/api/auth/refresh", json={"refresh_token": "esto-no-existe"})
    assert r.status_code == 401


def test_reutilizar_un_refresh_rotado_cierra_todas_las_sesiones(cliente, usuario):
    """
    Presentar un refresh ya canjeado, fuera de la ventana de gracia, se trata
    como señal de robo: se revocan todas las sesiones del usuario.
    """
    from app.core.database import get_db
    from app.core.security import hash_refresh_token

    viejo = usuario.refresh
    assert cliente.post("/api/auth/refresh", json={"refresh_token": viejo}).status_code == 200

    # Envejecer la revocación para salir de la ventana de gracia.
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "UPDATE refresh_tokens SET revocado_en = NOW() - INTERVAL '2 minutes' "
            "WHERE token_hash = %s",
            (hash_refresh_token(viejo),),
        )
        conn.commit()
    finally:
        conn.close()

    r = cliente.post("/api/auth/refresh", json={"refresh_token": viejo})
    assert r.status_code == 401

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT COUNT(*) FROM refresh_tokens WHERE id_usuario = %s AND revocado_en IS NULL",
            (usuario.id,),
        )
        vivos = cur.fetchone()[0]
    finally:
        conn.close()
    assert vivos == 0, "quedaron sesiones vivas tras detectar reutilización"


def test_logout_invalida_el_refresh_de_inmediato(cliente, usuario):
    """
    Sin ventana de gracia: el usuario pidió cerrar sesión. Esto fue un bug real
    -la gracia de la rotación se aplicaba también al logout- y por eso se prueba.
    """
    assert cliente.post("/api/auth/logout", json={"refresh_token": usuario.refresh}).status_code == 200
    r = cliente.post("/api/auth/refresh", json={"refresh_token": usuario.refresh})
    assert r.status_code == 401


def test_logout_repetido_no_es_un_error(cliente, usuario):
    cliente.post("/api/auth/logout", json={"refresh_token": usuario.refresh})
    r = cliente.post("/api/auth/logout", json={"refresh_token": usuario.refresh})
    assert r.status_code == 200
    assert r.json()["revocado"] is False
