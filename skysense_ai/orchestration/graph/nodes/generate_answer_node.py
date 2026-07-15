"""
FILE: skysense_ai/orchestration/graph/nodes/generate_answer_node.py
PURPOSE: Node – Final AI Synthesis

This is the final step in the graph.  It takes the original
user message, plus any context gathered along the way (from
weather API or RAG DB), builds a comprehensive prompt, and
asks Gemini to generate the final response for the user.
"""

import logging
from services.gemini_service import gemini_service
from orchestration.graph.state import GraphState

logger = logging.getLogger(__name__)


async def generate_answer_node(state: GraphState) -> dict:
    """
    Node: generate_answer
    Takes the combined context (weather + rag) and the original question,
    and calls Gemini to produce the final response.
    """
    logger.info("[Graph Node: generateAnswer] Synthesizing final response...")

    enriched_prompt = state.get("enrichedPrompt", "")
    if not enriched_prompt:
        # Fallback if somehow bypassed
        enriched_prompt = state.get("userMessage", "")

    final_response = await gemini_service.generate_response(enriched_prompt)

    return {"finalResponse": final_response}
