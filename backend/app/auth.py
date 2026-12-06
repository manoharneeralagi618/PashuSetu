from dataclasses import dataclass
from uuid import UUID

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from psycopg import Connection

from .config import get_settings
from .db import get_db

_bearer = HTTPBearer(auto_error=False)
_jwks_client: jwt.PyJWKClient | None = None


def _jwks() -> jwt.PyJWKClient:
    global _jwks_client
    if _jwks_client is None:
        _jwks_client = jwt.PyJWKClient(get_settings().jwks_url, cache_keys=True, lifespan=3600)
    return _jwks_client


@dataclass
class CurrentUser:
    id: UUID
    role: str
    full_name: str
    language: str


def _unauthorized(detail: str) -> HTTPException:
    return HTTPException(status.HTTP_401_UNAUTHORIZED, detail, headers={"WWW-Authenticate": "Bearer"})


def decode_token(token: str) -> dict:
    settings = get_settings()
    try:
        key = _jwks().get_signing_key_from_jwt(token).key
        return jwt.decode(
            token,
            key,
            algorithms=["ES256", "RS256"],
            audience="authenticated",
            issuer=settings.auth_issuer,
        )
    except jwt.ExpiredSignatureError:
        raise _unauthorized("Session expired, please log in again")
    except (jwt.InvalidTokenError, jwt.PyJWKClientError):
        raise _unauthorized("Invalid login token")


def get_current_user(
    creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: Connection = Depends(get_db),
) -> CurrentUser:
    if creds is None:
        raise _unauthorized("Login required")
    claims = decode_token(creds.credentials)
    row = db.execute(
        "select id, role, full_name, language from profiles where id = %s", (claims["sub"],)
    ).fetchone()
    if row is None:
        raise _unauthorized("Profile not found")
    return CurrentUser(id=row["id"], role=row["role"], full_name=row["full_name"], language=row["language"])


def require_roles(*roles: str):
    allowed = set(roles) | {"admin"}

    def checker(user: CurrentUser = Depends(get_current_user)) -> CurrentUser:
        if user.role not in allowed:
            raise HTTPException(status.HTTP_403_FORBIDDEN, "You do not have access to this action")
        return user

    return checker
