from fastapi.testclient import TestClient

from app import db
from app.main import app

client = TestClient(app)


def test_health_returns_healthy():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_api_health_returns_service_name():
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json() == {"status": "healthy", "service": "cargogrid-api"}


def test_db_health_reports_postgis_version(monkeypatch):
    monkeypatch.setattr(db, "postgis_version", lambda: "3.5 USE_GEOS=1 USE_PROJ=1")
    response = client.get("/api/db-health")
    assert response.status_code == 200
    assert response.json()["postgis"].startswith("3.5")


def test_db_health_returns_503_when_database_unreachable(monkeypatch):
    def unreachable():
        raise ConnectionError("no database")

    monkeypatch.setattr(db, "postgis_version", unreachable)
    response = client.get("/api/db-health")
    assert response.status_code == 503
    assert response.json()["status"] == "unavailable"