"""
Lectura de perfiles por id.

Cubre dos correcciones:

1. El id del path identifica al usuario A CONSULTAR, no a quien pregunta. Antes,
   con un token presente, `resolver_identidad` sobrescribía ese id con el del
   token, así que ver el perfil (o las stats) de otro devolvía los propios.

2. El email es PII (S-4.4, AUDIT.md): en /api/users/{id} solo lo ve el propio
   usuario o un administrador. /api/users/{id}/public nunca lo expone.
"""
from app.core.database import get_db


# ---------------------------------------------------------------------------
# El perfil consultado es el del path, no el del token
# ---------------------------------------------------------------------------

def test_perfil_publico_de_otro_es_de_ese_otro(cliente, usuario, otro_usuario):
    r = cliente.get(f"/api/users/{otro_usuario.id}/public", headers=usuario.cabecera)
    assert r.status_code == 200
    d = r.json()
    assert d["id_usuario"] == otro_usuario.id
    assert d["nickname"] == otro_usuario.nickname


def test_perfil_publico_no_expone_email(cliente, usuario, otro_usuario):
    r = cliente.get(f"/api/users/{otro_usuario.id}/public", headers=usuario.cabecera)
    assert r.status_code == 200
    assert "email" not in r.json()


def test_stats_publicas_son_del_usuario_del_path(cliente, usuario, otro_usuario):
    conn = get_db()
    try:
        cur = conn.cursor()
        cur.execute(
            "UPDATE usuarios SET total_retos = 10, retos_ganados = 7, retos_perdidos = 3 "
            "WHERE id_usuario = %s",
            (otro_usuario.id,),
        )
        conn.commit()
    finally:
        conn.close()

    r = cliente.get(f"/api/users/{otro_usuario.id}/stats", headers=usuario.cabecera)
    assert r.status_code == 200
    assert r.json()["retos_ganados"] == 7, "las stats salieron del token, no del path"


# ---------------------------------------------------------------------------
# Email: solo el dueño o un admin (S-4.4)
# ---------------------------------------------------------------------------

def test_el_dueno_ve_su_propio_email(cliente, usuario):
    r = cliente.get(f"/api/users/{usuario.id}", headers=usuario.cabecera)
    assert r.status_code == 200
    assert "email" in r.json()


def test_no_se_expone_el_email_de_otro(cliente, usuario, otro_usuario):
    r = cliente.get(f"/api/users/{usuario.id}", headers=otro_usuario.cabecera)
    assert r.status_code == 200
    assert "email" not in r.json(), "se filtró el email de otro usuario"


def test_sin_token_no_se_expone_el_email(cliente, usuario):
    r = cliente.get(f"/api/users/{usuario.id}")
    assert r.status_code == 200
    assert "email" not in r.json(), "se filtró el email sin autenticación"


def test_un_admin_ve_el_email_de_cualquiera(cliente, usuario, admin):
    r = cliente.get(f"/api/users/{usuario.id}", headers=admin.cabecera)
    assert r.status_code == 200
    assert "email" in r.json()
