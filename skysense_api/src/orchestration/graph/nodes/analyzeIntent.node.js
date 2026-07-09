/**
 * =============================================================
 * FILE:    src/orchestration/graph/nodes/analyzeIntent.node.js
 * PURPOSE: Node - Intent Analysis
 * =============================================================
 * This is the first operational node in the LangGraph.
 * It reads the original user message from the state, calls the
 * Gemini LLM to parse out whether the request is weather-related
 * and extracts any mentioned city/location. It then updates
 * the 'intent' field in the shared graph state.
 * =============================================================
 */
const geminiService = require('../../../services/gemini.service');
const logger = require('../../../utils/logger');

/**
 * Node: analyzeIntent
 * Reads the userMessage from state and uses Gemini to determine
 * if it's weather-related, and extracts any mentioned location.
 */
async function analyzeIntentNode(state) {
  logger.info('[Graph Node: analyzeIntent] Running...');
  const intent = await geminiService.analyzeIntent(state.userMessage, state.sessionHistory);
  logger.info(`[Graph Node: analyzeIntent] Result: ${JSON.stringify(intent)}`);
  
  // Return the partial state update (will be merged into GraphState)
  return { intent };
}

module.exports = analyzeIntentNode;
