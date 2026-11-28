"""Pruebas de rendimiento de SkateClub (Sprint 5).

Simula usuarios que abren el mapa, buscan spots, leen el feed y el ranking:
los endpoints de lectura más usados de la app.

Ejecutar contra el entorno local (docker compose up -d):
    pip install locust
    locust -f tests/rendimiento/locustfile.py --host http://localhost:8000 \
           --headless -u 50 -r 5 -t 2m --csv resultados_rendimiento

Criterio de aceptación (RNF-01): percentil 95 < 500 ms en los endpoints
frecuentes y 0 % de errores con 50 usuarios concurrentes. Los CSV generados son la evidencia.
"""
import random

from locust import HttpUser, between, task

# Coordenadas de referencia en Santiago para las consultas por proximidad.
PUNTOS = [(-33.4372, -70.6506), (-33.4569, -70.6483), (-33.4250, -70.6100)]
BUSQUEDAS = ["plaza", "bowl", "park", "skate", "rampa"]


class SkaterAnonimo(HttpUser):
    wait_time = between(1, 3)

    @task(4)
    def ver_mapa(self):
        self.client.get("/api/spots", name="/api/spots")

    @task(2)
    def buscar_spot(self):
        q = random.choice(BUSQUEDAS)
        self.client.get(f"/api/spots/search?q={q}", name="/api/spots/search")

    @task(2)
    def ver_feed(self):
        self.client.get("/api/posts/", name="/api/posts/")

    @task(1)
    def ver_ranking(self):
        self.client.get("/api/game/leaderboard", name="/api/game/leaderboard")

    @task(1)
    def ver_eventos(self):
        self.client.get("/api/eventos", name="/api/eventos")

    @task(1)
    def ping(self):
        self.client.get("/api/ping", name="/api/ping")
