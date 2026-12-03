"""Google Drive API v3 client for listing and downloading unprocessed PDFs."""

from __future__ import annotations

import io
import json
import logging
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.http import MediaIoBaseDownload

from pipeline.config import PROCESSED_FILES_PATH, PipelineConfig, SourceConfig, match_source

logger = logging.getLogger(__name__)
DRIVE_SCOPES = ["https://www.googleapis.com/auth/drive.readonly"]


@dataclass(frozen=True)
class DriveFile:
    """Metadata for a matched PDF file in Google Drive."""

    file_id: str
    name: str
    modified_time: str
    source: SourceConfig


def build_drive_service(config: PipelineConfig) -> Any:
    """Build Google Drive v3 service using Service Account JSON first, then API key."""
    if config.google_service_account_json:
        info = json.loads(config.google_service_account_json)
        creds = service_account.Credentials.from_service_account_info(info, scopes=DRIVE_SCOPES)
        return build("drive", "v3", credentials=creds, cache_discovery=False)
    if config.google_api_key:
        return build("drive", "v3", developerKey=config.google_api_key, cache_discovery=False)
    raise ValueError("Set GOOGLE_SERVICE_ACCOUNT_JSON or GOOGLE_API_KEY to access Google Drive.")


def load_processed_files(path: Path = PROCESSED_FILES_PATH) -> dict[str, dict[str, str]]:
    """Load processed_files.json state."""
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def list_pending_pdfs(
    service: Any,
    folder_id: str,
    sources: list[SourceConfig],
    processed: dict[str, dict[str, str]],
) -> list[DriveFile]:
    """List unprocessed PDFs in Drive folder that match an allowed source prefix."""
    query = f"'{folder_id}' in parents and mimeType='application/pdf' and trashed=false"
    pending: list[DriveFile] = []
    page_token: str | None = None

    while True:
        resp = (
            service.files()
            .list(
                q=query,
                fields="nextPageToken, files(id, name, modifiedTime)",
                pageSize=100,
                pageToken=page_token,
            )
            .execute()
        )
        for item in resp.get("files", []):
            file_id = item["id"]
            name = item["name"]
            if file_id in processed:
                logger.info("Skipping already processed file: %s (%s)", name, file_id)
                continue
            source = match_source(name, sources)
            if source is None:
                logger.warning("Skipping unlisted source PDF (not marked processed): %s", name)
                continue
            pending.append(
                DriveFile(
                    file_id=file_id,
                    name=name,
                    modified_time=item.get("modifiedTime", ""),
                    source=source,
                )
            )
        page_token = resp.get("nextPageToken")
        if not page_token:
            break

    return pending


def download_pdf(service: Any, file_id: str, dest_path: Path) -> Path:
    """Download a PDF file from Google Drive to dest_path."""
    request = service.files().get_media(fileId=file_id)
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    with io.FileIO(dest_path, "wb") as fh:
        downloader = MediaIoBaseDownload(fh, request)
        done = False
        while not done:
            _, done = downloader.next_chunk()
    return dest_path
