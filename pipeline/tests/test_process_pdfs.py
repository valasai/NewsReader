"""Tests for process_pdfs with mocked Gemini client."""

import json
from pathlib import Path
from unittest.mock import MagicMock

from pypdf import PdfWriter

from pipeline.config import SourceConfig
from pipeline.process_pdfs import process_pdf


def _create_dummy_pdf(path: Path) -> None:
    writer = PdfWriter()
    writer.add_blank_page(width=200, height=200)
    with path.open("wb") as f:
        writer.write(f)


def test_process_pdf_with_mocked_gemini(tmp_path: Path):
    pdf_path = tmp_path / "dawn_20261203.pdf"
    _create_dummy_pdf(pdf_path)

    source = SourceConfig(
        name="Daily Dawn",
        filename_prefix="dawn_",
        homepage_url="https://www.dawn.com",
        contact_email="editor@dawn.com",
        rights="licensed",
    )

    mock_response = MagicMock()
    mock_response.text = json.dumps(
        {
            "stories": [
                {
                    "english_working_title": "Economy grows",
                    "date": "2026-12-03",
                    "article_url": None,
                    "category": "Economy",
                    "title_ur": "معیشت میں بہتری",
                    "summary_ur": "پہلا جملہ۔ دوسرا جملہ۔",
                    "body_ur": "پہلا پیراگراف۔\n\nدوسرا پیراگراف۔",
                    "title_sd": "معيشت ۾ بهتري",
                    "summary_sd": "پهريون جملو. ٻيو جملو.",
                    "body_sd": "پهريون پيراگراف.\n\nٻيو پيراگراف.",
                }
            ]
        }
    )

    mock_client = MagicMock()
    mock_uploaded = MagicMock()
    mock_uploaded.name = "files/abc"
    mock_client.files.upload.return_value = mock_uploaded
    mock_client.models.generate_content.return_value = mock_response

    articles = process_pdf(
        pdf_path=pdf_path,
        source=source,
        modified_time="2026-12-03T05:00:00Z",
        gemini_api_key="test-key",
        client=mock_client,
        work_dir=tmp_path,
    )

    assert articles is not None
    assert len(articles) == 1
    assert articles[0].source_url == "https://www.dawn.com"
    assert len(articles[0].id) == 12
