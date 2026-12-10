"""Pydantic v2 validation schemas for links."""
from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field, HttpUrl


class LinkCreate(BaseModel):
    """Input schema for creating a link."""
    title: str = Field(
        ...,
        min_length=3,
        max_length=100,
        description="Link name"
    )
    url: HttpUrl = Field(
        ...,
        description="Valid URI using only the http or https schemes"
    )


class LinkResponse(BaseModel):
    """Output schema for a link."""
    id: int
    title: str
    url: HttpUrl
    created_at: datetime
    owner_id: int

    model_config = ConfigDict(from_attributes=True)
