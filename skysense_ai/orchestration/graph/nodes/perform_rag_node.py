"""
FILE: skysense_ai/orchestration/graph/nodes/perform_rag_node.py
PURPOSE: Node – RAG Semantic Search

This node runs if the request is weather/safety related but
DOES NOT specify a location.  It converts the user's question
into an embedding and queries PostgreSQL (pgvector) to find
the most relevant knowledge chunks, updating the 'ragContext'
in the graph state.
"""

import os
import logging
from rag.embedding_service import embedding_service
from rag.retrieval_service import retrieval_service
from rag.vector_service import vector_service
from orchestration.graph.state import GraphState

logger = logging.getLogger(__name__)


async def perform_rag_node(state: GraphState) -> dict:
    """
    Node: perform_rag
    Embeds the user question and performs a semantic search in the DB.
    """
    logger.info("[Graph Node: performRag] Running DB semantic search...")

    rag_context = ""
    errors = state.get("errors", [])
    try:
        db_host = os.environ.get("DB_HOST")
        db_password = os.environ.get("DB_PASSWORD")
        database_url = os.environ.get("DATABASE_URL")

        if db_host and (db_password or database_url) and vector_service.pool:
            query_embedding = embedding_service.generate_embedding(state.get("userMessage", ""))
            similar_chunks = retrieval_service.search_similar(query_embedding, limit=3)

            if similar_chunks:
                chunks_text = "\n\n".join(
                    f"--- Chunk {i + 1} ---\n{row['content']}"
                    for i, row in enumerate(similar_chunks)
                )
                rag_context = f"[WEATHER KNOWLEDGE BASE EXTRACTS]\n{chunks_text}\n"
            else:
                logger.info("[Graph Node: performRag] No relevant chunks found.")
    except Exception as e:
        logger.error(f"[Graph Node: performRag] Error: {e}")
        errors.append(f'Could not perform semantic search. Reason: {e}')

    return {"ragContext": rag_context, "errors": errors}
