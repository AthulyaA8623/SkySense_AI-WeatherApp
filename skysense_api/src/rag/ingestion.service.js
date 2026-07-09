/**
 * =============================================================
 * FILE:    src/rag/ingest.js
 * PURPOSE: RAG Pipeline – PDF Knowledge Ingestion
 * =============================================================
 *
 * This script is the SECOND step in the RAG pipeline.
 * It is responsible for turning raw PDF documents into
 * searchable, AI-ready vector embeddings stored in PostgreSQL.
 *
 * How it works (end-to-end):
 *   1. SCAN   – Reads every *.pdf file inside src/knowledge_base/
 *   2. PARSE  – Extracts plain text from each PDF using pdf-parse.
 *               If a PDF has a corrupted XRef table, pdf-lib is
 *               used to auto-repair it before parsing.
 *   3. CLEAN  – Strips excess whitespace and newlines from the text.
 *   4. CHUNK  – Splits the cleaned text into sentence-aware chunks
 *               of ~800 characters each (chunkText helper).
 *   5. EMBED  – Sends each chunk to the Gemini Embedding API
 *               (gemini-embedding-2, outputDimensionality: 768)
 *               to generate a 768-dimensional vector that
 *               mathematically represents the chunk's meaning.
 *   6. STORE  – Inserts each (content, embedding, metadata) row
 *               into the `knowledge_chunks` table via dbService.
 *
 * Dependencies:
 *   - src/services/db.service.js   → insertChunk()
 *   - src/llm/gemini.provider.js   → generateEmbedding()
 *   - src/knowledge_base/          → source PDF files
 *
 * When to run:
 *   - Run after init_db.js has set up the vector store.
 *   - Re-run whenever you add new PDFs to src/knowledge_base/.
 *
 * Usage:
 *   node src/rag/ingest.js
 * =============================================================
 */

const fs = require('fs');
const path = require('path');
const pdfParse = require('pdf-parse');
const { PDFDocument } = require('pdf-lib');
const retrievalService = require('./retrieval.service');
const embeddingService = require('./embedding.service');

// Source PDFs live one level up, in src/knowledge_base/
const KNOWLEDGE_BASE_DIR = path.join(__dirname, '../knowledge_base');

/**
 * Split text into chunks of approximately maxChars characters.
 * Keeps sentences intact as much as possible so that each chunk
 * retains natural language context, which improves embedding quality.
 *
 * @param {string} text     - The full cleaned text of a document.
 * @param {number} maxChars - Target character ceiling per chunk (default 800).
 * @returns {string[]} Array of text chunks.
 */
function chunkText(text, maxChars = 500) {
  const sentences = text.match(/[^.!?]+[.!?]+/g) || [text];
  const chunks = [];
  let currentChunk = '';

  for (const sentence of sentences) {
    if ((currentChunk + sentence).length > maxChars && currentChunk.length > 0) {
      chunks.push(currentChunk.trim());
      currentChunk = sentence;
    } else {
      currentChunk += sentence;
    }
  }

  if (currentChunk.trim().length > 0) {
    chunks.push(currentChunk.trim());
  }

  return chunks;
}

/**
 * Main ingestion pipeline.
 * Iterates over every PDF in KNOWLEDGE_BASE_DIR and processes it
 * through the full PARSE → CHUNK → EMBED → STORE cycle.
 */
async function ingestPDFs() {
  console.log('Starting ingestion pipeline...');

  if (!fs.existsSync(KNOWLEDGE_BASE_DIR)) {
    console.log(`Directory not found: ${KNOWLEDGE_BASE_DIR}. Please create it and add PDFs.`);
    return;
  }

  const files = fs.readdirSync(KNOWLEDGE_BASE_DIR).filter(f => f.endsWith('.pdf'));

  if (files.length === 0) {
    console.log(`No PDF files found in ${KNOWLEDGE_BASE_DIR}.`);
    return;
  }

  for (const file of files) {
    console.log(`Processing ${file}...`);
    const filePath = path.join(KNOWLEDGE_BASE_DIR, file);
    try {
      let text = '';
      let dataBuffer = fs.readFileSync(filePath);

      // --- Step 1 & 2: Parse PDF (with auto-repair fallback) ---
      try {
        const data = await pdfParse(dataBuffer);
        text = data.text;
      } catch (parseError) {
        console.log(`  - Warning: PDF parsing failed (${parseError.message}). Attempting automatic repair...`);
        // pdf-lib re-saves the PDF in memory, fixing bad XRef entries
        const pdfDoc = await PDFDocument.load(dataBuffer, { ignoreEncryption: true });
        const repairedBytes = await pdfDoc.save();
        const repairedBuffer = Buffer.from(repairedBytes);
        const data = await pdfParse(repairedBuffer);
        text = data.text;
        console.log('  - PDF repaired successfully!');
      }

      // --- Step 3: Clean text ---
      text = text.replace(/\n/g, ' ').replace(/\s+/g, ' ').trim();

      // --- Step 4: Chunk text ---
      const chunks = chunkText(text, 800);
      console.log(`  - Split into ${chunks.length} chunks`);

      // --- Steps 5 & 6: Embed each chunk and store in DB ---
      for (let i = 0; i < chunks.length; i++) {
        const chunk = chunks[i];
        try {
          const embedding = await embeddingService.generateEmbedding(chunk);
          const metadata = { source: file, chunk_index: i };
          await retrievalService.insertChunk(chunk, embedding, metadata);
        } catch (err) {
          console.error(`  - Failed to process chunk ${i}: ${err.message}`);
        }
      }

      console.log(`Successfully ingested ${file}.`);
    } catch (err) {
      console.error(`Error processing ${file}:`, err);
    }
  }

  console.log('Ingestion complete!');
  process.exit(0);
}

ingestPDFs();
