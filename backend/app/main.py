import logging
import os
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.responses import JSONResponse

from app import db

logger = logging.getLogger("cargogrid")


@asynccontextmanager
async def lifespan(app: FastAPI):
    if os.environ.get("DB_HOST"):
        try:
            db.bootstrap()
        except Exception:
            logger.exception("Database bootstrap failed; /api/db-health will report it")
    yield


app = FastAPI(title="CargoGrid API", lifespan=lifespan)


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/api/health")
def api_health():
    return {"status": "healthy", "service": "cargogrid-api"}


@app.get("/api/db-health")
def db_health():
    try:
        version = db.postgis_version()
    except Exception as exc:
        logger.exception("Database health check failed")
        return JSONResponse(
            status_code=503,
            content={"status": "unavailable", "error": type(exc).__name__},
        )
    return {"status": "healthy", "database": db.DB_NAME, "postgis": version}