"""Configure the SQLite database with SQLAlchemy 2.0.

Security and architecture:
- The ORM (Object-Relational Mapping) parameterizes SQL queries automatically,
  providing a basic defense against SQL injection (CWE-89).
- `check_same_thread: False` is required by SQLite in multithreaded or asynchronous
  environments such as FastAPI, where an HTTP request may run in a separate pool thread.
"""
from sqlalchemy import create_engine  # type: ignore[import-not-found]
from sqlalchemy.orm import sessionmaker, DeclarativeBase
from app.core.config import DATABASE_URL

# Database engine.
engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {}
)

# Database session factory.
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


# Modern SQLAlchemy 2.0 model base class.
class Base(DeclarativeBase):
    pass
