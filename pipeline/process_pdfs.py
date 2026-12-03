"""Process newspaper PDFs with Gemini Files API and structured Pydantic output."""

from __future__ import annotations

import logging
import re
from pathlib import Path
from typing import Any

from google import genai
from google.genai import types
from pydantic import ValidationError
from pypdf import PdfReader, PdfWriter

from pipeline.config import SourceConfig
from pipeline.schemas import Article, DigestResponse, make_article_id

logger = logging.getLogger(__name__)

MAX_PDF_BYTES = 50 * 1024 * 1024  # 50 MB
MAX_PDF_PAGES = 1000

DIGEST_PROMPT = """You are a bilingual news editor producing original Urdu and Sindhi news digests from a newspaper PDF.
Rules:
1. Extract 5 to 8 key stories from the PDF.
2. Output original summary and analysis with attribution. Never copy sentences verbatim from the source, and never include any quote longer than one sentence.
3. For each story provide:
   - english_working_title: short English title for ID generation.
   - date: publication date printed in the PDF as YYYY-MM-DD, or null if not found.
   - article_url: specific article URL if printed in the PDF, else null.
   - category: exactly one of National, Economy, World, Science, Editorial.
   - title_ur: Urdu headline, 80 characters or fewer.
   - summary_ur: exactly 2 sentences in Urdu.
   - body_ur: 3 to 5 short paragraphs in Urdu, maximum ~250 words. Plain everyday Urdu vocabulary; avoid English loanwords where a common Urdu word exists.
   - title_sd: Sindhi headline, 80 characters or fewer.
   - summary_sd: exactly 2 sentences in Sindhi.
   - body_sd: 3 to 5 short paragraphs in Sindhi, maximum ~250 words. Arabic script using proper Sindhi letters (ٻ ڄ ڃ ڇ ڊ ڏ ڙ ڪ ڳ ڱ ڻ ڦ) and plain everyday vocabulary.
"""


def split_pdf_if_needed(pdf_path: Path, work_dir: Path) -> list[Path]:
    """Split PDF into parts if it exceeds 50 MB or 1,000 pages."""
    reader = PdfReader(str(pdf_path))
    total_pages = len(reader.pages)
    file_size = pdf_path.stat().st_size

    if file_size <= MAX_PDF_BYTES and total_pages <= MAX_PDF_PAGES:
        return [pdf_path]

    # Estimate safe pages per chunk based on both page limit and size limit
    size_parts = max(1, (file_size // (40 * 1024 * 1024)) + 1)
    pages_per_chunk = min(MAX_PDF_PAGES, max(1, total_pages // size_parts))

    parts: list[Path] = []
    for idx, start in enumerate(range(0, total_pages, pages_per_chunk), start=1):
        writer = PdfWriter()
        for page_num in range(start, min(start + pages_per_chunk, total_pages)):
            writer.add_page(reader.pages[page_num])
        part_path = work_dir / f"{pdf_path.stem}_part{idx}.pdf"
        with part_path.open("wb") as f:
            writer.write(f)
        parts.append(part_path)
    logger.info("Split %s (%d pages, %d bytes) into %d parts", pdf_path.name, total_pages, file_size, len(parts))
    return parts


def _normalize_date(printed_date: str | None, modified_time: str) -> str:
    """Return YYYY-MM-DD from printed_date if valid, else from modified_time."""
    if printed_date and re.match(r"^\d{4}-\d{2}-\d{2}$", printed_date.strip()):
        return printed_date.strip()
    if modified_time and len(modified_time) >= 10:
        return modified_time[:10]
    return "1970-01-01"


def _call_gemini_for_part(client: Any, model: str, pdf_part: Path) -> DigestResponse:
    """Upload PDF part to Gemini Files API and request structured DigestResponse."""
    uploaded = client.files.upload(file=str(pdf_part))
    try:
        response = client.models.generate_content(
            model=model,
            contents=[uploaded, DIGEST_PROMPT],
            config=types.GenerateContentConfig(
                response_mime_type="application/json",
                response_schema=DigestResponse,
            ),
        )
        return DigestResponse.model_validate_json(response.text)
    finally:
        try:
            client.files.delete(name=uploaded.name)
        except Exception:
            pass


def process_pdf(
    pdf_path: Path,
    source: SourceConfig,
    modified_time: str,
    gemini_api_key: str,
    model: str = "gemini-2.5-flash",
    client: Any | None = None,
    work_dir: Path | None = None,
) -> list[Article] | None:
    """Process a PDF into validated Article objects. Retries once on failure, else returns None."""
    genai_client = client or genai.Client(api_key=gemini_api_key)
    chunk_dir = work_dir or pdf_path.parent
    parts = split_pdf_if_needed(pdf_path, chunk_dir)
    articles: list[Article] = []

    for part in parts:
        digest: DigestResponse | None = None
        for attempt in range(2):
            try:
                digest = _call_gemini_for_part(genai_client, model, part)
                break
            except (ValidationError, ValueError, Exception) as exc:
                logger.warning("Attempt %d failed for %s: %s", attempt + 1, part.name, exc)
        if digest is None:
            logger.error("Skipping %s after 2 failed Gemini attempts.", pdf_path.name)
            return None

        for story in digest.stories:
            article_date = _normalize_date(story.date, modified_time)
            article_id = make_article_id(source.name, article_date, story.english_working_title)
            article_url = story.article_url or source.homepage_url
            try:
                articles.append(
                    Article(
                        id=article_id,
                        date=article_date,
                        source_name=source.name,
                        source_url=article_url,
                        category=story.category,
                        title_ur=story.title_ur[:80],
                        summary_ur=story.summary_ur,
                        body_ur=story.body_ur,
                        title_sd=story.title_sd[:80],
                        summary_sd=story.summary_sd,
                        body_sd=story.body_sd,
                    )
                )
            except ValidationError as exc:
                logger.warning("Skipping invalid story in %s: %s", pdf_path.name, exc)

    return articles if articles else None
