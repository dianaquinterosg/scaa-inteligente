"""Credencial local y sesión administrativa única del MVP."""

from hashlib import scrypt, sha256
from hmac import compare_digest
import math
import re
import secrets
from time import time

from fastapi import APIRouter, HTTPException, Request, Response
from pydantic import BaseModel, SecretStr, ValidationError
from starlette.concurrency import run_in_threadpool

from .database import Database

SESSION_SECONDS = 15 * 60
ATTEMPT_WINDOW = 5 * 60
MAX_FAILURES = 5
TOKEN = re.compile(r"[A-Za-z0-9_-]{43}")
router = APIRouter(prefix="/api/v1/admin")


def password_bytes(password: str) -> bytes:
    if not 15 <= len(password) <= 128 or not password.strip():
        raise ValueError("Usa una contraseña de 15 a 128 caracteres.")
    return password.encode("utf-8")


def password_hash(password: bytes, salt: bytes) -> bytes:
    return scrypt(password, salt=salt, n=2**15, r=8, p=3, maxmem=64 * 1024**2, dklen=32)


class Administration:
    def __init__(self, database: Database):
        self.database = database

    def configure(self, password: str, *, replace: bool = False) -> None:
        salt = secrets.token_bytes(16)
        digest = password_hash(password_bytes(password), salt)
        with self.database.connection() as connection:
            connection.execute("BEGIN IMMEDIATE")
            if replace:
                connection.execute("DELETE FROM administrator WHERE id=1")
            if not connection.execute(
                "INSERT OR IGNORE INTO administrator (id, password_hash, salt) VALUES (1, ?, ?)",
                (digest, salt),
            ).rowcount:
                raise ValueError("La credencial ya está configurada. Usa la opción explícita de reemplazo.")

    def login(self, password: str) -> str:
        # Serializa el contador y evita verificaciones costosas simultáneas.
        with self.database.connection() as connection:
            connection.execute("BEGIN IMMEDIATE")
            row = connection.execute(
                "SELECT password_hash, salt, failures, attempt_deadline FROM administrator WHERE id=1"
            ).fetchone()
            if row is None:
                raise HTTPException(503, "La persona operadora debe configurar la credencial en el Mac.")
            digest, salt, failures, deadline = row
            now = time()
            if now >= deadline:
                failures, deadline = 0, now + ATTEMPT_WINDOW
            if failures >= MAX_FAILURES:
                raise limited(deadline, now)

            try:
                candidate = password_bytes(password)
            except ValueError:
                candidate = b""
            if candidate and compare_digest(digest, password_hash(candidate, salt)):
                token = secrets.token_urlsafe(32)
                connection.execute(
                    "UPDATE administrator SET failures=0, attempt_deadline=0, "
                    "token_digest=?, session_expires_at=? WHERE id=1",
                    (token_digest(token), time() + SESSION_SECONDS),
                )
                return token

            failures += 1
            if failures == MAX_FAILURES:
                deadline = time() + ATTEMPT_WINDOW
            connection.execute(
                "UPDATE administrator SET failures=?, attempt_deadline=? WHERE id=1", (failures, deadline)
            )
        if failures == MAX_FAILURES:
            raise limited(deadline, time())
        raise unauthorized("Credencial incorrecta.")

    def valid(self, token: str) -> bool:
        with self.database.connection() as connection:
            row = connection.execute(
                "SELECT token_digest, session_expires_at FROM administrator WHERE id=1"
            ).fetchone()
        return (
            row is not None
            and row[0] is not None
            and compare_digest(row[0], token_digest(token))
            and time() < row[1]
        )

    def logout(self, token: str) -> None:
        with self.database.connection() as connection:
            connection.execute(
                "UPDATE administrator SET token_digest=NULL, session_expires_at=NULL WHERE id=1 AND token_digest=?",
                (token_digest(token),),
            )


def limited(deadline, now):
    return HTTPException(
        429, "Demasiados intentos. Espera cinco minutos antes de volver a intentar.",
        headers={"Retry-After": str(max(1, math.ceil(deadline - now)))},
    )


def token_digest(token: str) -> bytes:
    return sha256(token.encode("ascii")).digest()


def bearer(request: Request) -> str | None:
    scheme, _, token = request.headers.get("authorization", "").partition(" ")
    return token if scheme.lower() == "bearer" and TOKEN.fullmatch(token) else None


def unauthorized(message="Inicia sesión como administrador."):
    return HTTPException(401, message, headers={"WWW-Authenticate": "Bearer"})


def require_admin(request: Request) -> str:
    token = bearer(request)
    if token is None or not request.app.state.administration.valid(token):
        raise unauthorized()
    return token


class Login(BaseModel):
    password: SecretStr


@router.post("/session")
async def login(request: Request):
    body = bytearray()
    async for chunk in request.stream():
        if len(body) + len(chunk) > 2048:
            raise HTTPException(413, "La solicitud de acceso es demasiado grande.")
        body.extend(chunk)
    try:
        payload = Login.model_validate_json(body)
    except ValidationError:
        raise HTTPException(422, "Ingresa una contraseña válida.") from None
    token = await run_in_threadpool(
        request.app.state.administration.login, payload.password.get_secret_value()
    )
    return {"token": token, "expires_in": SESSION_SECONDS}


@router.delete("/session", status_code=204)
def logout(request: Request):
    token = bearer(request)
    if token is not None:
        request.app.state.administration.logout(token)
    return Response(status_code=204)
