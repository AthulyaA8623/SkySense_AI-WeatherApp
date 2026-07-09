/**
 * =============================================================
 * FILE:    src/orchestration/graph/nodes/fetchWeather.node.js
 * PURPOSE: Node - Live Weather API Fetching
 * =============================================================
 * This node runs ONLY if the intent analysis found a specific
 * location. It calls the external weather API to get current
 * data for that location, and populates the 'weatherContext'
 * in the graph state.
 * =============================================================
 */
const weatherService = require('../../../services/weather.service');
const logger = require('../../../utils/logger');

/**
 * Node: fetchWeather
 * Fetches real-time weather data based on the location found in the intent.
 */
async function fetchWeatherNode(state) {
  const resolvedLocation = state.intent.location || state.fallbackLocation;
  logger.info(`[Graph Node: fetchWeather] Fetching data for location: ${resolvedLocation}`);
  
  let weatherContext = '';
  try {
    weatherContext = await weatherService.getWeatherData(resolvedLocation);
  } catch (error) {
    logger.warn(`[Graph Node: fetchWeather] Error: ${error.message}`);
    weatherContext = `Note: Could not retrieve live weather data for "${resolvedLocation}". Reason: ${error.message}`;
  }

  return { weatherContext };
}

module.exports = fetchWeatherNode;
