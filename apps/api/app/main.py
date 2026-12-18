from fastapi import FastAPI

app = FastAPI(title="Engineering Co-Pilot API")


@app.get("/healthz", include_in_schema=False)
async def health_check() -> dict[str, str]:
    return {"status": "ok"}
