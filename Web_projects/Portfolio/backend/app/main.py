"""Main FastAPI application module.

Security:
- CORS (Cross-Origin Resource Sharing): browsers enforce the SOP (Same-Origin Policy)
  by default and block asynchronous requests from another origin. CORS middleware
  defines allowed origins, methods, and headers to prevent unauthorized cross-origin requests.
- Zero-friction setup: SQLite tables are created automatically during application startup,
  so the database does not need to be configured manually.
"""
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import CORS_ORIGINS
from app.database import engine, Base
# Import models so SQLAlchemy registers their metadata in Base.
import app.models  # noqa: F401
from app.routers import auth_router, links_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Ensure that all tables exist.
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(
    title="Private Links Registry API (Lab 03)",
    description=(
        "Educational REST API demonstrating JWT authentication, "
        "protection against BOLA/IDOR (OWASP API Security Top 1:2023), "
        "SQLAlchemy 2.0 relationships, and Pydantic v2 schema validation."
    ),
    version="1.0.0",
    lifespan=lifespan
)

# Configure the CORS (Cross-Origin Resource Sharing) policy.
# This allows the frontend to communicate with the API on another local port.
app.add_middleware(
    CORSMiddleware,
    # [Required in production]: strict allowlist of known origins. Do not use "*" with authentication.
    allow_origins=CORS_ORIGINS,
    # [Required for local development]: allow any local frontend port.
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    # [Required for sessions and authentication]: allow browser credentials.
    allow_credentials=True,
    # [Required for CRUD]: allow modifying methods in preflight OPTIONS requests.
    allow_methods=["*"],
    # [Required for JWT]: allow the Authorization: Bearer <token> and Content-Type headers.
    allow_headers=["*"],
)

# Register routers.
app.include_router(auth_router)
app.include_router(links_router)


@app.get("/", tags=["Health"])
def root():
    """Return the server health status."""
    return {
        "status": "online",
        "service": "Private Links Registry API",
        "docs_url": "/docs",
        "endpoints": {
            "auth": "/api/auth",
            "links": "/api/links"
        }
    }
