"""Merge and atomically publish articles.json and processed_files.json."""

from __future__ import annotations

import json
import os
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from pipeline.config import ARTICLES_FILE, PROCESSED_FILES_PATH
from pipeline.schemas import Article, Feed

MAX_FEED_ARTICLES = 200


def atomic_write_json(path: Path, data: Any) -> None:
    """Write JSON with ensure_ascii=False, indent=2, atomically via temp file + os.replace."""
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(dir=str(path.parent), prefix=f".{path.name}.", suffix=".tmp")
    tmp_path = Path(tmp_name)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
            f.write("\n")
        os.replace(tmp_path, path)
    except Exception:
        if tmp_path.exists():
            tmp_path.unlink()
        raise


def merge_and_publish(
    new_articles: list[Article],
    articles_path: Path = ARTICLES_FILE,
    max_articles: int = MAX_FEED_ARTICLES,
) -> Feed:
    """Prepend new articles, dedupe by id, keep newest max_articles, and write atomically."""
    existing_articles: list[Article] = []
    if articles_path.exists():
        with articles_path.open("r", encoding="utf-8") as f:
            raw = json.load(f)
            existing_feed = Feed.model_validate(raw)
            existing_articles = existing_feed.articles

    seen_ids: set[str] = set()
    merged: list[Article] = []
    for article in [*new_articles, *existing_articles]:
        if article.id in seen_ids:
            continue
        seen_ids.add(article.id)
        merged.append(article)
        if len(merged) >= max_articles:
            break

    now_utc = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    feed = Feed(last_updated=now_utc, articles=merged)
    atomic_write_json(articles_path, feed.model_dump())
    return feed


def save_processed_files(
    processed: dict[str, dict[str, str]],
    path: Path = PROCESSED_FILES_PATH,
) -> None:
    """Atomically persist processed_files.json."""
    atomic_write_json(path, processed)
