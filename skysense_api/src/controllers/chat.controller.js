const orchestrator = require('../orchestration/orchestrator');
const sessionService = require('../services/session.service');
const { successResponse } = require('../utils/apiResponse');

class ChatController {
  /**
   * Handles incoming chat messages from the Flutter client.
   */
  async sendMessage(req, res, next) {
    try {
      const { message, location, sessionId } = req.body;
      
      // Get conversation history for this session (if any)
      const sessionHistory = sessionService.getHistory(sessionId);

      // Route it through the new LangGraph Orchestrator with history
      const reply = await orchestrator.invoke(message, location, sessionHistory);
      
      // Save this turn to the session memory
      if (sessionId) {
        sessionService.saveTurn(sessionId, message, reply);
      }
      
      // Return the response back to Flutter
      return successResponse(res, { reply }, 'Message processed successfully');
    } catch (error) {
      // Pass the error to the global error middleware
      next(error);
    }
  }
}

module.exports = new ChatController();
