"""FastAPI application dependencies.

Security:
- The `get_current_user` dependency requires authentication before endpoint code runs
  according to the fail-closed principle.
- Invalid, forged, or expired tokens immediately return HTTP 401 Unauthorized with
  the `WWW-Authenticate: Bearer` header.
"""
from typing import Generator
import jwt
from fastapi import Depends, HTTPException, status, Request
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.database import SessionLocal
from app.models.user import User
from app.core.security import decode_access_token

# OAuth2PasswordBearer with auto_error=False accepts authentication through either
# the 'Authorization: Bearer <token>' header (Swagger or cURL) or a secure
# HttpOnly session cookie (the browser after a refresh).
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/auth/login", auto_error=False)


def get_db() -> Generator[Session, None, None]:
    """Manage the database session lifecycle for one HTTP request.

    The connection is always closed with ``db.close()`` in the ``finally`` block.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_current_user(
    request: Request,
    token: str | None = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
) -> User:
    """Extract the user identity from the Authorization header or an HttpOnly cookie.

    Security approach:
    - Swagger UI and CLI clients send the token in the Authorization header.
    - Browsers send the token in a secure HttpOnly cookie, which helps protect it from
      XSS attacks and keeps the user logged in after a page refresh.
    """
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Invalid or expired authentication token",
        headers={"WWW-Authenticate": "Bearer"},
    )

    # 1. Prefer the Authorization: Bearer <token> header.
    # 2. Fall back to the HttpOnly 'access_token' cookie.
    actual_token = token or request.cookies.get("access_token")
    if not actual_token:
        raise credentials_exception

    try:
        payload = decode_access_token(actual_token)
        username: str | None = payload.get("sub")
        if username is None:
            raise credentials_exception
    except (jwt.PyJWTError, jwt.ExpiredSignatureError):
        # Reject forged or expired tokens.
        raise credentials_exception

    stmt = select(User).where(User.username == username)
    user = db.scalars(stmt).first()
    if user is None:
        raise credentials_exception

    return user
