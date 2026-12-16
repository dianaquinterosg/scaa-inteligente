"""Acceso administrativo mediante HTTP para las pruebas de regresión."""

from contextlib import contextmanager
import secrets

from fastapi.testclient import TestClient

PASSWORD = secrets.token_urlsafe(24)


@contextmanager
def admin_client(app):
    with TestClient(app, base_url="https://testserver") as client:
        login = client.post("/api/v1/admin/session", json={"password": PASSWORD})
        if login.status_code == 503:
            app.state.administration.configure(PASSWORD)
            login = client.post("/api/v1/admin/session", json={"password": PASSWORD})
        client.headers["Authorization"] = "Bearer " + login.raise_for_status().json()["token"]
        yield client
