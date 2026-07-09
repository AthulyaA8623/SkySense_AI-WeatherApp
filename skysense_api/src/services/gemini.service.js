const { GoogleGenAI } = require('@google/genai');
const config = require('../config/env');
const getSystemPrompt = require('../llm/systemPrompt');
const logger = require('../utils/logger');

class GeminiService {
  constructor() {
    if (!config.geminiApiKey) {
      logger.warn('GeminiService initialized without API key');
    }
    this.ai = new GoogleGenAI({ apiKey: config.geminiApiKey });
  }

  /**
   * Analyzes the user's intent to determine if it's weather related and extracts the location.
   * @param {string} userMessage - The message from the user.
   * @param {string} sessionHistory - The recent conversation history.
   * @returns {Promise<{isWeatherRelated: boolean, location: string|null}>}
   */
  async analyzeIntent(userMessage, sessionHistory = '') {
    try {
      let intentPrompt = `Analyze the following user message. Is it asking about weather, forecasts, climate, air quality, or environmental conditions? 
If yes, extract the city or location mentioned.
Return ONLY a raw JSON object (no markdown, no code fences) with two fields:
{
  "isWeatherRelated": boolean,
  "location": string or null (if no location is found, return null)
}`;

      if (sessionHistory) {
        intentPrompt += `\n\n[RECENT CONVERSATION HISTORY (for context)]\n${sessionHistory}\n\nNote: Use the history to infer the location if the user asks a follow-up question like "What about tomorrow?".`;
      }
      
      intentPrompt += `\n\nUser message (LATEST): "${userMessage}"`;

      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: intentPrompt,
        config: {
          responseMimeType: 'application/json',
          temperature: 0.1,
        }
      });

      // Strip markdown code fences if Gemini wraps the JSON in ```json ... ```
      let rawText = response.text.trim();
      rawText = rawText.replace(/^```(?:json)?\s*/i, '').replace(/```\s*$/i, '').trim();

      logger.info(`[GeminiService] analyzeIntent raw response: ${rawText}`);
      return JSON.parse(rawText);
    } catch (error) {
      logger.error('Error analyzing intent:', error);
      // Fallback: assume it is weather related but we don't know the location
      return { isWeatherRelated: true, location: null };
    }
  }

  /**
   * Generates a response from the Gemini model.
   * @param {string} userMessage - The message from the user.
   * @returns {Promise<string>} The generated text response.
   */
  async generateResponse(userMessage) {
    try {
      // Get current date to prepend to message
      const now = new Date();
      const currentDate = now.toLocaleDateString('en-US', {
        weekday: 'long',
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        timeZone: 'Asia/Kolkata',
      });

      // Prepend date information to user message for reliability
      const messageWithDate = `IMPORTANT: Today's date is ${currentDate}. Use this as the current date for all date-related questions.\n\nUser message: ${userMessage}`;

      // We use gemini-2.5-flash as the standard fast text model
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: messageWithDate,
        config: {
          systemInstruction: getSystemPrompt(),
        }
      });

      return response.text;
    } catch (error) {
      logger.error('Error generating response from Gemini:', error);
      
      if (error.status === 429 || (error.message && error.message.includes('429'))) {
        throw new Error('I have reached my daily API limit. Please try again tomorrow or update the API key!');
      }
      
      throw new Error('Failed to generate AI response. Please try again later.');
    }
  }
}

module.exports = new GeminiService();
