"""API SCAA: perfil, catálogo y rutinas."""

from contextlib import asynccontextmanager
from ipaddress import ip_address
import logging
import sqlite3

from fastapi import Depends, FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from .administration import Administration, require_admin, router as admin_router
from .arasaac import ArasaacClient
from .catalog import Catalog, CatalogError
from .catalog_api import router as catalog_router
from .database import Database
from .image_generation import LocalImageGenerator
from .settings import Settings
from .recommendations import router as recommendations_router
from .routine_api import router as routine_router
from .routine_generation import OllamaGenerator
from .routine_repository import RoutineRepository
from .migrate import migrate
from .profile import ProfilePayload, ProfileRepository, ProfileResponse

logger = logging.getLogger(__name__)


class HealthResponse(BaseModel):
    status: str
    database: str
    environment: str


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or Settings.from_env()
    database = Database(settings.database_path)
    profiles = ProfileRepository(database)
    catalog = Catalog(database)

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        database.initialize()
        database.require_private()
        migrate(database)
        catalog.recover_files()
        yield

    app = FastAPI(title="SCAA Inteligente", version="0.3.0", lifespan=lifespan)
    app.state.administration = Administration(database)
    app.state.database = database
    app.state.profiles = profiles
    app.state.catalog = catalog
    app.state.image_generator = (
        LocalImageGenerator(settings.image_provider_url, settings.image_timeout)
        if settings.image_provider_url else None
    )
    app.state.arasaac = ArasaacClient()
    app.state.exact_label_lookup = settings.ollama_prompt_profile == "linguistic"
    app.state.contextual_external_match = settings.routine_external_match == "contextual"
    app.state.generator = OllamaGenerator(
        settings.ollama_base_url, settings.ollama_model, settings.ollama_timeout,
        prompt_profile=settings.ollama_prompt_profile,
    )
    app.state.recommendation_generator = app.state.generator
    app.state.routines = RoutineRepository(database, catalog)
    app.include_router(admin_router)
    app.include_router(catalog_router)
    app.include_router(routine_router)
    app.include_router(recommendations_router)

    @app.middleware("http")
    async def require_secure_transport(request: Request, call_next):
        if request.scope["scheme"] != "https":
            try:
                local = request.client is not None and ip_address(request.client.host).is_loopback
            except ValueError:
                local = False
            if not local:
                return JSONResponse(
                    status_code=403, content={"detail": "Usa HTTPS fuera de loopback."}
                )
        response = await call_next(request)
        if "authorization" in request.headers or request.url.path.startswith(
            ("/api/v1/admin/", "/api/v1/profile", "/api/v1/routines")
        ):
            response.headers["Cache-Control"] = "no-store"
        return response

    @app.exception_handler(CatalogError)
    async def catalog_error(request, error: CatalogError):
        return JSONResponse(status_code=error.status, content={"detail": error.detail})

    @app.exception_handler(sqlite3.Error)
    @app.exception_handler(OSError)
    async def storage_error(request, error):
        logger.error("Almacenamiento no disponible", exc_info=error)
        return JSONResponse(status_code=503, content={"detail": "No pudimos completar la operación. Reintenta."})

    @app.exception_handler(RequestValidationError)
    async def validation_error(request, error: RequestValidationError):
        # No reflejar datos personales ni texto Unicode inválido en errores.
        detail = [{"loc": [part.encode("utf-8", errors="replace").decode() if isinstance(part, str) else part
                           for part in item["loc"]],
                   "msg": item["msg"].removeprefix("Value error, "), "type": item["type"]}
                  for item in error.errors()]
        return JSONResponse(status_code=422, content={"detail": detail})

    @app.get("/api/v1/profile", response_model=ProfileResponse, dependencies=[Depends(require_admin)])
    def load_profile() -> ProfileResponse:
        try:
            profile = profiles.load()
        except (sqlite3.Error, OSError) as error:
            raise HTTPException(status_code=503, detail="No se pudo consultar el perfil") from error
        if profile is None:
            raise HTTPException(status_code=404, detail="Perfil no configurado")
        return profile

    @app.put("/api/v1/profile", response_model=ProfileResponse, dependencies=[Depends(require_admin)])
    def save_profile(payload: ProfilePayload) -> ProfileResponse:
        try:
            return profiles.save(payload)
        except (sqlite3.Error, OSError) as error:
            raise HTTPException(status_code=503, detail="No se pudo guardar el perfil") from error

    @app.get("/api/v1/health", response_model=HealthResponse)
    def health() -> HealthResponse:
        try:
            database.check()
        except (sqlite3.Error, OSError) as error:
            logger.exception("Almacenamiento no disponible")
            raise HTTPException(status_code=503, detail="Almacenamiento no disponible") from error
        return HealthResponse(status="ok", database="ok", environment=settings.environment)

    return app


app = create_app()
