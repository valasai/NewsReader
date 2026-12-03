"""Configuration loader for the news-digest pipeline."""

from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import Literal

import yaml
from dotenv import load_dotenv

ROOT_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT_DIR / "data"
ARTICLES_FILE = DATA_DIR / "articles.json"
PROCESSED_FILES_PATH = DATA_DIR / "processed_files.json"
SOURCES_FILE = Path(__file__).resolve().parent / "sources.yaml"


@dataclass(frozen=True)
class SourceConfig:
    """Allowed publication metadata from sources.yaml."""

    name: str
    filename_prefix: str
    homepage_url: str
    contact_email: str
    rights: Literal["licensed", "own_content", "public_domain"]


@dataclass(frozen=True)
class PipelineConfig:
    """Runtime configuration loaded from environment variables."""

    google_drive_folder_id: str
    google_service_account_json: str | None
    google_api_key: str | None
    gemini_api_key: str
    gemini_model: str


def load_config() -> PipelineConfig:
    """Load environment variables from .env (if present) and return PipelineConfig."""
    load_dotenv(ROOT_DIR / ".env")
    return PipelineConfig(
        google_drive_folder_id=os.environ.get("GOOGLE_DRIVE_FOLDER_ID", "").strip(),
        google_service_account_json=os.environ.get("GOOGLE_SERVICE_ACCOUNT_JSON", "").strip() or None,
        google_api_key=os.environ.get("GOOGLE_API_KEY", "").strip() or None,
        gemini_api_key=os.environ.get("GEMINI_API_KEY", "").strip(),
        gemini_model=os.environ.get("GEMINI_MODEL", "gemini-2.5-flash").strip() or "gemini-2.5-flash",
    )


def load_sources(path: Path = SOURCES_FILE) -> list[SourceConfig]:
    """Load allowed publication sources from YAML."""
    with path.open("r", encoding="utf-8") as f:
        raw = yaml.safe_load(f) or {}
    return [SourceConfig(**item) for item in raw.get("sources", [])]


def match_source(filename: str, sources: list[SourceConfig]) -> SourceConfig | None:
    """Match a PDF filename to an allowed source by prefix (case-insensitive)."""
    lower_name = filename.lower()
    for src in sources:
        if lower_name.startswith(src.filename_prefix.lower()):
            return src
    return None
