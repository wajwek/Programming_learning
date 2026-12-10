"""Application configuration.

Security notes:
- CWE-798: never hard-code credentials. Production secrets must come from
  environment variables or a secret manager.
- RFC 7518 section 3.2: HS256 requires a key of at least 256 bits (32 bytes).
"""
import os

# The application must receive the signing key from the environment.
_secret_key = os.getenv("SECRET_KEY")
if not _secret_key:
    raise RuntimeError("SECRET_KEY must be set to a random value of at least 32 bytes")
SECRET_KEY: str = _secret_key

ALGORITHM: str = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))

# SQLite keeps local development configuration simple.
DATABASE_URL: str = os.getenv("DATABASE_URL", "sqlite:///./links.db")

# Allow local frontend development servers.
CORS_ORIGINS: list[str] = [
    "http://localhost:8000",
    "http://127.0.0.1:8000",
    "http://localhost:5500",
    "http://127.0.0.1:5500",
    "http://localhost:3000",
    "http://127.0.0.1:3000",
    "http://localhost:5173",
    "http://127.0.0.1:5173",
]
