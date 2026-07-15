"""
FILE: skysense_ai/rag/retrieval_service.py
PURPOSE: Service for retrieving and inserting knowledge chunks into the vector database.
Uses pgvector cosine distance (<=> operator) for semantic search.
"""

import logging
import json
from pgvector.psycopg2 import register_vector
from rag.vector_service import vector_service

logger = logging.getLogger(__name__)


class RetrievalService:
    def insert_chunk(self, content: str, embedding: list[float], metadata: dict = None) -> int:
        """
        Insert a new knowledge chunk into the database.

        Args:
            content:   The plain text chunk.
            embedding: The embedding array (768-dimensional).
            metadata:  Optional metadata dict (e.g. {'source': 'file.pdf', 'chunk_index': 0}).

        Returns:
            The new row's id.
        """
        if metadata is None:
            metadata = {}

        if not vector_service.pool:
            raise RuntimeError("Database is not configured.")

        query = """
            INSERT INTO knowledge_chunks (content, embedding, metadata)
            VALUES (%s, %s, %s)
            RETURNING id;
        """

        conn = vector_service.get_conn()
        try:
            with conn.cursor() as cur:
                cur.execute(query, (content, embedding, json.dumps(metadata)))
                row_id = cur.fetchone()[0]
                conn.commit()
                return row_id
        except Exception as e:
            conn.rollback()
            logger.error(f"Error inserting chunk into DB: {e}")
            raise
        finally:
            vector_service.put_conn(conn)

    def search_similar(self, embedding: list[float], limit: int = 3) -> list[dict]:
        """
        Search for similar chunks using cosine similarity.

        Args:
            embedding: The embedding array of the search query.
            limit:     Maximum number of chunks to return.

        Returns:
            A list of dicts with keys: id, content, metadata, similarity.
        """
        if not vector_service.pool:
            logger.warning("Skipping semantic search because DATABASE_URL is missing.")
            return []

        # Using <=> for cosine distance in pgvector
        query = """
            SELECT id, content, metadata, 1 - (embedding <=> %s) AS similarity
            FROM knowledge_chunks
            ORDER BY embedding <=> %s
            LIMIT %s;
        """

        conn = vector_service.get_conn()
        try:
            with conn.cursor() as cur:
                cur.execute(query, (embedding, embedding, limit))
                rows = cur.fetchall()
                return [
                    {"id": r[0], "content": r[1], "metadata": r[2], "similarity": r[3]}
                    for r in rows
                ]
        except Exception as e:
            logger.error(f"Error executing semantic search: {e}")
            raise
        finally:
            vector_service.put_conn(conn)


# Singleton instance
retrieval_service = RetrievalService()
