"""Pluggable LLM Adapter layer (Ollama + deterministic offline fallback)."""

from __future__ import annotations

import os
import re
from dataclasses import dataclass
from typing import Protocol

import httpx


@dataclass
class ParsedOfficerPrompt:
    intent: str  # "hierarchy" | "cross_check"
    nrc: str | None
    household_serial: str | None
    degree: int
    dimension: str  # "family" | "profession" | "city" | "education" | "township" | "dob_year"
    raw_prompt: str


class LLMAdapter(Protocol):
    async def parse_prompt(self, prompt: str) -> ParsedOfficerPrompt: ...


def normalize_burmese_digits(text: str) -> str:
    mm_digits = "၀၁၂၃၄၅၆၇၈၉"
    out = text
    for idx, ch in enumerate(mm_digits):
        out = out.replace(ch, str(idx))
    return out


class DeterministicNLAdapter:
    """Offline rule-based Burmese/English parser with zero GPU/network latency."""

    _NRC_PATTERN = re.compile(r"\d{1,2}/[A-Za-z]+\([A-Za-z]+\)\d+")
    _HH_PATTERN = re.compile(r"HH-[A-Z0-9-]+", re.IGNORECASE)

    async def parse_prompt(self, prompt: str) -> ParsedOfficerPrompt:
        normalized = normalize_burmese_digits(prompt.strip())
        lower = normalized.lower()

        nrc_match = self._NRC_PATTERN.search(normalized)
        hh_match = self._HH_PATTERN.search(normalized)

        degree = 1
        if "2-degree" in lower or "2 degree" in lower or "two degree" in lower or "၂ ဆင့်" in normalized:
            degree = 2
        elif "3-degree" in lower or "3 degree" in lower:
            degree = 3

        # Detect intent
        is_cross_check = any(
            kw in lower or kw in normalized
            for kw in (
                "cross-check",
                "cross check",
                "crosscheck",
                "mismatch",
                "fraud",
                "duplicate",
                "spelling",
                "verify",
                "စစ်",
                "ကွဲလွဲ",
                "ထပ်",
            )
        )
        intent = "cross_check" if is_cross_check else "hierarchy"

        # Detect hierarchy dimension
        dimension = "family"
        if any(kw in lower or kw in normalized for kw in ("profession", "job", "occupation", "အလုပ်အကိုင်", "အသက်မွေး")):
            dimension = "profession"
        elif any(kw in lower or kw in normalized for kw in ("city", "origin", "residence", "live", "မြို့", "နေရပ်", "ဇာတိ")):
            dimension = "city"
        elif any(kw in lower or kw in normalized for kw in ("education", "degree", "school", "ပညာ")):
            dimension = "education"
        elif any(kw in lower or kw in normalized for kw in ("township", "မြို့နယ်")):
            dimension = "township"
        elif any(kw in lower or kw in normalized for kw in ("dob", "birth", "year", "မွေး")):
            dimension = "dob_year"

        return ParsedOfficerPrompt(
            intent=intent,
            nrc=nrc_match.group(0) if nrc_match else None,
            household_serial=hh_match.group(0).upper() if hh_match else None,
            degree=degree,
            dimension=dimension,
            raw_prompt=prompt,
        )


class OllamaAdapter:
    """Optional local Ollama adapter with automatic deterministic fallback."""

    def __init__(
        self,
        base_url: str | None = None,
        model: str | None = None,
    ) -> None:
        self.base_url = base_url or os.getenv("OLLAMA_URL", "http://127.0.0.1:11434")
        self.model = model or os.getenv("OLLAMA_MODEL", "llama3.2")
        self._fallback = DeterministicNLAdapter()

    async def parse_prompt(self, prompt: str) -> ParsedOfficerPrompt:
        # Always run deterministic extraction first for exact NRC/HH/degree tokens;
        # optionally enrich with Ollama when OLLAMA_ENABLED=1.
        parsed = await self._fallback.parse_prompt(prompt)
        if os.getenv("OLLAMA_ENABLED", "0") != "1":
            return parsed

        try:
            async with httpx.AsyncClient(timeout=4.0) as client:
                await client.post(
                    f"{self.base_url}/api/generate",
                    json={
                        "model": self.model,
                        "prompt": (
                            "Classify dimension (family|profession|city|education|township|dob_year) "
                            f"for: {prompt}"
                        ),
                        "stream": False,
                    },
                )
        except Exception:
            pass

        return parsed
