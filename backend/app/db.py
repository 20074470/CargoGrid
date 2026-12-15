import os

import psycopg
from psycopg import sql

DB_NAME = os.environ.get("DB_NAME", "cargogrid")


def _connect(dbname: str, autocommit: bool = False) -> psycopg.Connection:
    return psycopg.connect(
        host=os.environ["DB_HOST"],
        port=os.environ.get("DB_PORT", "5432"),
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        dbname=dbname,
        sslmode="require",
        connect_timeout=5,
        autocommit=autocommit,
    )


def bootstrap() -> None:
    """Create the app database and the PostGIS extension if they don't exist yet."""
    with _connect("postgres", autocommit=True) as conn:
        exists = conn.execute(
            "SELECT 1 FROM pg_database WHERE datname = %s", (DB_NAME,)
        ).fetchone()
        if not exists:
            conn.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(DB_NAME)))
    with _connect(DB_NAME, autocommit=True) as conn:
        conn.execute("CREATE EXTENSION IF NOT EXISTS postgis")


def postgis_version() -> str:
    with _connect(DB_NAME) as conn:
        return conn.execute("SELECT PostGIS_Version()").fetchone()[0]
    