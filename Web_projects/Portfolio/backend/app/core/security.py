"""Password hashing and JWT security helpers.

Security topics covered:
1. Password hashing with bcrypt:
   - bcrypt is intentionally slow and has an adjustable work factor;
   - it generates a unique salt for every password and limits rainbow-table attacks.
2. JSON Web Tokens (JWT):
   - JWT provides stateless authorization;
   - HMAC-SHA256 protects payload integrity and authenticity;
   - the `exp` claim limits the token lifetime;
   - Base64Url encoding is not encryption, so anyone can read a JWT payload.
"""
from datetime import datetime, timedelta, timezone
import bcrypt
import jwt
from app.core.config import SECRET_KEY, ALGORITHM, ACCESS_TOKEN_EXPIRE_MINUTES


def hash_password(password: str) -> str:
    """Hash a plaintext password with bcrypt and a unique salt."""
    pwd_bytes = password.encode("utf-8")
    salt = bcrypt.gensalt(rounds=12)
    hashed_bytes = bcrypt.hashpw(pwd_bytes, salt)
    return hashed_bytes.decode("utf-8")


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verify a password using a constant-time comparison."""
    try:
        return bcrypt.checkpw(
            plain_password.encode("utf-8"),
            hashed_password.encode("utf-8")
        )
    except Exception:
        return False


def create_access_token(data: dict, expires_delta: timedelta | None = None) -> str:
    """Create a JWT with the supplied claims and an expiration time."""
    to_encode = data.copy()
    now = datetime.now(timezone.utc)
    if expires_delta:
        expire = now + expires_delta
    else:
        expire = now + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    
    # PyJWT validates the `exp` claim while decoding.
    to_encode.update({"exp": expire, "iat": now})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt


def decode_access_token(token: str) -> dict:
    """Verify the JWT signature and expiration time."""
    return jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
