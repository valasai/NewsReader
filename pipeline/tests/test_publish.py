"""Tests for merge_and_publish."""

import json
from pathlib import Path

from pipeline.publish import merge_and_publish
from pipeline.schemas import Article

FIXTURE_PATH = Path(__file__).parent / "fixtures" / "sample_articles.json"


def _make_article(idx: int) -> Article:
    raw = json.loads(FIXTURE_PATH.read_text(encoding="utf-8"))["articles"][0]
    raw["id"] = f"{idx:012x}"
    raw["title_ur"] = f"خبر نمبر {idx}"
    return Article.model_validate(raw)


def test_merge_keeps_200_dedupes_newest_first(tmp_path: Path):
    articles_file = tmp_path / "articles.json"
    initial = [_make_article(i) for i in range(150)]
    merge_and_publish(initial, articles_path=articles_file)

    # Prepend 60 new articles, 10 of which overlap by id
    incoming = [_make_article(i) for i in range(140, 200)]
    feed = merge_and_publish(incoming, articles_path=articles_file)

    assert len(feed.articles) == 200
    assert feed.articles[0].id == f"{140:012x}"
    ids = [a.id for a in feed.articles]
    assert len(ids) == len(set(ids))
