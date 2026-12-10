"""Pydantic schemas for JWT tokens.

Security (RFC 6750):
- The `bearer` token type means that the token holder is treated as an authenticated subject.
- The token must resist tampering, so it uses an HMAC-SHA256 cryptographic signature.
"""
from pydantic import BaseModel


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    username: str | None = None
