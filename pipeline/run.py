"""Main entrypoint for the Urdu/Sindhi news-digest pipeline."""

from __future__ import annotations

import logging
import tempfile
from datetime import datetime, timezone
from pathlib import Path

from pipeline.config import load_config, load_sources
from pipeline.fetch_drive import build_drive_service, download_pdf, list_pending_pdfs, load_processed_files
from pipeline.process_pdfs import process_pdf
from pipeline.publish import merge_and_publish, save_processed_files
from pipeline.schemas import Article

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s")
logger = logging.getLogger(__name__)


def main() -> None:
    """Run Drive -> Gemini -> Merge -> Publish pipeline."""
    config = load_config()
    if not config.google_drive_folder_id:
        raise ValueError("GOOGLE_DRIVE_FOLDER_ID is required.")
    if not config.gemini_api_key:
        raise ValueError("GEMINI_API_KEY is required.")

    sources = load_sources()
    processed = load_processed_files()
    service = build_drive_service(config)
    pending = list_pending_pdfs(service, config.google_drive_folder_id, sources, processed)

    if not pending:
        logger.info("No new matching PDFs found in Drive folder.")
        return

    all_new_articles: list[Article] = []
    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp_path = Path(tmp_dir)
        for drive_file in pending:
            logger.info("Downloading %s (%s)...", drive_file.name, drive_file.file_id)
            local_pdf = download_pdf(service, drive_file.file_id, tmp_path / drive_file.name)
            articles = process_pdf(
                pdf_path=local_pdf,
                source=drive_file.source,
                modified_time=drive_file.modified_time,
                gemini_api_key=config.gemini_api_key,
                model=config.gemini_model,
                work_dir=tmp_path,
            )
            if articles is None:
                logger.warning("Skipping %s; not marking as processed.", drive_file.name)
                continue

            all_new_articles.extend(articles)
            processed[drive_file.file_id] = {
                "name": drive_file.name,
                "modifiedTime": drive_file.modified_time,
                "processed_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            }

    if all_new_articles:
        feed = merge_and_publish(all_new_articles)
        save_processed_files(processed)
        logger.info("Published %d new articles (total in feed: %d).", len(all_new_articles), len(feed.articles))
    else:
        logger.info("No articles produced from pending PDFs.")


if __name__ == "__main__":
    main()
