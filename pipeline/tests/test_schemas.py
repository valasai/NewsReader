"""Tests for Pydantic feed schemas."""

import json
from pathlib import Path

import pytest
from pydantic import ValidationError

from pipeline.schemas import Article, Feed

FIXTURE_PATH = Path(__file__).parent / "fixtures" / "sample_articles.json"


def test_schema_accepts_valid_fixture():
    raw = json.loads(FIXTURE_PATH.read_text(encoding="utf-8"))
    feed = Feed.model_validate(raw)
    assert len(feed.articles) == 1
    assert feed.articles[0].category == "National"


def test_schema_rejects_bad_category():
    raw = json.loads(FIXTURE_PATH.read_text(encoding="utf-8"))
    bad = dict(raw["articles"][0])
    bad["category"] = "Sports"
    with pytest.raises(ValidationError):
        Article.model_validate(bad)


def test_schema_rejects_missing_field():
    raw = json.loads(FIXTURE_PATH.read_text(encoding="utf-8"))
    bad = dict(raw["articles"][0])
    del bad["title_sd"]
    with pytest.raises(ValidationError):
        Article.model_validate(bad)
