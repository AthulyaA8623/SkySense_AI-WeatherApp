"""
FILE: skysense_ai/memory/session_manager.py
PURPOSE: Lightweight In-Memory Session Manager

Provides temporary conversation memory for active chat sessions.
No database, Redis, or persistent storage is used.

Design:
- Sessions are stored in a plain Python dict (fast O(1) lookups).
- Each session holds the conversation history and a last-accessed timestamp.
- A configurable TTL automatically expires idle sessions.
- asyncio.Lock ensures thread-safety under FastAPI's async event loop.
- Modular design: swap the _store dict for Redis/DB without touching callers.
"""

import asyncio
import logging
import time
from dataclasses import dataclass, field
from typing import Optional

logger = logging.getLogger(__name__)

# Default TTL: 30 minutes of inactivity before a session is purged.
DEFAULT_TTL_SECONDS: int = 30 * 60

# Maximum number of past turns to keep per session (keeps prompts lean).
MAX_HISTORY_TURNS: int = 6


@dataclass
class Session:
    """Represents one active chat session."""
    session_id: str
    # Each turn is a dict: {"role": "user"|"assistant", "content": "..."}
    history: list[dict] = field(default_factory=list)
    last_accessed: float = field(default_factory=time.time)


class SessionManager:
    """
    Manages all active in-memory chat sessions.

    Public Interface
    ----------------
    get_or_create(session_id)  -> Session
    get_history_str(session_id) -> str   (formatted for the LLM prompt)
    append_turn(session_id, role, content)
    delete_session(session_id)
    clear_expired()            -> int    (number of sessions removed)
    """

    def __init__(self, ttl_seconds: int = DEFAULT_TTL_SECONDS):
        self._store: dict[str, Session] = {}
        self._lock = asyncio.Lock()
        self._ttl = ttl_seconds

    # ──────────────────────────────────────────────────────────────────────
    # Core Operations
    # ──────────────────────────────────────────────────────────────────────

    async def get_or_create(self, session_id: str) -> Session:
        """
        Returns the existing session or creates a new one.
        Refreshes the last_accessed timestamp on every access.
        """
        async with self._lock:
            if session_id not in self._store:
                self._store[session_id] = Session(session_id=session_id)
                logger.info(f"[SessionManager] Created new session: {session_id}")
            session = self._store[session_id]
            session.last_accessed = time.time()
            return session

    async def get_history_str(self, session_id: Optional[str]) -> str:
        """
        Returns the conversation history formatted as a plain string
        ready to be injected into the LLM prompt.

        Returns an empty string if the session does not exist yet.
        """
        if not session_id:
            return ""

        async with self._lock:
            session = self._store.get(session_id)
            if not session or not session.history:
                return ""
            # Keep only the last MAX_HISTORY_TURNS turns
            recent = session.history[-MAX_HISTORY_TURNS:]
            lines = []
            for turn in recent:
                role = "User" if turn["role"] == "user" else "Assistant"
                lines.append(f"{role}: {turn['content']}")
            return "\n".join(lines)

    async def append_turn(
        self,
        session_id: str,
        role: str,   # "user" or "assistant"
        content: str,
    ) -> None:
        """
        Appends a single message turn to the session history.
        Automatically creates the session if it doesn't exist yet.
        """
        async with self._lock:
            if session_id not in self._store:
                self._store[session_id] = Session(session_id=session_id)
            session = self._store[session_id]
            session.history.append({"role": role, "content": content})
            session.last_accessed = time.time()

    async def delete_session(self, session_id: str) -> None:
        """Explicitly deletes a session (e.g. user closes chat)."""
        async with self._lock:
            if session_id in self._store:
                del self._store[session_id]
                logger.info(f"[SessionManager] Deleted session: {session_id}")

    async def clear_expired(self) -> int:
        """
        Removes all sessions that have been idle longer than TTL.
        Returns the number of sessions removed.
        """
        now = time.time()
        async with self._lock:
            expired = [
                sid for sid, sess in self._store.items()
                if (now - sess.last_accessed) > self._ttl
            ]
            for sid in expired:
                del self._store[sid]

        if expired:
            logger.info(
                f"[SessionManager] Cleared {len(expired)} expired session(s): {expired}"
            )
        return len(expired)

    # ──────────────────────────────────────────────────────────────────────
    # Introspection (useful for debugging)
    # ──────────────────────────────────────────────────────────────────────

    async def active_session_count(self) -> int:
        async with self._lock:
            return len(self._store)


# Singleton instance — import this everywhere.
session_manager = SessionManager(ttl_seconds=DEFAULT_TTL_SECONDS)
