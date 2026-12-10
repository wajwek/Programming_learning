"""CRUD router for links with BOLA/IDOR protection (/api/links).

Security:
- BOLA / IDOR (OWASP API Security Top 1:2023): deletion checks whether the
  object belongs to the current user (link.owner_id == current_user.id).
- Query-level data isolation: GET filters results by the foreign key
  (where owner_id == current_user.id).
"""
from fastapi import APIRouter, Depends, HTTPException, status, Response
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.dependencies import get_db, get_current_user
from app.models.user import User
from app.models.link import Link
from app.schemas.link import LinkCreate, LinkResponse

router = APIRouter(prefix="/api/links", tags=["Links"])


@router.get("", response_model=list[LinkResponse], status_code=status.HTTP_200_OK)
def get_links(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> list[Link]:
    stmt = select(Link).where(Link.owner_id == current_user.id)
    return list(db.scalars(stmt).all())


@router.post(
    "",
    response_model=LinkResponse,
    status_code=status.HTTP_201_CREATED
)
def create_link(
    link_data: LinkCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> Link:
    link = Link(
        title=link_data.title,
        url=str(link_data.url),
        owner_id=current_user.id
    )
    db.add(link)
    db.commit()
    db.refresh(link)
    return link


@router.delete("/{link_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_link(
    link_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> Response:
    link = db.get(Link, link_id)
    if link is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Link not found"
        )

    if link.owner_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have permission to access this resource (BOLA/IDOR violation)"
        )

    db.delete(link)
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
