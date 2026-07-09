const config = require('../config/env');
const logger = require('../utils/logger');

class WeatherService {
  constructor() {
    this.baseUrl = 'https://api.weatherapi.com/v1';
  }

  /**
   * Fetches weather data for a given location.
   * We use the 'forecast.json' endpoint to get current, forecast, and AQI in one go.
   * @param {string} location - City or location name.
   * @param {number} days - Number of forecast days to request (1-14, depending on your WeatherAPI plan).
   *   NOTE: WeatherAPI.com free tier caps this at 3. Paid plans support up to 14.
   * @returns {Promise<string>} Formatted weather data string.
   */
  async getWeatherData(location, days = 2) {
    if (!config.weatherApiKey || config.weatherApiKey === 'your_weatherapi_key_here') {
      logger.warn('WeatherAPI key is missing or invalid.');
      throw new Error('Weather API key is not configured.');
    }

    try {
      logger.info(`Fetching weather data for location: ${location} (days=${days})`);
      // aqi=yes gives us air quality data
      // alerts=yes gives us weather alerts (optional)
      const url = `${this.baseUrl}/forecast.json?key=${config.weatherApiKey}&q=${encodeURIComponent(location)}&days=${days}&aqi=yes&alerts=no`;
      
      const response = await fetch(url);
      
      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        logger.error(`WeatherAPI error: ${response.status} - ${JSON.stringify(errorData)}`);
        
        if (response.status === 400 && errorData.error?.code === 1006) {
          throw new Error(`Location "${location}" not found. Please try another city.`);
        } else if (response.status === 400 && errorData.error?.code === 9999) {
          throw new Error('Requested forecast range exceeds your plan limit.');
        } else if (response.status === 403) {
          throw new Error('Weather API key is invalid or quota exceeded.');
        } else {
          throw new Error('Failed to fetch weather data. Please try again later.');
        }
      }

      const data = await response.json();
      return this.formatWeatherData(data);
    } catch (error) {
      logger.error('Error in getWeatherData:', error);
      throw error;
    }
  }

  /**
   * Formats the raw WeatherAPI response into a readable string for the LLM.
   * Includes today's detailed conditions plus a multi-day outlook summary
   * for any additional forecast days returned.
   */
  formatWeatherData(data) {
    const { location, current, forecast } = data;
    const forecastDays = forecast?.forecastday || [];
    
    let summary = `Live Weather Data for ${location.name}, ${location.region ? location.region + ', ' : ''}${location.country}:\n\n`;
    
    // Current conditions
    summary += `Current Conditions:\n`;
    summary += `- Temperature: ${current.temp_c}°C (${current.temp_f}°F)\n`;
    summary += `- Condition: ${current.condition.text}\n`;
    summary += `- Feels Like: ${current.feelslike_c}°C (${current.feelslike_f}°F)\n`;
    summary += `- Wind: ${current.wind_kph} kph, Direction: ${current.wind_dir}\n`;
    summary += `- Humidity: ${current.humidity}%\n`;
    summary += `- Precipitation: ${current.precip_mm} mm\n`;
    summary += `- UV Index: ${current.uv}\n`;
    summary += `- Visibility: ${current.vis_km} km\n`;
    summary += `- Pressure: ${current.pressure_mb} mb\n\n`;

    // Air Quality
    if (current.air_quality) {
      summary += `Air Quality:\n`;
      summary += `- PM2.5: ${current.air_quality.pm2_5 ? current.air_quality.pm2_5.toFixed(1) : 'N/A'}\n`;
      summary += `- PM10: ${current.air_quality.pm10 ? current.air_quality.pm10.toFixed(1) : 'N/A'}\n`;
      summary += `- US EPA Index: ${current.air_quality['us-epa-index']} (1=Good, 2=Moderate, 3=Unhealthy for sensitive, 4=Unhealthy, 5=Very Unhealthy, 6=Hazardous)\n\n`;
    }

    const today = forecastDays[0];

    // Astronomy (Sunrise/Sunset) - Use today's forecast
    if (today && today.astro) {
      summary += `Astronomy (Today):\n`;
      summary += `- Sunrise: ${today.astro.sunrise}\n`;
      summary += `- Sunset: ${today.astro.sunset}\n\n`;
    }
    
    // Today's detailed forecast
    if (today && today.day) {
      summary += `Forecast (Today):\n`;
      summary += `- Max Temp: ${today.day.maxtemp_c}°C (${today.day.maxtemp_f}°F)\n`;
      summary += `- Min Temp: ${today.day.mintemp_c}°C (${today.day.mintemp_f}°F)\n`;
      summary += `- Condition: ${today.day.condition.text}\n`;
      summary += `- Chance of Rain: ${today.day.daily_chance_of_rain}%\n\n`;
      
      // Hourly Rain Forecast (only include hours where rain is expected to save tokens)
      if (today.hour && today.day.daily_chance_of_rain > 0) {
        summary += `Expected Rain Schedule (Today):\n`;
        let rainExpected = false;
        today.hour.forEach(hour => {
          if (hour.chance_of_rain > 20 || (hour.condition.text.toLowerCase().includes('rain'))) {
            const time = hour.time.split(' ')[1]; // Extract just the time part e.g., "14:00"
            summary += `- ${time}: ${hour.condition.text} (${hour.chance_of_rain}% chance)\n`;
            rainExpected = true;
          }
        });
        if (!rainExpected) {
          summary += `- Rain is possible but no specific highly-likely hour was identified.\n`;
        }
        summary += '\n';
      }
    }

    // Multi-day outlook (day 2 onward) — kept compact to save tokens
    const upcomingDays = forecastDays.slice(1);
    if (upcomingDays.length > 0) {
      summary += `Upcoming Days Outlook:\n`;
      upcomingDays.forEach(d => {
        summary += `- ${d.date}: ${d.day.condition.text}, Max ${d.day.maxtemp_c}°C / Min ${d.day.mintemp_c}°C, Rain chance ${d.day.daily_chance_of_rain}%, UV ${d.day.uv}\n`;
      });
      summary += '\n';
      summary += `Note: This outlook covers ${forecastDays.length} day(s) total (today + ${upcomingDays.length} upcoming day(s)), based on current API plan limits.\n\n`;
    }

    return summary;
  }
}

module.exports = new WeatherService();


// const config = require('../config/env');
// const logger = require('../utils/logger');

// class WeatherService {
//   constructor() {
//     this.baseUrl = 'https://api.weatherapi.com/v1';
//   }

//   /**
//    * Fetches weather data for a given location.
//    * We use the 'forecast.json' endpoint to get current, forecast, and AQI in one go.
//    * @param {string} location - City or location name.
//    * @returns {Promise<string>} Formatted weather data string.
//    */
//   async getWeatherData(location) {
//     if (!config.weatherApiKey || config.weatherApiKey === 'your_weatherapi_key_here') {
//       logger.warn('WeatherAPI key is missing or invalid.');
//       throw new Error('Weather API key is not configured.');
//     }

//     try {
//       logger.info(`Fetching weather data for location: ${location}`);
//       // aqi=yes gives us air quality data
//       // alerts=yes gives us weather alerts (optional)
//       // days=2 gives us today and tomorrow
//       const url = `${this.baseUrl}/forecast.json?key=${config.weatherApiKey}&q=${encodeURIComponent(location)}&days=2&aqi=yes&alerts=no`;
      
//       const response = await fetch(url);
      
//       if (!response.ok) {
//         const errorData = await response.json().catch(() => ({}));
//         logger.error(`WeatherAPI error: ${response.status} - ${JSON.stringify(errorData)}`);
        
//         if (response.status === 400 && errorData.error?.code === 1006) {
//           throw new Error(`Location "${location}" not found. Please try another city.`);
//         } else if (response.status === 403) {
//           throw new Error('Weather API key is invalid or quota exceeded.');
//         } else {
//           throw new Error('Failed to fetch weather data. Please try again later.');
//         }
//       }

//       const data = await response.json();
//       return this.formatWeatherData(data);
//     } catch (error) {
//       logger.error('Error in getWeatherData:', error);
//       throw error;
//     }
//   }

//   /**
//    * Formats the raw WeatherAPI response into a readable string for the LLM.
//    */
//   formatWeatherData(data) {
//     const { location, current, forecast } = data;
    
//     let summary = `Live Weather Data for ${location.name}, ${location.region ? location.region + ', ' : ''}${location.country}:\n\n`;
    
//     // Current conditions
//     summary += `Current Conditions:\n`;
//     summary += `- Temperature: ${current.temp_c}°C (${current.temp_f}°F)\n`;
//     summary += `- Condition: ${current.condition.text}\n`;
//     summary += `- Feels Like: ${current.feelslike_c}°C (${current.feelslike_f}°F)\n`;
//     summary += `- Wind: ${current.wind_kph} kph, Direction: ${current.wind_dir}\n`;
//     summary += `- Humidity: ${current.humidity}%\n`;
//     summary += `- Precipitation: ${current.precip_mm} mm\n`;
//     summary += `- UV Index: ${current.uv}\n`;
//     summary += `- Visibility: ${current.vis_km} km\n`;
//     summary += `- Pressure: ${current.pressure_mb} mb\n\n`;

//     // Air Quality
//     if (current.air_quality) {
//       summary += `Air Quality:\n`;
//       summary += `- PM2.5: ${current.air_quality.pm2_5 ? current.air_quality.pm2_5.toFixed(1) : 'N/A'}\n`;
//       summary += `- PM10: ${current.air_quality.pm10 ? current.air_quality.pm10.toFixed(1) : 'N/A'}\n`;
//       summary += `- US EPA Index: ${current.air_quality['us-epa-index']} (1=Good, 2=Moderate, 3=Unhealthy for sensitive, 4=Unhealthy, 5=Very Unhealthy, 6=Hazardous)\n\n`;
//     }

//     // Astronomy (Sunrise/Sunset) - Use today's forecast
//     const today = forecast?.forecastday?.[0];
//     if (today && today.astro) {
//       summary += `Astronomy (Today):\n`;
//       summary += `- Sunrise: ${today.astro.sunrise}\n`;
//       summary += `- Sunset: ${today.astro.sunset}\n\n`;
//     }
    
//     // Forecast
//     if (today && today.day) {
//       summary += `Forecast (Today):\n`;
//       summary += `- Max Temp: ${today.day.maxtemp_c}°C (${today.day.maxtemp_f}°F)\n`;
//       summary += `- Min Temp: ${today.day.mintemp_c}°C (${today.day.mintemp_f}°F)\n`;
//       summary += `- Condition: ${today.day.condition.text}\n`;
//       summary += `- Chance of Rain: ${today.day.daily_chance_of_rain}%\n\n`;
      
//       // Hourly Rain Forecast (only include hours where rain is expected to save tokens)
//       if (today.hour && today.day.daily_chance_of_rain > 0) {
//         summary += `Expected Rain Schedule:\n`;
//         let rainExpected = false;
//         today.hour.forEach(hour => {
//           if (hour.chance_of_rain > 20 || (hour.condition.text.toLowerCase().includes('rain'))) {
//             const time = hour.time.split(' ')[1]; // Extract just the time part e.g., "14:00"
//             summary += `- ${time}: ${hour.condition.text} (${hour.chance_of_rain}% chance)\n`;
//             rainExpected = true;
//           }
//         });
//         if (!rainExpected) {
//           summary += `- Rain is possible but no specific highly-likely hour was identified.\n`;
//         }
//         summary += '\n';
//       }
//     }

//     return summary;
//   }
// }

// module.exports = new WeatherService();
