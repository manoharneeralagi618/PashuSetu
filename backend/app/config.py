from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

ENV_FILE = Path(__file__).resolve().parent.parent / ".env"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=ENV_FILE, extra="ignore")

    supabase_url: str
    supabase_publishable_key: str
    supabase_secret_key: str
    database_url: str

    cors_origins: str = "http://localhost:3000"
    signed_url_seconds: int = 3600
    max_upload_mb: int = 10

    # Surveillance defaults
    nearby_radius_m: int = 5000
    nearby_days: int = 14

    # Speech-to-text model for voice reports (faster-whisper size: tiny, base, small, medium). Empty turns it off.
    whisper_model: str = "small"

    @property
    def auth_issuer(self) -> str:
        return f"{self.supabase_url.rstrip('/')}/auth/v1"

    @property
    def jwks_url(self) -> str:
        return f"{self.auth_issuer}/.well-known/jwks.json"


@lru_cache
def get_settings() -> Settings:
    return Settings()
