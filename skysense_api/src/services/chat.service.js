const geminiService = require('./gemini.service');
const embeddingService = require('../rag/embedding.service');
const retrievalService = require('../rag/retrieval.service');
const weatherService = require('./weather.service');
const logger = require('../utils/logger');

// Keywords that suggest the user wants more than just "today"
const FORECAST_KEYWORDS = [
  'forecast', 'week', 'weekly', '7 day', '7-day', 'seven day',
  'tomorrow', 'next few days', 'upcoming', 'this week', 'coming days'
];

class ChatService {
  /**
   * Processes a user chat message through the AI model.
   * @param {string} message - The user's input message.
   * @returns {Promise<string>} The AI's response text.
   */
  async processMessage(message) {
    logger.info(`Processing chat message: "${message.substring(0, 50)}${message.length > 50 ? '...' : ''}"`);
    
    // 1. Analyze intent
    const intent = await geminiService.analyzeIntent(message);
    logger.info(`Intent analysis: ${JSON.stringify(intent)}`);

    if (!intent.isWeatherRelated) {
      return "I'm SkySense AI, and I specialize exclusively in weather, forecasts, climate, air quality, and environmental conditions. I cannot assist with other topics. How can I help you with the weather today?";
    }

    // 2. Fetch live weather data (if applicable)
    let weatherContext = '';
    if (intent.location) {
      // Detect if the user is asking for a multi-day forecast vs just "today"
      const lowerMsg = message.toLowerCase();
      const wantsForecast = FORECAST_KEYWORDS.some(kw => lowerMsg.includes(kw));
      // Your WeatherAPI plan supports up to 7 days, so request the full range
      // whenever the user's question implies anything beyond just "today".
      const daysToFetch = wantsForecast ? 7 : 2;

      try {
        weatherContext = await weatherService.getWeatherData(intent.location, daysToFetch);
      } catch (error) {
        logger.warn(`Could not fetch weather data: ${error.message}`);
        weatherContext = `Note: Could not retrieve live weather data for "${intent.location}". Reason: ${error.message}`;
      }
    }

    // 3. RAG Pipeline: Generate Embedding and Search DB
    let ragContext = '';
    try {
      if (process.env.DATABASE_URL) {
        logger.info('Performing semantic search in knowledge base...');
        const queryEmbedding = await embeddingService.generateEmbedding(message);
        
        // Retrieve top 3 relevant chunks
        const similarChunks = await retrievalService.searchSimilar(queryEmbedding, 3);
        
        if (similarChunks.length > 0) {
          // You can filter chunks by a similarity threshold if needed
          const chunksText = similarChunks.map((row, i) => `--- Chunk ${i+1} ---\n${row.content}`).join('\n\n');
          ragContext = `[WEATHER KNOWLEDGE BASE EXTRACTS]\n${chunksText}\n`;
        }
      }
    } catch (error) {
      logger.error('Error during RAG pipeline execution:', error);
      // Fail silently for RAG and just proceed with whatever context we have
    }

    // 4. Combine contexts with user message
    let enrichedMessage = '';
    
    if (weatherContext) enrichedMessage += `[LIVE WEATHER DATA]\n${weatherContext}\n\n`;
    if (ragContext) enrichedMessage += `${ragContext}\n`;
    
    enrichedMessage += `[USER QUESTION]\n${message}\n\nPlease answer the user's question using the provided context (if any). Be concise, natural, and helpful. You have access to up to a 7-day forecast when [LIVE WEATHER DATA] includes an "Upcoming Days Outlook" section — use it confidently. If the user asked for a forecast longer than what was actually provided above, tell them exactly how many days of data you have access to instead of guessing further ahead.`;
    
    // 5. Generate response
    const reply = await geminiService.generateResponse(enrichedMessage);
    
    logger.info('Successfully generated AI response.');
    return reply;
  }
}

module.exports = new ChatService();




// const geminiService = require('./gemini.service');
// const embeddingService = require('../rag/embedding.service');
// const retrievalService = require('../rag/retrieval.service');
// const weatherService = require('./weather.service');
// const logger = require('../utils/logger');

// class ChatService {
//   /**
//    * Processes a user chat message through the AI model.
//    * @param {string} message - The user's input message.
//    * @returns {Promise<string>} The AI's response text.
//    */
//   async processMessage(message) {
//     logger.info(`Processing chat message: "${message.substring(0, 50)}${message.length > 50 ? '...' : ''}"`);
    
//     // 1. Analyze intent
//     const intent = await geminiService.analyzeIntent(message);
//     logger.info(`Intent analysis: ${JSON.stringify(intent)}`);

//     if (!intent.isWeatherRelated) {
//       return "I'm SkySense AI, and I specialize exclusively in weather, forecasts, climate, air quality, and environmental conditions. I cannot assist with other topics. How can I help you with the weather today?";
//     }

//     // 2. Fetch live weather data (if applicable)
//     let weatherContext = '';
//     if (intent.location) {
//       try {
//         weatherContext = await weatherService.getWeatherData(intent.location);
//       } catch (error) {
//         logger.warn(`Could not fetch weather data: ${error.message}`);
//         weatherContext = `Note: Could not retrieve live weather data for "${intent.location}". Reason: ${error.message}`;
//       }
//     }

//     // 3. RAG Pipeline: Generate Embedding and Search DB
//     let ragContext = '';
//     try {
//       if (process.env.DATABASE_URL) {
//         logger.info('Performing semantic search in knowledge base...');
//         const queryEmbedding = await embeddingService.generateEmbedding(message);
        
//         // Retrieve top 3 relevant chunks
//         const similarChunks = await retrievalService.searchSimilar(queryEmbedding, 3);
        
//         if (similarChunks.length > 0) {
//           // You can filter chunks by a similarity threshold if needed
//           const chunksText = similarChunks.map((row, i) => `--- Chunk ${i+1} ---\n${row.content}`).join('\n\n');
//           ragContext = `[WEATHER KNOWLEDGE BASE EXTRACTS]\n${chunksText}\n`;
//         }
//       }
//     } catch (error) {
//       logger.error('Error during RAG pipeline execution:', error);
//       // Fail silently for RAG and just proceed with whatever context we have
//     }

//     // 4. Combine contexts with user message
//     let enrichedMessage = '';
    
//     if (weatherContext) enrichedMessage += `[LIVE WEATHER DATA]\n${weatherContext}\n\n`;
//     if (ragContext) enrichedMessage += `${ragContext}\n`;
    
//     enrichedMessage += `[USER QUESTION]\n${message}\n\nPlease answer the user's question using the provided context (if any). Be concise, natural, and helpful.`;
    
//     // 5. Generate response
//     const reply = await geminiService.generateResponse(enrichedMessage);
    
//     logger.info('Successfully generated AI response.');
//     return reply;
//   }
// }

// module.exports = new ChatService();
