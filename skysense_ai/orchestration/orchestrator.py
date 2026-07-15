"""
FILE: skysense_ai/orchestration/orchestrator.py
PURPOSE: LangGraph Entry Point

This is the public interface for the orchestration layer.
Controllers or other services import this module and call
`orchestrator.invoke(message)`. It initialises the GraphState
and triggers the execution of the compiled StateGraph.
"""

import logging
from orchestration.graph.graph import graph
from memory.session_manager import session_manager

logger = logging.getLogger(__name__)


class Orchestrator:
    async def invoke(
        self,
        user_message: str,
        fallback_location: str | None = None,
        session_id: str | None = None,
    ) -> str:
        """
        Invokes the LangGraph state machine with the user's message.

        Args:
            user_message:      The input string from the user.
            fallback_location: Optional geolocated city from the client.
            session_id:        Optional session ID for conversation memory.

        Returns:
            The final generated response string.
        """
        logger.info(
            f"--- Starting LangGraph Orchestration (session: {session_id}, "
            f"location: {fallback_location}) ---"
        )

        # 1. Fetch conversation history for this session (empty string if new)
        session_history = await session_manager.get_history_str(session_id)

        # 2. Initial state injected into the graph
        initial_state = {
            "userMessage": user_message,
            "fallbackLocation": fallback_location,
            "sessionHistory": session_history,
        }

        try:
            # 3. Execute the compiled LangGraph
            final_state = await graph.ainvoke(initial_state)
            logger.info("--- LangGraph Orchestration Complete ---")

            reply = final_state.get("finalResponse", "")

            # 4. Save both turns to session memory (if session ID provided)
            if session_id and reply:
                await session_manager.append_turn(session_id, "user", user_message)
                await session_manager.append_turn(session_id, "assistant", reply)

            return reply

        except Exception as e:
            logger.error(f"Error during Graph Execution: {e}")
            return (
                "I'm currently experiencing high demand and couldn't process your request "
                "right now. Please try again in a few moments!"
            )


# Singleton instance
orchestrator = Orchestrator()

