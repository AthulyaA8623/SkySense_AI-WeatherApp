/**
 * =============================================================
 * FILE:    src/rag/init_db.js
 * PURPOSE: RAG Pipeline – Database Bootstrap (run once)
 * =============================================================
 *
 * This script is the FIRST step in setting up the RAG
 * (Retrieval-Augmented Generation) pipeline for SkySense.
 *
 * What it does:
 *   - Connects to the PostgreSQL "skysense" database using
 *     credentials from the .env file.
 *   - Calls the stored PL/pgSQL function `setup_knowledge_base()`
 *     which internally:
 *       1. Enables the pgvector extension
 *       2. Creates the `knowledge_chunks` table with a
 *          vector(768) embedding column
 *       3. Creates an HNSW index on the embedding column for
 *          fast cosine-similarity (ANN) search
 *
 * When to run:
 *   - Run ONCE when setting up a fresh PostgreSQL instance.
 *   - Safe to re-run (all DDL uses IF NOT EXISTS).
 *
 * Usage:
 *   node src/rag/init_db.js
 *
 * Next step after this:
 *   node src/rag/ingest.js   ← populates the DB with PDF knowledge
 * =============================================================
 */

require('dotenv').config();
const { Pool } = require('pg');
const env = require('../config/env');

const pool = new Pool({
  host: env.dbHost,
  port: env.dbPort,
  database: env.dbName,
  user: env.dbUser,
  password: env.dbPassword,
});

async function initDB() {
  const client = await pool.connect();
  console.log(`✅ Connected to PostgreSQL → ${env.dbHost}:${env.dbPort}/${env.dbName}`);

  try {
    // Call the PL/pgSQL function already stored in the skysense database.
    // setup_knowledge_base() handles:
    //   1. Enabling the pgvector extension
    //   2. Creating the knowledge_chunks table (vector(768))
    //   3. Creating the HNSW index for fast cosine-similarity search
    console.log('📋 Calling setup_knowledge_base()...');
    await client.query('SELECT setup_knowledge_base();');

    console.log('\n🎉 Database initialised successfully as a vector store!');
    console.log('   Run "node src/rag/ingest.js" to populate it with knowledge.');
  } catch (err) {
    console.error('\n❌ Error during DB initialisation:', err.message);
    console.error(err);
    process.exit(1);
  } finally {
    client.release();
    await pool.end();
  }
}

initDB();
