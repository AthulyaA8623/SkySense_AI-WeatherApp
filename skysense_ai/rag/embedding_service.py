"""
FILE: skysense_ai/rag/embedding_service.py
PURPOSE: Service for generating vector embeddings using the Google GenAI API.
"""

import os
import logging
from google import genai
from google.genai import types

logger = logging.getLogger(__name__)


class EmbeddingService:
    def __init__(self):
        self.api_key = os.environ.get("GEMINI_API_KEY")
        if not self.api_key:
            logger.warning("EmbeddingService initialized without API key")
        self._client = None

    @property
    def client(self):
        """Lazily create the genai client so import never raises without an API key."""
        if self._client is None:
            if not self.api_key:
                raise RuntimeError(
                    "GEMINI_API_KEY is not set. Cannot create embedding client."
                )
            self._client = genai.Client(api_key=self.api_key)
        return self._client

    def generate_embedding(self, text: str) -> list[float]:
        """
        Generates an embedding vector for the provided text.

        Args:
            text: The text to embed.

        Returns:
            A list of floats representing the 768-dimensional embedding.
        """
        try:
            response = self.client.models.embed_content(
                model="gemini-embedding-004",
                contents=text,
                config=types.EmbedContentConfig(output_dimensionality=768),
            )
            # google-genai returns an EmbedContentResponse with .embeddings list
            values = (
                response.embeddings[0].values
                if response.embeddings
                else None
            )
            if not values:
                raise ValueError("Unexpected embedding response shape")
            return values
        except Exception as e:
            logger.error(f"Error generating embedding: {e}")
            raise RuntimeError("Failed to generate embedding") from e


# Singleton instance (mirrors JS: module.exports = new EmbeddingService())
embedding_service = EmbeddingService()
