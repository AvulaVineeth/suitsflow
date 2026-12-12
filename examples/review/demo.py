"""Run the production review graph with synthetic text and scripted model replies."""

import asyncio
import hashlib
import json
from datetime import UTC, datetime
from pathlib import Path
from uuid import UUID

from suitsflow.agents.review import InvalidReview, run_review
from suitsflow.schemas.extraction import SavedExtractionResponse

NOTICE = "Either party may stop renewal by giving 30 days' written notice."


class ScriptedModel:
    def __init__(self, quote: str) -> None:
        self.quote = quote

    async def analyze(self, *, instructions: str, document_text: str) -> str:
        start = document_text.index(NOTICE)
        return json.dumps(
            {
                "findings": [
                    {
                        "category": "renewal",
                        "severity": "medium",
                        "description": "Calendar the notice deadline to avoid automatic renewal.",
                        "evidence": self.quote,
                        "start": start,
                        "end": start + len(NOTICE),
                        "confidence": 0.9,
                    }
                ]
            }
        )


async def main() -> None:
    source_path = Path(__file__).with_name("sample-contract.txt")
    contract_bytes = source_path.read_bytes()
    text = contract_bytes.decode("utf-8")
    source = SavedExtractionResponse(
        id=UUID(int=1),
        document_id=UUID(int=2),
        version_id=UUID(int=3),
        version_number=1,
        source_checksum=hashlib.sha256(contract_bytes).hexdigest(),
        text_checksum=hashlib.sha256(text.encode("utf-8")).hexdigest(),
        extractor="plain-text-v1",
        text=text,
        character_count=len(text),
        created_at=datetime(2026, 1, 1, tzinfo=UTC),
    )

    async def load_source() -> SavedExtractionResponse:
        return source

    async def authorize_sample() -> None:
        """The fixture is public. The application supplies real access checks."""

    print("SuitsFlow LangGraph demo | synthetic contract | scripted model")
    result = await run_review(
        load_source=load_source, reauthorize=authorize_sample, model=ScriptedModel(NOTICE)
    )
    finding = result.findings[0]
    print(f"ACCEPTED | {finding.description}")
    print(f"  Evidence [{finding.start}:{finding.end}]: {finding.evidence}")
    print(f"  Human review required: {result.requires_human_review}")

    altered_quote = NOTICE.replace("30 days", "90 days")
    try:
        await run_review(
            load_source=load_source,
            reauthorize=authorize_sample,
            model=ScriptedModel(altered_quote),
        )
    except InvalidReview:
        print(f"REJECTED | {altered_quote}")
        print("  The quote differs from the source at the supplied offsets.")
    else:
        raise AssertionError("The graph accepted an altered citation.")


if __name__ == "__main__":
    asyncio.run(main())
