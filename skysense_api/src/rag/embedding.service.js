/**
 * FILE: src/rag/embedding.service.js
 * PURPOSE: Service for generating vector embeddings using the Google GenAI API.
 */
const { GoogleGenAI } = require('@google/genai');
const config = require('../config/env');
const logger = require('../utils/logger');

class EmbeddingService {
  constructor() {
    if (!config.geminiApiKey) {
      logger.warn('EmbeddingService initialized without API key');
    }
    this.ai = new GoogleGenAI({ apiKey: config.geminiApiKey });
  }

  /**
   * Generates an embedding vector for the provided text.
   * @param {string} text - The text to embed.
   * @returns {Promise<number[]>} An array of floats representing the embedding.
   */
  async generateEmbedding(text) {
    try {
      const response = await this.ai.models.embedContent({
        model: 'gemini-embedding-2',
        contents: text,
        config: { outputDimensionality: 768 },
      });
      // @google/genai v2 returns { embeddings: [{ values: [...] }] }
      const values = response?.embeddings?.[0]?.values ?? response?.embedding?.values;
      if (!values) throw new Error('Unexpected embedding response shape');
      return values;
    } catch (error) {
      logger.error('Error generating embedding:', error);
      throw new Error('Failed to generate embedding');
    }
  }
}

module.exports = new EmbeddingService();
