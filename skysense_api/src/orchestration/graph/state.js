/**
 * =============================================================
 * FILE:    src/orchestration/graph/state.js
 * PURPOSE: LangGraph State Definition
 * =============================================================
 * This file defines the shared memory object (`GraphState`) 
 * that gets passed between all nodes in our orchestration graph.
 * As the user's message flows through the system, each node 
 * reads from this state and returns updates to it.
 * =============================================================
 */
const { Annotation } = require('@langchain/langgraph');

/**
 * The GraphState defines the data that flows between nodes in the graph.
 * In LangGraph JS/TS, we use Annotation to define the state schema.
 */
const GraphState = Annotation.Root({
  // The original message from the user
  userMessage: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => '',
  }),
  
  // The parsed intent from the user message
  intent: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => ({ isWeatherRelated: false, location: null }),
  }),
  
  // Live weather context, if applicable
  weatherContext: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => '',
  }),
  
  // Semantic search context from the RAG DB, if applicable
  ragContext: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => '',
  }),
  
  // The final AI-generated response string
  finalResponse: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => '',
  }),
  
  // Fallback location provided by the client (e.g., geolocated city)
  fallbackLocation: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => null,
  }),
  
  // Temporary session history containing recent messages
  sessionHistory: Annotation({
    reducer: (x, y) => y ?? x,
    default: () => '',
  }),
});

module.exports = { GraphState };
