"""Tests for Google Drive listing, processed-file skip, and unlisted-source skip."""

from unittest.mock import MagicMock

from pipeline.config import SourceConfig
from pipeline.fetch_drive import list_pending_pdfs


def test_processed_and_unlisted_source_skipped():
    sources = [
        SourceConfig(
            name="Daily Dawn",
            filename_prefix="dawn_",
            homepage_url="https://www.dawn.com",
            contact_email="editor@dawn.com",
            rights="licensed",
        )
    ]
    processed = {
        "file_already_done": {
            "name": "dawn_old.pdf",
            "modifiedTime": "2026-12-01T00:00:00Z",
            "processed_at": "2026-12-01T01:00:00Z",
        }
    }

    mock_service = MagicMock()
    mock_service.files.return_value.list.return_value.execute.return_value = {
        "files": [
            {"id": "file_already_done", "name": "dawn_old.pdf", "modifiedTime": "2026-12-01T00:00:00Z"},
            {"id": "file_unlisted", "name": "unknown_paper.pdf", "modifiedTime": "2026-12-03T00:00:00Z"},
            {"id": "file_valid", "name": "dawn_20261203.pdf", "modifiedTime": "2026-12-03T05:00:00Z"},
        ]
    }

    pending = list_pending_pdfs(mock_service, "folder_123", sources, processed)
    assert len(pending) == 1
    assert pending[0].file_id == "file_valid"
    assert pending[0].source.name == "Daily Dawn"
