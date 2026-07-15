"""
FILE: skysense_ai/orchestration/graph/nodes/fetch_weather_node.py
PURPOSE: Node – Live Weather API Fetching

This node runs ONLY if the intent analysis found a specific
location.  It calls the external weather API to get current
data for that location, and populates the 'weatherContext'
in the graph state.
"""

import logging
import asyncio
from services.weather_service import weather_service
from orchestration.graph.state import GraphState

logger = logging.getLogger(__name__)


async def fetch_weather_node(state: GraphState) -> dict:
    """
    Node: fetch_weather
    Fetches real-time weather data based on the location found in the intent.
    """
    intent = state.get("intent", {})
    location = intent.get("location") or state.get("fallbackLocation")
    timeframe = intent.get("timeframe", "current")
    errors = state.get("errors", [])

    if not location:
        logger.warning("[Graph Node: fetchWeather] No location found in intent.")
        errors.append("I could not determine the location for the weather forecast.")
        return {"errors": errors}

    logger.info(f"[Graph Node: fetchWeather] Fetching for: {location}, timeframe: {timeframe}")
    
    weather_context = ""
    try:
        weather_context = await asyncio.to_thread(
            weather_service.get_weather_data, location, timeframe
        )
    except Exception as e:
        logger.warning(f"[Graph Node: fetchWeather] Error: {e}")
        errors.append(f'Could not retrieve live weather data for "{location}". Reason: {e}')

    return {"weatherContext": weather_context, "errors": errors}
