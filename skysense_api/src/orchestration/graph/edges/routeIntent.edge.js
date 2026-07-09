/**
 * =============================================================
 * FILE:    src/orchestration/graph/edges/routeIntent.edge.js
 * PURPOSE: Conditional Edge - Routing Logic
 * =============================================================
 * This function acts as the "brain" routing mechanism. It runs
 * immediately after analyzeIntent finishes. Based on the 
 * extracted intent data in the state, it returns the string name 
 * of the NEXT node that should execute.
 * =============================================================
 */
const { END } = require('@langchain/langgraph');

/**
 * Conditional Edge: routeIntent
 * Determines which node should run after the intent has been analyzed.
 */
function routeIntentEdge(state) {
  const { intent } = state;

  if (!intent.isWeatherRelated) {
    // If it's not weather related, skip data fetching and go straight to answer
    // (The generateAnswer node will handle refusing or answering based on prompt)
    return "generateAnswer";
  }

  if (intent.location || state.fallbackLocation) {
    // If a location is found in query OR fallback location is passed, retrieve live weather
    return "fetchWeather";
  }
  
  // If it's weather related but no specific location or fallback location is available,
  // we default to searching the RAG knowledge base.
  return "performRag";
}

module.exports = routeIntentEdge;
