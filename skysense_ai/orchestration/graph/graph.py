"""
FILE: skysense_ai/orchestration/graph/graph.py
PURPOSE: LangGraph Compilation & Definition

This file acts as the blueprint for the orchestration graph.
It imports the State definition, all Nodes, and all Edges,
and wires them together into a StateGraph.  Calling .compile()
produces a runnable workflow object.
"""

from langgraph.graph import StateGraph, START, END

# pyrefly: ignore [missing-import]
from orchestration.graph.state import GraphState

# Import Nodes
from orchestration.graph.nodes.analyze_intent_node import analyze_intent_node
from orchestration.graph.nodes.fetch_weather_node import fetch_weather_node
from orchestration.graph.nodes.perform_rag_node import perform_rag_node
from orchestration.graph.nodes.build_context_node import build_context_node
from orchestration.graph.nodes.generate_answer_node import generate_answer_node

# Import Edges
from orchestration.graph.edges.route_intent_edge import route_intent_edge


def build_graph():
    """Build and compile the LangGraph for the SkySense Chatbot."""
    workflow = StateGraph(GraphState)

    # 1. Add all nodes
    workflow.add_node("analyzeIntent", analyze_intent_node)
    workflow.add_node("fetchWeather", fetch_weather_node)
    workflow.add_node("performRag", perform_rag_node)
    workflow.add_node("buildContext", build_context_node)
    workflow.add_node("generateAnswer", generate_answer_node)

    # 2. Define the flow starting point
    workflow.add_edge(START, "analyzeIntent")

    # 3. Add conditional routing after intent analysis
    workflow.add_conditional_edges(
        "analyzeIntent",
        route_intent_edge,
        {
            "fetchWeather": "fetchWeather",
            "performRag": "performRag",
            "buildContext": "buildContext",
        },
    )

    # 4. Data nodes flow into Context Builder
    workflow.add_edge("fetchWeather", "buildContext")
    workflow.add_edge("performRag", "buildContext")

    # 5. Context Builder flows into Generate Answer
    workflow.add_edge("buildContext", "generateAnswer")

    # 6. End the graph after generating the answer
    workflow.add_edge("generateAnswer", END)

    return workflow.compile()


# Compiled graph singleton (mirrors JS: module.exports = buildGraph())
graph = build_graph()
