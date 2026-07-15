"""
FILE: skysense_ai/orchestration/graph/nodes/build_context_node.py
PURPOSE: Node - Context Builder

This node takes the outputs from the data retrieval nodes (Weather API, RAG),
as well as any session history or accumulated errors, and compiles them into
a single, clean string prompt ready for the LLM.
"""

import logging
from orchestration.graph.state import GraphState

logger = logging.getLogger(__name__)


async def build_context_node(state: GraphState) -> dict:
    """
    Node: build_context
    Compiles all available state data into the enrichedPrompt string.
    """
    logger.info("[Graph Node: buildContext] Assembling context prompt...")

    enriched_message = ""

    session_history = state.get("sessionHistory", "")
    if session_history:
        enriched_message += f"[RECENT CONVERSATION HISTORY]\n{session_history}\n\n"

    fallback_location = state.get("fallbackLocation")
    intent_location = state.get("intent", {}).get("location")
    if fallback_location and not intent_location:
        enriched_message += (
            f"[APP CONTEXT]\nThe user didn't specify a location in their question. "
            f"We are automatically using the city they are currently viewing in the app: {fallback_location}.\n"
            "Important: Explicitly mention in your response that you are answering based on the city they are currently viewing.\n\n"
        )

    weather_context = state.get("weatherContext", "")
    if weather_context:
        enriched_message += f"[LIVE WEATHER DATA]\n{weather_context}\n\n"

    rag_context = state.get("ragContext", "")
    if rag_context:
        enriched_message += f"{rag_context}\n"
        
    errors = state.get("errors", [])
    if errors:
        errors_str = "\n".join([f"- {err}" for err in errors])
        enriched_message += (
            f"[SYSTEM ERRORS]\nWe encountered the following errors while retrieving data:\n{errors_str}\n"
            "Please apologize to the user that we couldn't get the full data and answer as best you can.\n\n"
        )

    user_message = state.get("userMessage", "")

    if enriched_message:
        enriched_message += (
            f"[USER QUESTION]\n{user_message}\n\n"
            "Please answer the user's question using the provided context above. "
            "IMPORTANT: If the user is asking for a live weather forecast (like \"will it rain today?\") "
            "but they did not mention a specific location, politely ask them which city or location they want "
            "the weather for. Be concise, natural, and helpful."
        )
    else:
        # No context - general question
        enriched_message = (
            f"[USER QUESTION]\n{user_message}\n\n"
            "You are a weather assistant. Answer the user's question helpfully. "
            "If the question is unrelated to weather, politely redirect them to ask about weather."
        )

    return {"enrichedPrompt": enriched_message}
