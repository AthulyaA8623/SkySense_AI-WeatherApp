"""
FILE: skysense_ai/rag/ingestion_service.py
PURPOSE: RAG Pipeline – PDF Knowledge Ingestion

This script is the SECOND step in the RAG pipeline.
It is responsible for turning raw PDF documents into
searchable, AI-ready vector embeddings stored in PostgreSQL.

How it works (end-to-end):
  1. SCAN   – Reads every *.pdf file inside skysense_ai/knowledge_base/
  2. PARSE  – Extracts plain text from each PDF using pypdf.
  3. CLEAN  – Strips excess whitespace and newlines from the text.
  4. CHUNK  – Splits the cleaned text into sentence-aware chunks
              of ~800 characters each (chunk_text helper).
  5. EMBED  – Sends each chunk to the Gemini Embedding API
              (gemini-embedding-004, outputDimensionality: 768)
              to generate a 768-dimensional vector.
  6. STORE  – Inserts each (content, embedding, metadata) row
              into the `knowledge_chunks` table via retrieval_service.

When to run:
  - After init_db has set up the vector store.
  - Re-run whenever you add new PDFs to skysense_ai/knowledge_base/.

Usage:
  python -m skysense_ai.rag.ingestion_service
"""

import os
import re
import sys
import logging
from pathlib import Path

from pypdf import PdfReader

from rag.embedding_service import embedding_service
from rag.retrieval_service import retrieval_service

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

# Source PDFs live in skysense_ai/knowledge_base/
KNOWLEDGE_BASE_DIR = Path(__file__).parent.parent / "knowledge_base"


def chunk_text(text: str, max_chars: int = 800) -> list[str]:
    """
    Split text into chunks of approximately max_chars characters.
    Keeps sentences intact as much as possible so that each chunk
    retains natural language context, improving embedding quality.

    Args:
        text:      The full cleaned text of a document.
        max_chars: Target character ceiling per chunk (default 800).

    Returns:
        A list of text chunks.
    """
    sentences = re.findall(r"[^.!?]+[.!?]+", text) or [text]
    chunks: list[str] = []
    current_chunk = ""

    for sentence in sentences:
        if len(current_chunk) + len(sentence) > max_chars and current_chunk:
            chunks.append(current_chunk.strip())
            current_chunk = sentence
        else:
            current_chunk += sentence

    if current_chunk.strip():
        chunks.append(current_chunk.strip())

    return chunks


def extract_text_from_pdf(file_path: Path) -> str:
    """
    Extract plain text from a PDF file using pypdf.

    Args:
        file_path: Path to the PDF file.

    Returns:
        Extracted text as a single string.
    """
    reader = PdfReader(str(file_path))
    pages_text = []
    for page in reader.pages:
        page_text = page.extract_text() or ""
        pages_text.append(page_text)
    return " ".join(pages_text)


def ingest_pdfs():
    """
    Main ingestion pipeline.
    Iterates over every PDF in KNOWLEDGE_BASE_DIR and processes it
    through the full PARSE → CHUNK → EMBED → STORE cycle.
    """
    logger.info("Starting ingestion pipeline...")

    if not KNOWLEDGE_BASE_DIR.exists():
        logger.info(f"Directory not found: {KNOWLEDGE_BASE_DIR}. Please create it and add PDFs.")
        return

    pdf_files = list(KNOWLEDGE_BASE_DIR.glob("*.pdf"))

    if not pdf_files:
        logger.info(f"No PDF files found in {KNOWLEDGE_BASE_DIR}.")
        return

    for pdf_path in pdf_files:
        logger.info(f"Processing {pdf_path.name}...")
        try:
            # --- Steps 1 & 2: Parse PDF ---
            text = extract_text_from_pdf(pdf_path)

            # --- Step 3: Clean text ---
            text = re.sub(r"\n", " ", text)
            text = re.sub(r"\s+", " ", text).strip()

            # --- Step 4: Chunk text ---
            chunks = chunk_text(text, max_chars=800)
            logger.info(f"  - Split into {len(chunks)} chunks")

            # --- Steps 5 & 6: Embed each chunk and store in DB ---
            for i, chunk in enumerate(chunks):
                try:
                    embedding = embedding_service.generate_embedding(chunk)
                    metadata = {"source": pdf_path.name, "chunk_index": i}
                    retrieval_service.insert_chunk(chunk, embedding, metadata)
                except Exception as err:
                    logger.error(f"  - Failed to process chunk {i}: {err}")

            logger.info(f"Successfully ingested {pdf_path.name}.")

        except Exception as err:
            logger.error(f"Error processing {pdf_path.name}: {err}")

    logger.info("Ingestion complete!")


if __name__ == "__main__":
    ingest_pdfs()
    sys.exit(0)
