const FormData = require('form-data');
const { successResponse } = require('../utils/apiResponse');

class TranscribeController {
  /**
   * Receives an audio file (multipart/form-data) from the Flutter client,
   * proxies it to the Python AI Microservice for Gemini transcription,
   * and returns the transcription text.
   */
  async transcribeAudio(req, res, next) {
    try {
      if (!req.file) {
        return res.status(400).json({ success: false, message: 'No audio file uploaded.' });
      }

      // Re-construct a multipart form using native FormData & Blob to forward to Python service
      const form = new global.FormData();
      const blob = new global.Blob([req.file.buffer], { type: req.file.mimetype || 'audio/ogg' });
      form.append('file', blob, req.file.originalname || 'audio.ogg');

      const response = await fetch('http://127.0.0.1:8000/ai/transcribe', {
        method: 'POST',
        body: form,
      });

      if (!response.ok) {
        throw new Error(`Python AI service returned status: ${response.status}`);
      }

      const data = await response.json();

      // Python returns: { "transcription": "..." }
      return successResponse(res, { transcription: data.transcription }, 'Audio transcribed successfully');
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new TranscribeController();
