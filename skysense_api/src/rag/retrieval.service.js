/**
 * FILE: src/rag/retrieval.service.js
 * PURPOSE: Service for retrieving and inserting knowledge chunks into the vector database.
 */
const pgvector = require('pgvector/pg');
const logger = require('../utils/logger');
const vectorService = require('./vector.service');

class RetrievalService {
  /**
   * Insert a new knowledge chunk into the database.
   * @param {string} content - The plain text chunk.
   * @param {number[]} embedding - The embedding array.
   * @param {Object} metadata - Optional metadata (e.g., source file).
   */
  async insertChunk(content, embedding, metadata = {}) {
    if (!vectorService.pool) throw new Error('Database is not configured.');

    const query = `
      INSERT INTO knowledge_chunks (content, embedding, metadata)
      VALUES ($1, $2, $3)
      RETURNING id;
    `;
    const values = [content, pgvector.toSql(embedding), metadata];

    try {
      const res = await vectorService.pool.query(query, values);
      return res.rows[0].id;
    } catch (error) {
      logger.error('Error inserting chunk into DB:', error);
      throw error;
    }
  }

  /**
   * Search for similar chunks using cosine similarity.
   * @param {number[]} embedding - The embedding array of the search query.
   * @param {number} limit - Max number of chunks to return.
   * @returns {Promise<Array>} Array of similar chunks.
   */
  async searchSimilar(embedding, limit = 3) {
    if (!vectorService.pool) {
      logger.warn('Skipping semantic search because DATABASE_URL is missing.');
      return [];
    }

    // Using <=> for cosine distance in pgvector
    const query = `
      SELECT id, content, metadata, 1 - (embedding <=> $1) as similarity
      FROM knowledge_chunks
      ORDER BY embedding <=> $1
      LIMIT $2;
    `;
    const values = [pgvector.toSql(embedding), limit];

    try {
      const res = await vectorService.pool.query(query, values);
      return res.rows;
    } catch (error) {
      logger.error('Error executing semantic search:', error);
      throw error;
    }
  }
}

module.exports = new RetrievalService();
