"""
FILE: skysense_ai/rag/vector_service.py
PURPOSE: Service for managing vector database connections and schema creation.
Uses psycopg2 connection pool backed by PostgreSQL with the pgvector extension.
"""

import os
import logging
from psycopg2 import pool as pg_pool
from pgvector.psycopg2 import register_vector

logger = logging.getLogger(__name__)


class VectorService:
    def __init__(self):
        db_host = os.environ.get("DB_HOST", "localhost")
        db_port = int(os.environ.get("DB_PORT", "5432"))
        db_name = os.environ.get("DB_NAME", "skysense")
        db_user = os.environ.get("DB_USER", "postgres")
        db_password = os.environ.get("DB_PASSWORD")
        database_url = os.environ.get("DATABASE_URL")

        if not db_password and not database_url:
            logger.warning("No DB credentials found. Database integration is disabled.")
            self.pool = None
            return

        self.pool = pg_pool.ThreadedConnectionPool(
            minconn=1,
            maxconn=10,
            host=db_host,
            port=db_port,
            dbname=db_name,
            user=db_user,
            password=db_password,
        )

        # Register pgvector type on a test connection so psycopg2 knows
        # how to serialise/deserialise vector columns.
        conn = self.pool.getconn()
        try:
            register_vector(conn)
        finally:
            self.pool.putconn(conn)

        logger.info(f"DB pool created → {db_host}:{db_port}/{db_name}")

    def get_conn(self):
        """Borrow a connection from the pool."""
        if not self.pool:
            raise RuntimeError("Database is not configured.")
        conn = self.pool.getconn()
        register_vector(conn)
        return conn

    def put_conn(self, conn):
        """Return a borrowed connection to the pool."""
        if self.pool:
            self.pool.putconn(conn)


# Singleton instance
vector_service = VectorService()
