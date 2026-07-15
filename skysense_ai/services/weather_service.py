"""
FILE: skysense_ai/services/weather_service.py
PURPOSE: Service for fetching live weather data from WeatherAPI.com.

Fetches current conditions, forecast, air quality, astronomy,
and hourly rain schedule using the /forecast.json endpoint.
"""

import os
import logging
import urllib.parse
import urllib.request
import json
import time

logger = logging.getLogger(__name__)

BASE_URL = "https://api.weatherapi.com/v1"


class WeatherService:
    def __init__(self):
        self.api_key = os.environ.get("WEATHER_API_KEY", "")
        self._cache = {}  # { cache_key: {"time": timestamp, "data": dict} }
        self._cache_ttl = 300  # 5 minutes

    def get_weather_data(self, location: str, timeframe: str = "current", days: int = 7) -> str:
        """
        Fetches weather data for a given location, utilizing an in-memory cache.
        Formats the output based on the requested timeframe.
        """
        if not self.api_key or self.api_key == "your_weatherapi_key_here":
            logger.warning("WeatherAPI key is missing or invalid.")
            raise ValueError("Weather API key is not configured.")

        # Clean location for cache key
        cache_key = f"{location.strip().lower()}_{days}"
        now = time.time()

        if cache_key in self._cache:
            entry = self._cache[cache_key]
            if now - entry["time"] < self._cache_ttl:
                logger.info(f"[WeatherService] Cache HIT for {cache_key}")
                return self._format_weather_data(entry["data"], timeframe)

        logger.info(f"[WeatherService] Fetching from API: location={location}, days={days}")

        encoded_location = urllib.parse.quote(location)
        url = (
            f"{BASE_URL}/forecast.json"
            f"?key={self.api_key}"
            f"&q={encoded_location}"
            f"&days={days}"
            f"&aqi=yes"
            f"&alerts=no"
        )

        try:
            with urllib.request.urlopen(url) as resp:
                raw = resp.read().decode("utf-8")
                data = json.loads(raw)
                
                # Cache the raw response data
                self._cache[cache_key] = {"time": now, "data": data}
                
                return self._format_weather_data(data, timeframe)
        except urllib.error.HTTPError as e:
            body = {}
            try:
                body = json.loads(e.read().decode("utf-8"))
            except Exception:
                pass

            logger.error(f"WeatherAPI error: {e.code} – {body}")
            error_code = body.get("error", {}).get("code")

            if e.code == 400 and error_code == 1006:
                raise ValueError(f'Location "{location}" not found. Please try another city.')
            elif e.code == 400 and error_code == 9999:
                raise ValueError("Requested forecast range exceeds your plan limit.")
            elif e.code == 403:
                raise ValueError("Weather API key is invalid or quota exceeded.")
            else:
                raise RuntimeError("Failed to fetch weather data. Please try again later.")
        except Exception as e:
            logger.error(f"Error in get_weather_data: {e}")
            raise

    def _format_weather_data(self, data: dict, timeframe: str) -> str:
        """
        Formats the raw WeatherAPI response into a readable string for the LLM.
        Only includes multi-day outlook if timeframe is 'future'.
        """
        loc = data.get("location", {})
        current = data.get("current", {})
        forecast_days = data.get("forecast", {}).get("forecastday", [])

        region = f"{loc.get('region')}, " if loc.get("region") else ""
        summary = f"Live Weather Data for {loc.get('name')}, {region}{loc.get('country')}:\n\n"

        # ── Current conditions ──────────────────────────────────────────────
        summary += "Current Conditions:\n"
        summary += f"- Temperature: {current.get('temp_c')}°C ({current.get('temp_f')}°F)\n"
        summary += f"- Condition: {current.get('condition', {}).get('text')}\n"
        summary += f"- Feels Like: {current.get('feelslike_c')}°C ({current.get('feelslike_f')}°F)\n"
        summary += f"- Wind: {current.get('wind_kph')} kph, Direction: {current.get('wind_dir')}\n"
        summary += f"- Humidity: {current.get('humidity')}%\n"
        summary += f"- Precipitation: {current.get('precip_mm')} mm\n"
        summary += f"- UV Index: {current.get('uv')}\n"
        summary += f"- Visibility: {current.get('vis_km')} km\n"
        summary += f"- Pressure: {current.get('pressure_mb')} mb\n\n"

        # ── Air Quality ─────────────────────────────────────────────────────
        aqi = current.get("air_quality")
        if aqi:
            pm25 = f"{aqi['pm2_5']:.1f}" if aqi.get("pm2_5") is not None else "N/A"
            pm10 = f"{aqi['pm10']:.1f}" if aqi.get("pm10") is not None else "N/A"
            summary += "Air Quality:\n"
            summary += f"- PM2.5: {pm25}\n"
            summary += f"- PM10: {pm10}\n"
            summary += (
                f"- US EPA Index: {aqi.get('us-epa-index')} "
                "(1=Good, 2=Moderate, 3=Unhealthy for sensitive, "
                "4=Unhealthy, 5=Very Unhealthy, 6=Hazardous)\n\n"
            )

        today = forecast_days[0] if forecast_days else None

        # ── Astronomy ───────────────────────────────────────────────────────
        if today and today.get("astro"):
            summary += "Astronomy (Today):\n"
            summary += f"- Sunrise: {today['astro'].get('sunrise')}\n"
            summary += f"- Sunset: {today['astro'].get('sunset')}\n\n"

        # ── Today's detailed forecast ────────────────────────────────────────
        if today and today.get("day"):
            day = today["day"]
            summary += "Forecast (Today):\n"
            summary += f"- Max Temp: {day.get('maxtemp_c')}°C ({day.get('maxtemp_f')}°F)\n"
            summary += f"- Min Temp: {day.get('mintemp_c')}°C ({day.get('mintemp_f')}°F)\n"
            summary += f"- Condition: {day.get('condition', {}).get('text')}\n"
            summary += f"- Chance of Rain: {day.get('daily_chance_of_rain')}%\n\n"

            # Hourly rain schedule (only when rain is expected)
            hours = today.get("hour", [])
            if hours and (day.get("daily_chance_of_rain", 0) > 0):
                summary += "Expected Rain Schedule (Today):\n"
                rain_expected = False
                for hour in hours:
                    if hour.get("chance_of_rain", 0) > 20 or "rain" in hour.get("condition", {}).get("text", "").lower():
                        time_part = hour.get("time", "").split(" ")[-1]
                        summary += f"- {time_part}: {hour['condition']['text']} ({hour['chance_of_rain']}% chance)\n"
                        rain_expected = True
                if not rain_expected:
                    summary += "- Rain is possible but no specific highly-likely hour was identified.\n"
                summary += "\n"

        # ── Multi-day outlook ────────────────────────────────────────────────
        upcoming = forecast_days[1:]
        if upcoming and timeframe == "future":
            summary += "Upcoming Days Outlook:\n"
            for d in upcoming:
                day_data = d.get("day", {})
                summary += (
                    f"- {d.get('date')}: {day_data.get('condition', {}).get('text')}, "
                    f"Max {day_data.get('maxtemp_c')}°C / Min {day_data.get('mintemp_c')}°C, "
                    f"Rain chance {day_data.get('daily_chance_of_rain')}%, UV {day_data.get('uv')}\n"
                )
            summary += "\n"
            summary += (
                f"Note: This outlook covers {len(forecast_days)} day(s) total "
                f"(today + {len(upcoming)} upcoming day(s)), based on current API plan limits.\n\n"
            )
        elif upcoming:
            summary += "[NOTE: Future forecast days omitted to save tokens because user asked about current conditions.]\n\n"

        return summary


# Singleton instance
weather_service = WeatherService()
