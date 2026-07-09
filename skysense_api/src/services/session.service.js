const logger = require('../utils/logger');

class SessionService {
  constructor() {
    // Map to store sessions: Map<sessionId, { history: Array, lastActive: number }>
    this.sessions = new Map();
    // 30 minutes session timeout
    this.SESSION_TIMEOUT_MS = 30 * 60 * 1000;
    // Keep max 6 messages (3 turns) to save tokens
    this.MAX_HISTORY_LENGTH = 6;

    // Run cleanup every 5 minutes
    setInterval(() => this.cleanupSessions(), 5 * 60 * 1000);
  }

  /**
   * Get formatted conversation history for a given session.
   * @param {string} sessionId
   * @returns {string} Formatted history string
   */
  getHistory(sessionId) {
    if (!sessionId || !this.sessions.has(sessionId)) return '';
    
    const session = this.sessions.get(sessionId);
    session.lastActive = Date.now(); // update activity
    
    if (session.history.length === 0) return '';
    
    return session.history
      .map(msg => `${msg.role.toUpperCase()}: ${msg.text}`)
      .join('\n\n');
  }

  /**
   * Save a turn (user message + assistant response) to the session history.
   * @param {string} sessionId
   * @param {string} userText
   * @param {string} assistantText
   */
  saveTurn(sessionId, userText, assistantText) {
    if (!sessionId) return;

    if (!this.sessions.has(sessionId)) {
      this.sessions.set(sessionId, {
        history: [],
        lastActive: Date.now()
      });
      logger.info(`[SessionService] Created new session: ${sessionId}`);
    }

    const session = this.sessions.get(sessionId);
    session.lastActive = Date.now();

    session.history.push({ role: 'user', text: userText });
    session.history.push({ role: 'assistant', text: assistantText });

    // Prune history to MAX_HISTORY_LENGTH
    if (session.history.length > this.MAX_HISTORY_LENGTH) {
      session.history = session.history.slice(-this.MAX_HISTORY_LENGTH);
    }
  }

  /**
   * Automatically removes sessions that have exceeded the timeout limit.
   */
  cleanupSessions() {
    const now = Date.now();
    for (const [sessionId, sessionData] of this.sessions.entries()) {
      if (now - sessionData.lastActive > this.SESSION_TIMEOUT_MS) {
        this.sessions.delete(sessionId);
        logger.info(`[SessionService] Expired inactive session: ${sessionId}`);
      }
    }
  }
}

module.exports = new SessionService();
