from fastapi import FastAPI

app = FastAPI(title="CargoGrid API")


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/api/health")
def api_health():
    return {"status": "healthy", "service": "cargogrid-api"}