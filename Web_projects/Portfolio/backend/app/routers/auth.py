"""Authentication router (/api/auth).

Security:
- Registration hashes passwords with bcrypt and a unique salt.
- Login avoids revealing the exact failure reason by returning a generic message,
  which helps prevent user enumeration (CWE-204).
- JWT creates a cryptographically signed token with a limited lifetime.
"""
from fastapi import APIRouter, Depends, HTTPException, status, Response
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.database import Base
from app.dependencies import get_db, get_current_user
from app.models.user import User
from app.schemas.user import UserCreate, UserResponse
from app.schemas.token import Token
from app.core.security import hash_password, verify_password, create_access_token

router = APIRouter(prefix="/api/auth", tags=["Auth"])


@router.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Register a new user"
)
def register(user_data: UserCreate, db: Session = Depends(get_db)) -> User:
    """HTTP responses:
    - 201 Created: account created successfully.
    - 400 Bad Request: username is already taken.
    - 422 Unprocessable Entity: validation error, such as a password shorter than 8 characters.
    """
    stmt = select(User).where(User.username == user_data.username)
    existing_user = db.scalars(stmt).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="A user with this username already exists."
        )

    # Hash the password before storing it in the database.
    hashed_pwd = hash_password(user_data.password)

    new_user = User(
        username=user_data.username,
        hashed_password=hashed_pwd
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user


@router.post(
    "/login",
    response_model=Token,
    status_code=status.HTTP_200_OK,
    summary="Log in and generate a JWT and HttpOnly cookie"
)
def login(
    response: Response,
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db)
) -> Token:
    """Handle the standard OAuth2PasswordRequestForm with username and password fields.

    HTTP responses:
    - 200 OK: authentication succeeded, returns a JWT access token and sets an HttpOnly cookie.
    - 401 Unauthorized: invalid credentials.
    """
    stmt = select(User).where(User.username == form_data.username)
    user = db.scalars(stmt).first()

    # Prevent user enumeration by using the same error message for an unknown user
    # and an incorrect password.
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    # Generate a JWT with the username in the `sub` (Subject) claim.
    access_token = create_access_token(data={"sub": user.username})

    # Store the token in an HttpOnly cookie.
    # JavaScript cannot access this cookie, which helps protect it from XSS attacks,
    # while the browser preserves the session after a page refresh.
    response.set_cookie(
        key="access_token",
        value=access_token,
        httponly=True,
        samesite="lax",
        secure=False,  # Set to True in production with HTTPS.
        max_age=60 * 60 * 24  # 24 hours.
    )

    return Token(access_token=access_token, token_type="bearer")


@router.post(
    "/logout",
    status_code=status.HTTP_200_OK,
    summary="Log out and invalidate the HttpOnly cookie"
)
def logout(response: Response):
    """Remove the access_token session cookie from the browser."""
    response.delete_cookie(
        key="access_token",
        httponly=True,
        samesite="lax"
    )
    return {"message": "Logged out successfully"}


@router.get(
    "/me",
    response_model=UserResponse,
    status_code=status.HTTP_200_OK,
    summary="Get the current user's profile"
)
def get_me(current_user: User = Depends(get_current_user)) -> User:
    """Return the current user's identity from the supplied JWT.

    HTTP responses:
    - 200 OK: profile data.
    - 401 Unauthorized: no valid token.
    """
    return current_user
