"""Pydantic schemas for Gemini structured output and articles.json feed."""

from __future__ import annotations

import hashlib
import re
from typing import Literal

from pydantic import BaseModel, Field, field_validator

CategoryType = Literal["National", "Economy", "World", "Science", "Editorial"]


def count_sentences(text: str) -> int:
    """Count sentences in Urdu/Sindhi/English text using common sentence terminators."""
    parts = [p.strip() for p in re.split(r"[.!?۔؟]+", text.strip()) if p.strip()]
    return len(parts)


class Article(BaseModel):
    """Exact schema for an article entry in data/articles.json."""

    id: str = Field(..., min_length=12, max_length=12)
    date: str = Field(..., pattern=r"^\d{4}-\d{2}-\d{2}$")
    source_name: str = Field(..., min_length=1)
    source_url: str = Field(..., min_length=1)
    category: CategoryType
    title_ur: str = Field(..., min_length=1, max_length=80)
    summary_ur: str = Field(..., min_length=1)
    body_ur: str = Field(..., min_length=1)
    title_sd: str = Field(..., min_length=1, max_length=80)
    summary_sd: str = Field(..., min_length=1)
    body_sd: str = Field(..., min_length=1)
    title_en: str = Field(default="")
    summary_en: str = Field(default="")
    body_en: str = Field(default="")

    @field_validator("summary_ur", "summary_sd")
    @classmethod
    def check_two_sentences(cls, v: str) -> str:
        """Ensure summary has exactly 2 sentences."""
        if count_sentences(v) != 2:
            raise ValueError(f"Summary must have exactly 2 sentences, got {count_sentences(v)}")
        return v.strip()


class Feed(BaseModel):
    """Exact schema for data/articles.json."""

    last_updated: str = Field(..., min_length=1)
    articles: list[Article] = Field(default_factory=list)


class GeminiStory(BaseModel):
    """Structured story returned by Gemini before ID/source resolution."""

    english_working_title: str = Field(..., min_length=1)
    date: str | None = Field(default=None, description="YYYY-MM-DD if printed in PDF, else null")
    article_url: str | None = Field(default=None, description="Specific article URL if printed in PDF, else null")
    category: CategoryType
    title_ur: str = Field(..., min_length=1, max_length=80)
    summary_ur: str = Field(..., min_length=1)
    body_ur: str = Field(..., min_length=1)
    title_sd: str = Field(..., min_length=1, max_length=80)
    summary_sd: str = Field(..., min_length=1)
    body_sd: str = Field(..., min_length=1)
    title_en: str = Field(default="")
    summary_en: str = Field(default="")
    body_en: str = Field(default="")


class DigestResponse(BaseModel):
    """Top-level structured response from Gemini."""

    stories: list[GeminiStory] = Field(..., min_length=1, max_length=12)


def make_article_id(source_name: str, date: str, english_working_title: str) -> str:
    """Compute first 12 hex characters of sha256(source_name + date + english_working_title)."""
    payload = f"{source_name}{date}{english_working_title}".encode("utf-8")
    return hashlib.sha256(payload).hexdigest()[:12]
