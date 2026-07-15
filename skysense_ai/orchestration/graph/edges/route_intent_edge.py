"""
FILE: skysense_ai/orchestration/graph/edges/route_intent_edge.py
PURPOSE: Conditional Edge – Routing Logic

This function is the "brain" routing mechanism.  It runs
immediately after analyzeIntent finishes.  Based on the
extracted intent data in the state it returns the string name
of the NEXT node that should execute.
"""

from orchestration.graph.state import GraphState


def route_intent_edge(state: GraphState) -> str:
    """
    Conditional Edge: route_intent
    Determines which node should run after the intent has been analysed.

    Returns one of:
        "buildContext"    – not weather related or general fallback
        "fetchWeather"    – weather + known location
        "performRag"      – weather, no location → semantic KB search
    """
    intent = state.get("intent", {})

    if not intent.get("isWeatherRelated", False):
        # Not weather related -> skip data fetching
        return "buildContext"

    if intent.get("location") or state.get("fallbackLocation"):
        # Location found in query OR fallback location passed → live weather
        return "fetchWeather"

    # Weather related but no specific or fallback location → search RAG KB
    return "performRag"
