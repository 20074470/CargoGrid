from fastapi import FastAPI

app = FastAPI(title="CargoGrid API")


@app.get("/health")
def health():
    return {"status": "healthy"}
