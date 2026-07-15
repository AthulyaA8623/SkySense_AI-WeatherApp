"""
Gemini Service Module (powered by Gemini)

Configuration:
- Uses `GEMINI_API_KEY` from environment variables for authentication.

Models:
- Uses `gemini-2.5-flash` for intent analysis (`analyze_intent`) and insights.
- Uses `gemini-2.5-flash` for response generation (`generate_response`).
"""
import os
import json
import logging
import datetime
import zoneinfo
from google import genai
from google.genai import types

logger = logging.getLogger(__name__)

# Try to import system_prompt from the location we previously moved it to
try:
    from llm.system_prompt import get_system_prompt
except ImportError:
    def get_system_prompt() -> str:
        return "You are SkySense AI."

# ==============================================================================
# --- HYBRID IMPLEMENTATION (Groq for Text/Insights, Gemini for Voice) ---
# ==============================================================================
from groq import AsyncGroq

class GeminiService:
    def __init__(self):
        self.groq_api_key = os.environ.get("GROQ_API_KEY")
        self._groq_client = None

        self.gemini_api_key = os.environ.get("GEMINI_API_KEY")
        if not self.gemini_api_key:
            logger.warning("GeminiService initialized without GEMINI_API_KEY")
        
        self.gemini_client = genai.Client(api_key=self.gemini_api_key) if self.gemini_api_key else genai.Client()

    @property
    def client(self) -> AsyncGroq:
        if self._groq_client is None:
            if not self.groq_api_key:
                raise RuntimeError("GROQ_API_KEY is not set. Cannot create Groq client.")
            self._groq_client = AsyncGroq(api_key=self.groq_api_key)
        return self._groq_client

    async def analyze_intent(self, user_message: str, session_history: str = "", fallback_location: str | None = None) -> dict:
        try:
            intent_prompt = (
                "Analyze the following user message. Is it asking about weather, forecasts, climate, air quality, or environmental conditions? \n"
                "If yes, extract the city or location mentioned, and the timeframe they are asking about.\n"
                "Return ONLY a raw JSON object (no markdown, no code fences) with three fields:\n"
                "{\n"
                '  "isWeatherRelated": boolean,\n'
                '  "location": string or null (if no location is found, return null),\n'
                '  "timeframe": string (must be exactly "current" for today/now, or "future" for tomorrow/weekend/upcoming)\n'
                "}"
            )
            if fallback_location:
                intent_prompt += f"\n\n[APP CONTEXT]\nThe user is currently viewing weather for: {fallback_location}.\nIf the user asks a follow-up question without mentioning a city, treat it as a question about {fallback_location} and set location to \"{fallback_location}\". Set timeframe accordingly."
            if session_history:
                intent_prompt += f"\n\n[RECENT CONVERSATION HISTORY (for context)]\n{session_history}\n\nNote: Use the history to infer the topic and location if the user asks a follow-up question."
            intent_prompt += f'\n\nUser message (LATEST): "{user_message}"'

            chat_completion = await self.client.chat.completions.create(
                model="llama-3.3-70b-versatile",
                messages=[{"role": "system", "content": "You are a JSON-only intent classifier. Return only raw JSON, no markdown, no code fences."}, {"role": "user", "content": intent_prompt}],
                temperature=0.1,
                response_format={"type": "json_object"},
            )
            raw_text = chat_completion.choices[0].message.content.strip()
            if raw_text.startswith("```"):
                lines = raw_text.split('\n')
                if lines[0].startswith("```"): lines = lines[1:]
                if lines and lines[-1].startswith("```"): lines = lines[:-1]
                raw_text = "\n".join(lines).strip()
            logger.info(f"[GeminiService] analyzeIntent raw response: {raw_text}")
            return json.loads(raw_text)
        except Exception as e:
            logger.error(f"Error analyzing intent: {e}")
            return {"isWeatherRelated": True, "location": None}

    async def generate_response(self, user_message: str) -> str:
        try:
            now = datetime.datetime.now(tz=zoneinfo.ZoneInfo("Asia/Kolkata"))
            current_date = now.strftime("%A, %B %d, %Y")
            message_with_date = f"IMPORTANT: Today's date is {current_date}. Use this as the current date for all date-related questions.\n\nUser message: {user_message}"
            system_instruction = get_system_prompt()

            chat_completion = await self.client.chat.completions.create(
                model="llama-3.3-70b-versatile",
                messages=[{"role": "system", "content": system_instruction}, {"role": "user", "content": message_with_date}],
                temperature=0.7,
            )
            return chat_completion.choices[0].message.content
        except Exception as e:
            logger.error(f"Error generating response from Groq: {e}")
            error_msg = str(e)
            if "429" in error_msg: raise Exception("I have reached my API rate limit. Please try again in a moment!")
            raise Exception("Failed to generate AI response. Please try again later.")

    async def generate_forecast_insights(self, request) -> object:
        import json as _json
        from models.api_models import ForecastInsightsResponseData, ForecastInsight
        prompt = (
            f"You are a weather analyst AI. Given real weather data for {request.location}, generate exactly 4 short, helpful weather insight cards.\n\n"
            f"Weather data:\n- Temperature: {request.tempC}°C (feels like {request.feelsLikeC}°C)\n- Humidity: {request.humidity}%\n- UV Index: {request.uvIndex}\n- Wind: {request.windKph} km/h\n- Condition: {request.conditionText}\n- Chance of Rain: {request.chanceOfRain}%\n- Sunrise: {request.sunrise or 'N/A'}, Sunset: {request.sunset or 'N/A'}\n\n"
            "Return ONLY raw JSON (no markdown, no code fences) with exactly this structure:\n{\n"
            '  "comfortScore": {"title": "Comfort Score", "subtitle": "<score/100 + label>", "detail": "<1 sentence advice>"},\n'
            '  "solarPotential": {"title": "Solar Potential", "subtitle": "<Optimal window e.g. 9am-4pm>", "detail": "<1 sentence about solar generation>"},\n'
            '  "weatherEvent": {"title": "Weather Event Tracker", "subtitle": "<event name e.g. Approaching Rain>", "detail": "<1 sentence describing what to expect>"},\n'
            '  "uvAlert": {"title": "UV Alert", "subtitle": "<UV level e.g. UV Level: 8 (Very High)>", "detail": "<1 sentence safety advice>"}\n}'
        )
        try:
            chat_completion = await self.client.chat.completions.create(
                model="llama-3.3-70b-versatile",
                messages=[{"role": "system", "content": "You are a concise weather insight generator. Return only raw JSON."}, {"role": "user", "content": prompt}],
                temperature=0.4,
                response_format={"type": "json_object"},
            )
            raw = chat_completion.choices[0].message.content.strip()
            if raw.startswith("```"):
                lines = raw.split('\n')
                lines = lines[1:] if lines[0].startswith("```") else lines
                lines = lines[:-1] if lines and lines[-1].startswith("```") else lines
                raw = "\n".join(lines).strip()
            parsed = _json.loads(raw)
            def _to_insight(d: dict) -> ForecastInsight:
                return ForecastInsight(title=d.get("title", ""), subtitle=d.get("subtitle", ""), detail=d.get("detail", ""))
            return ForecastInsightsResponseData(comfortScore=_to_insight(parsed.get("comfortScore", {})), solarPotential=_to_insight(parsed.get("solarPotential", {})), weatherEvent=_to_insight(parsed.get("weatherEvent", {})), uvAlert=_to_insight(parsed.get("uvAlert", {})))
        except Exception as e:
            logger.error(f"Error generating forecast insights: {e}")
            return ForecastInsightsResponseData(comfortScore=ForecastInsight(title="Comfort Score", subtitle="N/A", detail="Could not generate insight at this time."), solarPotential=ForecastInsight(title="Solar Potential", subtitle="N/A", detail="Could not generate insight at this time."), weatherEvent=ForecastInsight(title="Weather Event Tracker", subtitle="Checking...", detail="Could not generate insight at this time."), uvAlert=ForecastInsight(title="UV Alert", subtitle="Check UV Index", detail="Could not generate insight at this time."))

    async def transcribe_audio(self, audio_bytes: bytes, mime_type: str = "audio/mp3") -> str:
        """
        Transcribes raw audio bytes to text using Gemini's multimodal capability.
        """
        try:
            response = await self.gemini_client.aio.models.generate_content(
                model='gemini-2.5-flash',
                contents=[
                    types.Part.from_bytes(data=audio_bytes, mime_type=mime_type),
                    "Please accurately transcribe the following audio into text. Output ONLY the transcription, without any extra commentary or formatting."
                ],
                config=types.GenerateContentConfig(
                    temperature=0.0
                )
            )
            return response.text.strip()
        except Exception as e:
            logger.error(f"Error transcribing audio with Gemini: {e}")
            raise Exception("Failed to transcribe audio. Please try again later.")


# Export a singleton instance
gemini_service = GeminiService()
