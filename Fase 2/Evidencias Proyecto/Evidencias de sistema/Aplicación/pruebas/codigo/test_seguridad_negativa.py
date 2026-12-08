"""
Pruebas negativas de autorización (HDU-24).

Cada una intenta algo que **no** debe poder hacerse. Son la evidencia de que los
riesgos de `AUDIT.md` § S-1.1 y § S-1.2 están cerrados, y el aviso temprano si
alguien los reabre.

Los tres casos que exige el backlog están marcados con [HDU-24].
"""
import pytest


# ---------------------------------------------------------------------------
# Rol de administrador (S-1.2, HDU-23)
# ---------------------------------------------------------------------------

def test_ruta_admin_sin_token_da_401(cliente, estricto):
    """[HDU-24] Existe prueba para ruta admin sin token."""
    estricto("admin")
    assert cliente.get("/api/admin/stats").status_code == 401


def test_usuario_comun_no_puede_entrar_a_ruta_admin(cliente, usuario):
    """[HDU-24] Existe prueba para usuario común intentando acción admin."""
    r = cliente.get("/api/admin/stats", headers=usuario.cabecera)
    assert r.status_code == 403


def test_usuario_comun_no_escala_declarando_el_id_del_admin(cliente, usuario, admin):
    """
    La escalada que documenta S-1.2: bastaba con declarar el id de un admin.
    Con token, lo declarado se ignora.
    """
    r = cliente.get(
        f"/api/admin/stats?user_id={admin.id}", headers=usuario.cabecera
    )
    assert r.status_code == 403


def test_usuario_comun_no_escala_declarando_el_nickname_del_admin(cliente, usuario, admin):
    """Misma escalada, por la otra puerta: admin_nickname en texto plano."""
    r = cliente.get(
        f"/api/admin/rewards/all?admin_nickname={admin.nickname}", headers=usuario.cabecera
    )
    assert r.status_code == 403


def test_el_admin_no_necesita_declarar_quien_es(cliente, admin):
    assert cliente.get("/api/admin/stats", headers=admin.cabecera).status_code == 200


def test_quitar_el_rol_admin_tiene_efecto_inmediato(cliente, admin):
    """
    El rol se consulta en la base en cada petición y no viaja dentro del token:
    degradar a alguien surte efecto sin esperar a que su token caduque.
    """
    from app.core.database import get_db

    assert cliente.get("/api/admin/stats", headers=admin.cabecera).status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("UPDATE usuarios SET es_admin = FALSE WHERE id_usuario = %s", (admin.id,))
        conn.commit()
    finally:
        conn.close()

    # Mismo token de antes.
    assert cliente.get("/api/admin/stats", headers=admin.cabecera).status_code == 403


# ---------------------------------------------------------------------------
# Escalada por renombre (CAMINO B de PRUEBAS_VULNERACION_ROL_ADMIN.md)
# ---------------------------------------------------------------------------

def test_run_init_db_exige_admin_fuera_de_debug(cliente, usuario, monkeypatch):
    """
    /api/run_init_db era público: es el paso 2 del CAMINO B. Fuera de DEBUG
    exige token de administrador.
    """
    import app.main as main

    monkeypatch.setattr(main, "_DEBUG", False)
    assert cliente.get("/api/run_init_db").status_code == 401
    assert cliente.get("/api/run_init_db", headers=usuario.cabecera).status_code == 403


def test_renombrarse_como_admin_no_concede_el_rol(cliente, usuario, admin, monkeypatch):
    """
    CAMINO B completo: renombrarse a un nickname que init_db premiaba con
    es_admin y hacer que se ejecute. Lo dispara un admin real, para comprobar
    la raíz (la concesión por nickname) y no solo la puerta del endpoint.

    Efecto colateral: init_db toca datos de toda la base local (es_premium,
    emails verificados). Por eso estas pruebas nunca apuntan a producción.
    """
    import app.main as main
    from app.core.database import get_db

    for nickname in ("vbvsone", "alvaro"):
        r = cliente.put(
            f"/api/users/{usuario.id}", json={"nickname": nickname}, headers=usuario.cabecera
        )
        if r.status_code != 409:
            break
    else:
        pytest.skip("los dos nicknames privilegiados ya existen en esta base")
    assert r.status_code == 200

    monkeypatch.setattr(main, "_DEBUG", False)
    assert cliente.get("/api/run_init_db", headers=admin.cabecera).status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT es_admin FROM usuarios WHERE id_usuario = %s", (usuario.id,))
        es_admin = cur.fetchone()[0]
    finally:
        conn.close()

    assert es_admin is False, f"renombrarse a {nickname!r} concedió el rol admin"


# ---------------------------------------------------------------------------
# Mensajería (privacidad)
# ---------------------------------------------------------------------------

def test_no_se_pueden_leer_los_mensajes_de_otro(cliente, usuario, otro_usuario):
    """[HDU-24] Existe prueba para usuario intentando leer mensajes ajenos."""
    # `otro_usuario` recibe un mensaje.
    cliente.post(
        "/api/messages",
        json={
            "id_remitente": usuario.id,
            "id_destinatario": otro_usuario.id,
            "texto": "mensaje privado",
        },
        headers=usuario.cabecera,
    )

    # `usuario` pide los no leídos declarando ser `otro_usuario`.
    r = cliente.get(
        f"/api/messages/unread?user_id={otro_usuario.id}", headers=usuario.cabecera
    )
    assert r.status_code == 200
    assert r.json() == [], "devolvió los mensajes de otra persona"

    # El destinatario legítimo sí los ve.
    r = cliente.get("/api/messages/unread", headers=otro_usuario.cabecera)
    assert len(r.json()) == 1


def test_no_se_puede_abrir_una_conversacion_ajena(cliente, usuario, otro_usuario):
    r = cliente.get(
        f"/api/messages/conversation?user1={otro_usuario.id}&user2={usuario.id + 9999}",
        headers=usuario.cabecera,
    )
    assert r.status_code == 403


def test_el_remitente_de_un_mensaje_sale_del_token(cliente, usuario, otro_usuario):
    """No se puede enviar un mensaje haciéndose pasar por otro."""
    from app.core.database import get_db

    r = cliente.post(
        "/api/messages",
        json={
            "id_remitente": otro_usuario.id,  # mentira
            "id_destinatario": otro_usuario.id,
            "texto": "suplantacion",
        },
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT id_remitente FROM mensajes WHERE texto = 'suplantacion' "
            "ORDER BY id_mensaje DESC LIMIT 1"
        )
        remitente = cur.fetchone()[0]
        cur.execute("DELETE FROM mensajes WHERE texto = 'suplantacion'")
        conn.commit()
    finally:
        conn.close()

    assert remitente == usuario.id, "el mensaje quedó a nombre de otra persona"


# ---------------------------------------------------------------------------
# Perfil y cuenta
# ---------------------------------------------------------------------------

def test_no_se_puede_editar_el_perfil_de_otro(cliente, usuario, otro_usuario):
    from app.core.database import get_db

    r = cliente.put(
        f"/api/users/{otro_usuario.id}/profile",
        json={
            "avatar": "",
            "edad": 0,
            "comuna": "",
            "crew": "INTRUSO",
            "stance": "Regular",
            "trayectoria": "",
        },
        headers=usuario.cabecera,
    )
    assert r.status_code == 200  # se aplica... sobre uno mismo

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT crew FROM usuarios WHERE id_usuario = %s", (otro_usuario.id,))
        crew_victima = cur.fetchone()[0]
        cur.execute("SELECT crew FROM usuarios WHERE id_usuario = %s", (usuario.id,))
        crew_atacante = cur.fetchone()[0]
    finally:
        conn.close()

    assert crew_victima != "INTRUSO", "se modificó el perfil ajeno"
    assert crew_atacante == "INTRUSO", "el cambio no cayó en el perfil propio"


# ---------------------------------------------------------------------------
# Economía
# ---------------------------------------------------------------------------

def test_la_partida_se_crea_a_nombre_del_dueno_del_token(cliente, usuario, otro_usuario):
    from app.core.database import get_db

    r = cliente.post(
        "/api/game/start-session",
        json={"id_usuario": otro_usuario.id},  # mentira
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT COUNT(*) FROM game_sessions WHERE id_usuario = %s", (otro_usuario.id,)
        )
        del_otro = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM game_sessions WHERE id_usuario = %s", (usuario.id,))
        propias = cur.fetchone()[0]
    finally:
        conn.close()

    assert del_otro == 0, "se creó una partida a nombre de otro"
    assert propias == 1


# ---------------------------------------------------------------------------
# Social
# ---------------------------------------------------------------------------

def test_la_autoria_de_un_post_sale_del_token(cliente, usuario, otro_usuario):
    from app.core.database import get_db

    r = cliente.post(
        "/api/posts/",
        json={
            "id_usuario": otro_usuario.id,  # mentira
            "texto": "post de prueba de autoria",
            "imagen": "",
            "tipo": "general",
            "instagram_url": "",
        },
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT id_usuario FROM posts WHERE texto = 'post de prueba de autoria' "
            "ORDER BY id_post DESC LIMIT 1"
        )
        autor = cur.fetchone()[0]
        cur.execute("DELETE FROM posts WHERE texto = 'post de prueba de autoria'")
        conn.commit()
    finally:
        conn.close()

    assert autor == usuario.id


# ---------------------------------------------------------------------------
# Enforcement y superficie pública
# ---------------------------------------------------------------------------

def test_con_el_grupo_estricto_no_se_pasa_sin_token(cliente, estricto, usuario):
    estricto("mensajeria")
    assert cliente.get("/api/messages/unread?user_id=1").status_code == 401
    assert cliente.get("/api/messages/unread", headers=usuario.cabecera).status_code == 200


def test_sin_token_siempre_401_aunque_no_haya_enforce(cliente, estricto):
    """
    El modo dual se retiró (Fase 4): la identidad sale siempre del token. Sin él,
    401, sin importar AUTH_ENFORCE. Declarar el id en la URL ya no autentica.
    """
    estricto()  # AUTH_ENFORCE vacía: antes esto reabría el modo dual
    assert cliente.get("/api/messages/unread?user_id=1").status_code == 401


def test_los_endpoints_publicos_siguen_abiertos(cliente, estricto):
    estricto("mensajeria", "economia", "admin", "perfil", "social", "resto")
    for ruta in ["/api/ping", "/api/spots/", "/api/eventos", "/api/game/leaderboard"]:
        assert cliente.get(ruta).status_code == 200, f"{ruta} dejó de ser público"


# ---------------------------------------------------------------------------
# Duelos S.K.A.T.E. (penalizar/pasar-turno no verificaban identidad en absoluto)
# ---------------------------------------------------------------------------

def _crear_y_aceptar_duelo(cliente, challenger, opponent):
    r = cliente.post(
        "/api/duelo/crear",
        json={"challenger_id": challenger.id, "opponent_id": opponent.id, "apuesta": 5},
        headers=challenger.cabecera,
    )
    assert r.status_code == 200, r.text
    id_duelo = r.json()["id_duelo"]
    r = cliente.post(
        "/api/challenges/accept",
        json={"id_duelo": id_duelo, "id_usuario": opponent.id},
        headers=opponent.cabecera,
    )
    assert r.status_code == 200, r.text
    return id_duelo


def test_no_se_puede_dar_letra_suplantando_al_setter(cliente, usuario, otro_usuario):
    """
    El bug original: con id_setter/id_perdedor sueltos del body y turno_actual
    visible por otros endpoints, el oponente podía impersonar al challenger
    (turno_actual tras crear el duelo) y robarse el duelo y su pozo.
    """
    id_duelo = _crear_y_aceptar_duelo(cliente, usuario, otro_usuario)

    # turno_actual es el challenger (usuario). otro_usuario intenta dar la
    # letra declarando ser usuario, con su propio token.
    r = cliente.post(
        "/api/duelo/penalizar",
        json={"id_duelo": id_duelo, "id_perdedor": otro_usuario.id, "id_setter": usuario.id},
        headers=otro_usuario.cabecera,
    )
    assert r.status_code == 403


def test_no_se_puede_declarar_perdedor_a_uno_mismo(cliente, usuario, otro_usuario):
    id_duelo = _crear_y_aceptar_duelo(cliente, usuario, otro_usuario)

    # usuario es turno_actual (challenger); intenta darse letra a sí mismo.
    r = cliente.post(
        "/api/duelo/penalizar",
        json={"id_duelo": id_duelo, "id_perdedor": usuario.id, "id_setter": usuario.id},
        headers=usuario.cabecera,
    )
    assert r.status_code == 400


def test_no_se_puede_pasar_el_turno_suplantando_al_setter(cliente, usuario, otro_usuario):
    id_duelo = _crear_y_aceptar_duelo(cliente, usuario, otro_usuario)

    r = cliente.post(
        "/api/duelo/pasar-turno",
        json={"id_duelo": id_duelo, "id_setter": usuario.id},
        headers=otro_usuario.cabecera,
    )
    assert r.status_code == 403


# ---------------------------------------------------------------------------
# Amistades (sin ninguna verificación de identidad)
# ---------------------------------------------------------------------------

def test_no_se_puede_crear_solicitud_de_amistad_a_nombre_de_otro(cliente, usuario, otro_usuario, admin):
    from app.core.database import get_db

    r = cliente.post(
        "/api/friends/request",
        json={"solicitante_id": otro_usuario.id, "receptor_id": admin.id},  # mentira
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT solicitante_id FROM amistades WHERE receptor_id = %s "
            "ORDER BY id_amistad DESC LIMIT 1",
            (admin.id,),
        )
        solicitante = cur.fetchone()[0]
        cur.execute(
            "DELETE FROM amistades WHERE solicitante_id = %s AND receptor_id = %s",
            (solicitante, admin.id),
        )
        conn.commit()
    finally:
        conn.close()

    assert solicitante == usuario.id, "la solicitud quedó a nombre de otra persona"


def test_no_se_puede_aceptar_solicitud_de_amistad_ajena(cliente, usuario, otro_usuario):
    from app.core.database import get_db

    r = cliente.post(
        "/api/friends/request",
        json={"solicitante_id": usuario.id, "receptor_id": otro_usuario.id},
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT id_amistad FROM amistades WHERE solicitante_id = %s AND receptor_id = %s",
            (usuario.id, otro_usuario.id),
        )
        id_amistad = cur.fetchone()[0]
    finally:
        conn.close()

    # El propio solicitante intenta aceptarla declarando ser el receptor.
    r = cliente.post(
        "/api/friends/accept",
        json={"id_amistad": id_amistad, "id_usuario": otro_usuario.id},
        headers=usuario.cabecera,
    )
    assert r.status_code == 404

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("DELETE FROM amistades WHERE id_amistad = %s", (id_amistad,))
        conn.commit()
    finally:
        conn.close()


def test_no_se_puede_borrar_una_amistad_ajena(cliente, usuario, otro_usuario, admin):
    r = cliente.delete(
        f"/api/friends/remove?solicitante_id={otro_usuario.id}&receptor_id={admin.id}",
        headers=usuario.cabecera,
    )
    assert r.status_code == 403


# ---------------------------------------------------------------------------
# Calificaciones de spots (sin ninguna verificación de identidad)
# ---------------------------------------------------------------------------

def test_no_se_puede_calificar_un_spot_a_nombre_de_otro(cliente, usuario, otro_usuario):
    from app.core.database import get_db

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute("SELECT id_spot FROM spots LIMIT 1")
        row = cur.fetchone()
    finally:
        conn.close()
    creado = False
    if not row:
        # Base de pruebas vacía: se crea un spot mínimo para poder calificar.
        conn = get_db()
        try:
            cur = conn.cursor()
            cur.execute(
                "INSERT INTO spots (nombre, tipo, ubicacion, coordenadas) "
                "VALUES ('Spot pruebas calificacion', 'Plaza', 'Santiago', "
                "ST_SetSRID(ST_MakePoint(-70.65, -33.44), 4326)) RETURNING id_spot"
            )
            row = cur.fetchone()
            conn.commit()
            creado = True
        finally:
            conn.close()
    id_spot = row[0]

    r = cliente.post(
        "/api/rate/",
        json={"id_spot": id_spot, "id_usuario": otro_usuario.id, "estrellas": 1},
        headers=usuario.cabecera,
    )
    assert r.status_code == 200

    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT 1 FROM calificaciones WHERE id_spot = %s AND id_usuario = %s",
            (id_spot, usuario.id),
        )
        propia = cur.fetchone()
        cur.execute(
            "SELECT 1 FROM calificaciones WHERE id_spot = %s AND id_usuario = %s",
            (id_spot, otro_usuario.id),
        )
        ajena = cur.fetchone()
        cur.execute(
            "DELETE FROM calificaciones WHERE id_spot = %s AND id_usuario = %s",
            (id_spot, usuario.id),
        )
        if creado:
            cur.execute("DELETE FROM calificaciones WHERE id_spot = %s", (id_spot,))
            cur.execute("DELETE FROM spots WHERE id_spot = %s", (id_spot,))
        conn.commit()
    finally:
        conn.close()

    assert propia is not None, "la calificación no quedó a nombre del dueño del token"
    assert ajena is None, "se calificó a nombre de otro usuario"


# ---------------------------------------------------------------------------
# Preguntas y respuestas de eventos (IDOR — Fase 4)
# ---------------------------------------------------------------------------

def test_responder_pregunta_de_evento_exige_token(cliente):
    """
    Antes no pedía autenticación y confiaba en el id_usuario del body: cualquiera
    respondía una pregunta declarando ser el creador del evento. Ahora exige token.
    """
    r = cliente.post("/api/eventos/preguntas/1/responder", json={"texto": "hola"})
    assert r.status_code == 401


def test_crear_pregunta_de_evento_exige_token(cliente):
    """Misma clase: el autor de la pregunta salía del body. Ahora sale del token."""
    r = cliente.post("/api/eventos/999999/preguntas", json={"texto": "hola"})
    assert r.status_code == 401
