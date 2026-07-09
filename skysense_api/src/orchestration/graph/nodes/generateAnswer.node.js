/**
 * =============================================================
 * FILE:    src/orchestration/graph/nodes/generateAnswer.node.js
 * PURPOSE: Node - Final AI Synthesis
 * =============================================================
 * This is the final step in the graph. It takes the original
 * user message, plus any context gathered along the way (from
 * weather API or RAG DB), builds a comprehensive prompt, and
 * asks Gemini to generate the final response for the user.
 * =============================================================
 */
const geminiService = require('../../../services/gemini.service');
const logger = require('../../../utils/logger');

/**
 * Node: generateAnswer
 * Takes the combined context (weather + rag) and the original question,
 * and calls Gemini to produce the final response.
 */
async function generateAnswerNode(state) {
  logger.info('[Graph Node: generateAnswer] Synthesizing final response...');
  
  let enrichedMessage = '';

  if (state.sessionHistory) {
    enrichedMessage += `[RECENT CONVERSATION HISTORY]\n${state.sessionHistory}\n\n`;
  }

  if (state.fallbackLocation && !state.intent?.location) {
    enrichedMessage += `[APP CONTEXT]\nThe user didn't specify a location in their question. We are automatically using the city they are currently viewing in the app: ${state.fallbackLocation}.\nImportant: Explicitly mention in your response that you are answering based on the city they are currently viewing.\n\n`;
  }
  
  if (state.weatherContext) {
    enrichedMessage += `[LIVE WEATHER DATA]\n${state.weatherContext}\n\n`;
  }
  
  if (state.ragContext) {
    enrichedMessage += `${state.ragContext}\n`;
  }

  // Always append the user question with clear instruction
  if (enrichedMessage) {
    enrichedMessage += `[USER QUESTION]\n${state.userMessage}\n\nPlease answer the user's question using the provided context above. IMPORTANT: If the user is asking for a live weather forecast (like "will it rain today?") but they did not mention a specific location, politely ask them which city or location they want the weather for. Be concise, natural, and helpful.`;
  } else {
    // No weather or RAG context — general question or off-topic
    enrichedMessage = `[USER QUESTION]\n${state.userMessage}\n\nYou are a weather assistant. Answer the user's question helpfully. If the question is unrelated to weather, politely redirect them to ask about weather.`;
  }
  
  const finalResponse = await geminiService.generateResponse(enrichedMessage);
  
  return { finalResponse };
}

module.exports = generateAnswerNode;
