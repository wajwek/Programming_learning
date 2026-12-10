"""SQLAlchemy database model representing a user.

Security:
- Store only `hashed_password`, never the plaintext password.
- A unique index on `username` prevents duplicate identities.
"""
from typing import TYPE_CHECKING
from sqlalchemy import Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.database import Base

if TYPE_CHECKING:
    from app.models.link import Link


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True, nullable=False)
    hashed_password: Mapped[str] = mapped_column(String(255), nullable=False)

    # One-to-many relationship: each user owns a list of private links.
    links: Mapped[list["Link"]] = relationship(
        "Link",
        back_populates="owner",
        cascade="all, delete-orphan"
    )
