/**
 * FILE: src/rag/vector.service.js
 * PURPOSE: Service for managing vector database connections and schema creation.
 */
const { Pool } = require('pg');
const pgvector = require('pgvector/pg');
const logger = require('../utils/logger');
const env = require('../config/env');

class VectorService {
  constructor() {
    if (!env.dbPassword && !env.databaseUrl) {
      logger.warn('No DB credentials found. Database integration is disabled.');
      this.pool = null;
      return;
    }

    this.pool = new Pool({
      host: env.dbHost,
      port: env.dbPort,
      database: env.dbName,
      user: env.dbUser,
      password: env.dbPassword,
    });

    this.pool.on('connect', async (client) => {
      await pgvector.registerType(client);
    });

    this.pool.on('error', (err) => {
      logger.error('Unexpected error on idle database client', err);
    });

    logger.info(`DB pool created → ${env.dbHost}:${env.dbPort}/${env.dbName}`);
  }
}

module.exports = new VectorService();
