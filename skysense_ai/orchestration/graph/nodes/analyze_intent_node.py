"""
FILE: skysense_ai/orchestration/graph/nodes/analyze_intent_node.py
PURPOSE: Node – Intent Analysis

This is the first operational node in the LangGraph.
It reads the original user message from the state, calls the
Gemini LLM to parse out whether the request is weather-related
and extracts any mentioned city/location.  It then updates
the 'intent' field in the shared graph state.
"""

import logging
from services.gemini_service import gemini_service
from orchestration.graph.state import GraphState

logger = logging.getLogger(__name__)


async def analyze_intent_node(state: GraphState) -> dict:
    """
    Node: analyze_intent
    Reads the userMessage from state and uses Gemini to determine
    if it's weather-related, and extracts any mentioned location.
    Also receives session history and fallbackLocation so Gemini can
    resolve follow-up questions (e.g. 'is it safe at 6 PM?') correctly.
    """
    logger.info("[Graph Node: analyzeIntent] Running...")
    intent = await gemini_service.analyze_intent(
        state.get("userMessage", ""),
        session_history=state.get("sessionHistory", ""),
        fallback_location=state.get("fallbackLocation"),
    )
    logger.info(f"[Graph Node: analyzeIntent] Result: {intent}")

    # Return the partial state update (merged into GraphState by LangGraph)
    return {"intent": intent}
