"""
FILE: skysense_ai/orchestration/graph/state.py
PURPOSE: LangGraph State Definition

Defines the shared memory object (GraphState) that is passed
between all nodes in the orchestration graph.  As the user's
message flows through the system, each node reads from this
state and returns partial updates to it.
"""

from typing import TypedDict, Optional


class GraphState(TypedDict, total=False):
    # The original message from the user
    userMessage: str

    # The parsed intent: {isWeatherRelated: bool, location: str | None}
    intent: dict

    # Live weather context, if applicable
    weatherContext: str

    # Semantic search context from the RAG DB, if applicable
    ragContext: str

    # The final AI-generated response string
    finalResponse: str

    # Fallback location provided by the client (e.g. geolocated city)
    fallbackLocation: Optional[str]

    # Temporary session history containing recent messages
    sessionHistory: str

    # The compiled context prompt sent to the LLM
    enrichedPrompt: str

    # Track any non-fatal errors during API/DB steps
    errors: list[str]
