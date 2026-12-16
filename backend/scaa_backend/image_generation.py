"""Adaptador optativo para la API local de trabajos de stable-diffusion.cpp."""

import asyncio
import base64
import json
from hashlib import sha256
from hmac import compare_digest, digest
import logging
import re
import secrets
from urllib.parse import urlsplit

import httpx

from .arasaac import MAX_IMAGE_BYTES

PROVIDER = "stable-diffusion.cpp"
MAX_RESPONSE = ((MAX_IMAGE_BYTES + 2) // 3) * 4 + 65536
logger = logging.getLogger(__name__)


class ImageGenerationError(Exception):
    def __init__(self, status, message):
        self.status = status
        super().__init__(message)


class LocalImageGenerator:
    def __init__(self, base_url, timeout, transport=None):
        url = urlsplit(base_url)
        if (url.scheme != "http" or url.hostname not in {"localhost", "127.0.0.1", "::1"}
                or url.username or url.password or url.path.rstrip("/") or url.query or url.fragment):
            raise ValueError("SCAA_IMAGE_PROVIDER_URL debe ser una URL HTTP de loopback.")
        self.url = base_url.rstrip("/") + "/sdcpp/v1"
        self.timeout = timeout
        self.transport = transport
        self._busy = asyncio.Lock()
        self._key = secrets.token_bytes(32)

    def proof(self, image):
        return digest(self._key, sha256(image).digest(), "sha256").hex()

    def verifies(self, image, proof):
        return compare_digest(self.proof(image), proof)

    @staticmethod
    async def _json(client, method, path, **kwargs):
        async with client.stream(method, path, **kwargs) as response:
            response.raise_for_status()
            buffer = bytearray()
            async for chunk in response.aiter_bytes(65536):
                buffer.extend(chunk)
                if len(buffer) > MAX_RESPONSE:
                    raise ValueError("Respuesta demasiado grande")
            return json.loads(buffer)

    async def generate(self, label, disconnected):
        if self._busy.locked():
            raise ImageGenerationError(429, "Ya se está generando un pictograma. Reintenta al terminar.")
        async with self._busy, httpx.AsyncClient(
            base_url=self.url, timeout=8.0, trust_env=False, transport=self.transport,
        ) as client:
            try:
                async with asyncio.timeout(self.timeout):
                    return await self._generate(client, label, disconnected)
            except (httpx.TimeoutException, TimeoutError) as error:
                raise ImageGenerationError(504, "El generador de imágenes tardó demasiado.") from error
            except httpx.HTTPError as error:
                raise ImageGenerationError(503, "El generador local de imágenes no está disponible.") from error
            except (ValueError, KeyError, IndexError, TypeError) as error:
                raise ImageGenerationError(502, "El generador no devolvió una imagen válida.") from error

    async def _generate(self, client, label, disconnected):
        job = await self._json(client, "POST", "img_gen", json={
            "prompt": (
                "Pictograma de comunicación aumentativa, fondo blanco liso, contornos claros, "
                f"una sola acción u objeto, sin texto. Concepto: {label}"
            ),
            "width": 512,
            "height": 512,
            "batch_count": 1,
            "preview": "none",
            "output_format": "png",
            "embed_image_metadata": False,
        })
        identifier = job["id"]
        if not isinstance(identifier, str) or not re.fullmatch(r"[A-Za-z0-9_-]{1,80}", identifier):
            raise ValueError("Identificador inválido")
        path = f"jobs/{identifier}"
        terminal = False
        try:
            while True:
                if await disconnected():
                    raise ImageGenerationError(499, "Generación cancelada.")
                job = await self._json(client, "GET", path)
                status = job["status"]
                terminal = status in {"completed", "cancelled", "failed"}
                if status == "completed":
                    data = base64.b64decode(job["result"]["images"][0]["b64_json"], validate=True)
                    if len(data) > MAX_IMAGE_BYTES:
                        raise ValueError("Imagen demasiado grande")
                    return data
                if terminal:
                    raise ImageGenerationError(
                        499 if status == "cancelled" else 502,
                        "Generación cancelada." if status == "cancelled" else "La generación de imagen falló.",
                    )
                if status not in {"queued", "generating"}:
                    raise ValueError("Estado desconocido")
                await asyncio.sleep(0.5)
        finally:
            if not terminal:
                try:
                    async with asyncio.timeout(2):
                        (await client.post(f"{path}/cancel")).raise_for_status()
                except (httpx.HTTPError, TimeoutError):
                    logger.warning("No se pudo cancelar el trabajo de generación de imagen")
