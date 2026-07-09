/**
 * =============================================================
 * FILE:    src/orchestration/graph/nodes/performRag.node.js
 * PURPOSE: Node - RAG Semantic Search
 * =============================================================
 * This node runs if the request is weather/safety related but 
 * DOES NOT specify a location. It converts the user's question
 * into an embedding and queries PostgreSQL (pgvector) to find
 * the most relevant knowledge chunks, updating the 'ragContext'
 * in the graph state.
 * =============================================================
 */
const embeddingService = require('../../../rag/embedding.service');
const retrievalService = require('../../../rag/retrieval.service');
const logger = require('../../../utils/logger');
const config = require('../../../config/env');

/**
 * Node: performRag
 * Embeds the user question and performs a semantic search in the DB.
 */
async function performRagNode(state) {
  logger.info('[Graph Node: performRag] Running DB semantic search...');
  
  let ragContext = '';
  try {
    // Check if DB credentials are available (uses DB_HOST/DB_PASSWORD from .env, not DATABASE_URL)
    if (config.dbHost && (config.dbPassword || config.databaseUrl)) {
      const queryEmbedding = await embeddingService.generateEmbedding(state.userMessage);
      const similarChunks = await retrievalService.searchSimilar(queryEmbedding, 3);
      
      if (similarChunks.length > 0) {
        const chunksText = similarChunks.map((row, i) => `--- Chunk ${i+1} ---\n${row.content}`).join('\n\n');
        ragContext = `[WEATHER KNOWLEDGE BASE EXTRACTS]\n${chunksText}\n`;
      } else {
        logger.info('[Graph Node: performRag] No relevant chunks found.');
      }
    }
  } catch (error) {
    logger.error('[Graph Node: performRag] Error:', error.message);
    // Fail silently so the chat can still continue
  }

  return { ragContext };
}

module.exports = performRagNode;
