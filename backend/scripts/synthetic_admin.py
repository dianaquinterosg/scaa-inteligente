"""Configura una credencial efímera para las sondas con bases temporales."""

from secrets import token_urlsafe

from scaa_backend.administration import Administration
from scaa_backend.database import Database
from scaa_backend.migrate import migrate


def prepare(settings):
    if settings.environment != "test":
        raise ValueError("La sonda requiere un entorno test")
    database = Database(settings.database_path)
    database.initialize()
    database.require_private()
    migrate(database)
    password = token_urlsafe(24)
    Administration(database).configure(password)
    return password


def login(client, password, path="/api/v1/admin/session"):
    response = client.post(path, json={"password": password}).raise_for_status()
    client.headers["Authorization"] = "Bearer " + response.json()["token"]
