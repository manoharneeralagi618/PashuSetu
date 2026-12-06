from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import get_settings
from .db import close_pool, open_pool
from .routers import alerts, animals, cases, lab, me, reference, surveillance


@asynccontextmanager
async def lifespan(app: FastAPI):
    open_pool()
    yield
    close_pool()


app = FastAPI(
    title="PashuSetu API",
    description="Livestock health screening, veterinary review, laboratory and surveillance services.",
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[o.strip() for o in get_settings().cors_origins.split(",") if o.strip()],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

for r in (me, reference, animals, cases, lab, surveillance, alerts):
    app.include_router(r.router)


@app.get("/health", tags=["system"])
def health():
    return {"status": "ok"}
