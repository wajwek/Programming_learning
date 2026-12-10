"""Pydantic schemas for users.

Security:
- Input validation requires a minimum password length of 8 characters and a minimum
  username length of 3 characters.
- To prevent data exposure (CWE-200), `UserResponse` intentionally excludes
  `hashed_password`. Password hashes must never leave the backend.
"""
from pydantic import BaseModel, ConfigDict, Field


class UserCreate(BaseModel):
    username: str = Field(
        ...,
        min_length=3,
        max_length=50,
        description="Username (minimum 3 characters)"
    )
    password: str = Field(
        ...,
        min_length=8,
        max_length=100,
        description="User password (minimum 8 characters)"
    )


class UserResponse(BaseModel):
    id: int
    username: str

    model_config = ConfigDict(from_attributes=True)
