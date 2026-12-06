"""Supabase Storage access with the secret key. Buckets are private; clients only get signed URLs."""

import uuid

import httpx
from fastapi import HTTPException, UploadFile, status

from .config import get_settings

IMAGE_TYPES = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}
AUDIO_TYPES = {
    "audio/mp4": "m4a", "audio/m4a": "m4a", "audio/aac": "aac", "audio/mpeg": "mp3",
    "audio/wav": "wav", "audio/webm": "webm", "audio/ogg": "ogg",
}


def _headers(content_type: str | None = None) -> dict:
    key = get_settings().supabase_secret_key
    h = {"apikey": key, "Authorization": f"Bearer {key}"}
    if content_type:
        h["Content-Type"] = content_type
    return h


def _base() -> str:
    return f"{get_settings().supabase_url.rstrip('/')}/storage/v1"


def upload(bucket: str, folder: str, file: UploadFile, allowed: dict[str, str]) -> str:
    content_type = (file.content_type or "").lower()
    if content_type not in allowed:
        raise HTTPException(status.HTTP_415_UNSUPPORTED_MEDIA_TYPE, f"File type {content_type or 'unknown'} not allowed")

    data = file.file.read()
    limit = get_settings().max_upload_mb * 1024 * 1024
    if len(data) > limit:
        raise HTTPException(status.HTTP_413_CONTENT_TOO_LARGE, f"File larger than {get_settings().max_upload_mb} MB")
    if not data:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "Empty file")

    path = f"{folder}/{uuid.uuid4().hex}.{allowed[content_type]}"
    r = httpx.post(f"{_base()}/object/{bucket}/{path}", content=data, headers=_headers(content_type), timeout=60)
    if r.status_code >= 300:
        raise HTTPException(status.HTTP_502_BAD_GATEWAY, "Could not store file")
    return path


def signed_urls(bucket: str, paths: list[str]) -> dict[str, str]:
    """Map each storage path to a temporary download URL."""
    paths = [p for p in paths if p]
    if not paths:
        return {}
    settings = get_settings()
    r = httpx.post(
        f"{_base()}/object/sign/{bucket}",
        json={"expiresIn": settings.signed_url_seconds, "paths": paths},
        headers=_headers("application/json"),
        timeout=20,
    )
    if r.status_code >= 300:
        return {}
    out = {}
    for item in r.json():
        if item.get("signedURL"):
            out[item["path"]] = f"{_base()}{item['signedURL']}"
    return out


def delete(bucket: str, paths: list[str]) -> None:
    if not paths:
        return
    httpx.request(
        "DELETE", f"{_base()}/object/{bucket}", json={"prefixes": paths}, headers=_headers("application/json"), timeout=20
    )
