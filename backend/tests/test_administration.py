from pathlib import Path

from fastapi.testclient import TestClient
import pytest

import scaa_backend.administration as administration
from scaa_backend.main import create_app
from scaa_backend.settings import Settings
from admin_support import PASSWORD

API = "/api/v1"
SESSION = API + "/admin/session"
PROFILE = API + "/profile"


def authenticate(client, password=PASSWORD):
    response = client.post(SESSION, json={"password": password})
    return response


def header(response):
    return {"Authorization": "Bearer " + response.raise_for_status().json()["token"]}


@pytest.fixture
def secured(tmp_path):
    app = create_app(Settings("test", tmp_path))
    with TestClient(app, client=("127.0.0.1", 50000)) as client:
        app.state.administration.configure(PASSWORD)
        yield app, client


def test_initial_setup_and_password_storage(tmp_path):
    app = create_app(Settings("test", tmp_path))
    with TestClient(app, base_url="https://testserver") as client:
        assert authenticate(client).status_code == 503
        assert client.get(PROFILE).status_code == 401
        with pytest.raises(ValueError):
            app.state.administration.configure("1234")
        app.state.administration.configure(PASSWORD)
        with pytest.raises(ValueError):
            app.state.administration.configure(PASSWORD)
        response = authenticate(client)
        token = response.raise_for_status().json()["token"]
        assert response.headers["cache-control"] == "no-store"
        with app.state.database.connection() as db:
            digest, salt, token_hash = db.execute(
                "SELECT password_hash, salt, token_digest FROM administrator"
            ).fetchone()
        assert len(salt) == 16 and len(digest) == 32
        assert digest != PASSWORD.encode()
        assert token_hash == administration.token_digest(token)
        app.state.administration.configure(PASSWORD, replace=True)
        assert client.get(PROFILE, headers={"Authorization": f"Bearer {token}"}).status_code == 401
        with app.state.database.connection() as db:
            new_salt = db.execute("SELECT salt FROM administrator").fetchone()[0]
        assert new_salt != salt


@pytest.mark.parametrize(("method", "route"), [
    ("GET", "/profile"), ("PUT", "/profile"),
    ("GET", "/pictograms/search?q=agua"),
    ("GET", "/pictograms/arasaac/1/image"), ("POST", "/pictograms/generate"),
    ("POST", "/pictograms"), ("PUT", "/pictograms/1"), ("DELETE", "/pictograms/1"),
    ("POST", "/categories"), ("PUT", "/categories/1"), ("DELETE", "/categories/1"),
    ("POST", "/routines"), ("PUT", "/routines/1"), ("DELETE", "/routines/1"),
    ("POST", "/routines/proposals"), ("POST", "/recommendations"),
])
def test_direct_administrative_requests_reject_unauthenticated_access(tmp_path, method, route):
    with TestClient(create_app(Settings("test", tmp_path)), base_url="https://testserver") as client:
        response = client.request(method, API + route, json={})
        assert response.status_code == 401
        assert response.headers["WWW-Authenticate"] == "Bearer"


def test_profile_and_public_routine_projection(secured):
    app, client = secured
    auth = header(authenticate(client))
    assert client.put(PROFILE, json={"alias": "Prueba", "interests": ["Dato privado"]}, headers=auth).status_code == 200
    assert client.get(PROFILE).status_code == 401
    assert client.get(PROFILE, headers=auth).json()["interests"] == ["Dato privado"]
    with app.state.database.connection() as db:
        db.execute("INSERT INTO routine(profile_id,name,description) VALUES (1,'Higiene','Texto privado')")
    for route in ("/routines", "/routines/1"):
        public = client.get(API + route)
        private = client.get(API + route, headers=auth)
        assert public.status_code == 200
        assert "Texto privado" not in public.text and "Texto privado" in private.text
        assert public.headers["cache-control"] == "no-store"
    for route in ("/health", "/categories", "/pictograms"):
        assert client.get(API + route).status_code == 200


def test_rotation_logout_and_expiry(secured, monkeypatch):
    _, client = secured
    now = 1000
    monkeypatch.setattr(administration, "time", lambda: now)
    first = header(authenticate(client))
    second = header(authenticate(client))
    assert first != second
    assert client.get(PROFILE, headers=first).status_code == 401
    assert client.delete(SESSION, headers=first).status_code == 204
    assert client.get(PROFILE, headers=second).status_code == 404
    assert client.delete(SESSION, headers=second).status_code == 204
    assert client.get(PROFILE, headers=second).status_code == 401
    token = header(authenticate(client))
    now += administration.SESSION_SECONDS - 1
    assert client.get(PROFILE, headers=token).status_code == 404
    now += 1
    assert client.get(PROFILE, headers=token).status_code == 401


def test_attempt_limit_persists_and_recovers(tmp_path, monkeypatch):
    now = 1000
    monkeypatch.setattr(administration, "time", lambda: now)
    settings = Settings("test", tmp_path)
    app = create_app(settings)
    with TestClient(app, base_url="https://testserver") as client:
        app.state.administration.configure(PASSWORD)
        for _ in range(4):
            assert authenticate(client, "credencial incorrecta").status_code == 401
        blocked = authenticate(client, "credencial incorrecta")
        assert blocked.status_code == 429
        assert blocked.headers["Retry-After"] == "300"
    with TestClient(create_app(settings), base_url="https://testserver") as client:
        assert authenticate(client).status_code == 429
        assert client.get(API + "/pictograms").status_code == 200
        now += 300
        assert authenticate(client).status_code == 200
        assert authenticate(client, "credencial incorrecta").status_code == 401


def test_transport_and_forwarded_header(tmp_path):
    app = create_app(Settings("test", tmp_path))
    with TestClient(app, client=("192.0.2.30", 50000)) as client:
        assert authenticate(client).status_code == 403
        assert client.get(API + "/health", headers={"X-Forwarded-Proto": "https"}).status_code == 403
    with TestClient(app, base_url="https://testserver", client=("192.0.2.30", 50000)) as client:
        app.state.administration.configure(PASSWORD)
        assert authenticate(client).status_code == 200


def test_backend_rejects_a_world_readable_database(tmp_path):
    settings = Settings("test", Path(tmp_path))
    app = create_app(settings)
    app.state.database.initialize()
    settings.database_path.chmod(0o644)
    with pytest.raises(PermissionError):
        with TestClient(app, base_url="https://testserver"):
            pytest.fail("La API no debe iniciar con SQLite accesible a terceros")
