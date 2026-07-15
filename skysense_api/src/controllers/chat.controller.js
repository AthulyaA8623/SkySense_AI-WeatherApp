const { successResponse } = require('../utils/apiResponse');

class ChatController {
  /**
   * Handles incoming chat messages from the Flutter client and proxies them
   * to the Python AI Microservice.
   */
  async sendMessage(req, res, next) {
    try {
      const { message, location, sessionId } = req.body;
      
      // Proxy the request to the Python AI Engine
      const response = await fetch('http://127.0.0.1:8000/ai/chat', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          message,
          location,
          sessionId
        })
      });

      if (!response.ok) {
        throw new Error(`Python AI service returned status: ${response.status}`);
      }

      const data = await response.json();
      
      // Return the response back to Flutter
      return successResponse(res, { reply: data.reply }, 'Message processed successfully');
    } catch (error) {
      // Pass the error to the global error middleware
      next(error);
    }
  }
}

module.exports = new ChatController();
