"""
Gemini Service Module (powered by Gemini)

Configuration:
- Uses `GEMINI_API_KEY` from environment variables for authentication.

Models:
- Uses `gemini-2.5-flash` for intent analysis (`analyze_intent`) and insights.
- Uses `gemini-2.5-flash` for response generation (`generate_response`).
- Uses `gemini-2.5-flash-native-audio-latest` Live API for real-time voice transcription.
"""
import os
import json
import asyncio
import logging
import datetime
import zoneinfo
from typing import AsyncGenerator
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
                    "Please accurately transcribe the following audio into English text. Output ONLY the transcription in English, without any extra commentary or formatting."
                ],
                config=types.GenerateContentConfig(
                    temperature=0.0
                )
            )
            return response.text.strip()
        except Exception as e:
            logger.error(f"Error transcribing audio with Gemini: {e}")
            raise Exception("Failed to transcribe audio. Please try again later.")

    async def transcribe_audio_stream(
        self,
        audio_queue: asyncio.Queue,
        mime_type: str = "audio/pcm;rate=16000",
        language_code: str = "en-IN",
    ) -> AsyncGenerator[str, None]:
        """
        Real-time streaming transcription using the Gemini Live API.

        Model:      gemini-2.5-flash-native-audio-latest
        Modality:   AUDIO (required by this model)

        [language_code] is a BCP-47 tag (e.g. 'en-IN', 'ta-IN', 'hi-IN') chosen
        by the user in the Flutter UI. It is sent as the sole language_hint so
        Gemini does not try to auto-detect and misfire.

        Transcription is returned via server_content.input_transcription.text.
        """
        # Map BCP-47 codes to human-readable script descriptions for the system prompt
        _SCRIPT_MAP = {
            "en-US": "English using the Latin alphabet (A–Z)",
            "en-IN": "English using the Latin alphabet (A–Z)",
            "hi-IN": "Hindi using Devanagari script",
            "ta-IN": "Tamil using Tamil script",
            "te-IN": "Telugu using Telugu script",
            "kn-IN": "Kannada using Kannada script",
            "ml-IN": "Malayalam using Malayalam script",
            "mr-IN": "Marathi using Devanagari script",
            "bn-IN": "Bengali using Bengali script",
            "pa-IN": "Punjabi using Gurmukhi script",
            "ar":    "Arabic using Arabic script",
            "fr-FR": "French using the Latin alphabet",
            "de-DE": "German using the Latin alphabet",
            "es-ES": "Spanish using the Latin alphabet",
            "zh":    "Chinese using Chinese script",
            "ja":    "Japanese using Japanese script",
        }
        script_desc = _SCRIPT_MAP.get(language_code, f"the correct native script for language code {language_code}")

        # Configure dynamic hints and instruction for auto-detection
        if language_code == "auto":
            # Enable auto-detection with broad hints for Indian and standard languages
            hints = ["en-US", "en-IN", "hi-IN", "ta-IN", "ar", "fr-FR"]
            system_inst = (
                "You are a real-time speech-to-text transcription engine. "
                "STEP 1 — Detect the language being spoken. Listen carefully to the actual words. "
                "STEP 2 — Transcribe ONLY in the native script of the detected language. "
                "Rules you must never break: "
                "- English speech → Latin alphabet (A-Z) ONLY. Never write English words in Devanagari, Tamil, Arabic, or any other script. "
                "- Hindi speech → Devanagari script ONLY. "
                "- Tamil speech → Tamil script ONLY. "
                "- Arabic speech → Arabic script ONLY. "
                "- Any other language → its own correct native writing system. "
                "- NEVER transliterate or translate. Transcribe exactly what was spoken in the correct script. "
                "- NEVER mix scripts. If a sentence is English, the entire output is Latin. "
                "Output only the transcription. No labels, no explanations."
            )
        else:
            hints = [language_code]
            system_inst = (
                f"You are a real-time speech-to-text transcription engine. "
                f"The user is speaking {script_desc}. "
                f"Transcribe ONLY in {script_desc}. "
                f"Do not translate, summarize, or add any explanation. "
                f"Output only the transcription."
            )

        try:
            logger.info(f"Opening Gemini Live session (language: {language_code})...")
            config = types.LiveConnectConfig(
                # Only AUDIO modality is supported by the native-audio model
                response_modalities=["AUDIO"],
                # Input audio config with language hints
                input_audio_transcription=types.AudioTranscriptionConfig(
                    language_hints=types.LanguageHints(
                        language_codes=hints
                    )
                ),
                # Increase silence duration before VAD commits end-of-speech
                # to 30 seconds, so the user can pause without session cutting off
                realtime_input_config=types.RealtimeInputConfig(
                    automatic_activity_detection=types.AutomaticActivityDetection(
                        silence_duration_ms=30000
                    )
                ),
                system_instruction=system_inst,
            )
            async with self.gemini_client.aio.live.connect(
                model="gemini-2.5-flash-native-audio-latest",
                config=config,
            ) as session:
                logger.info("Gemini Live session opened successfully.")

                # Set when the user explicitly stops (END sentinel arrives).
                # Distinguishes a natural VAD pause from an intentional stop.
                stop_event = asyncio.Event()

                async def _send_audio():
                    """Reads from the queue and forwards audio chunks to Gemini."""
                    sent_any = False
                    while True:
                        chunk = await audio_queue.get()
                        if chunk is None:  # Sentinel: caller signalled end of stream
                            logger.info("Streaming transcription: end-of-stream sentinel received.")
                            if sent_any:
                                await session.send_realtime_input(audio_stream_end=True)
                            stop_event.set()  # Mark that the user has explicitly stopped
                            break
                        # Send raw PCM audio chunk as realtime input
                        await session.send_realtime_input(
                            media=types.Blob(data=chunk, mime_type=mime_type)
                        )
                        sent_any = True

                # Run the audio sender concurrently with the token receiver
                sender_task = asyncio.create_task(_send_audio())

                try:
                    async for response in session.receive():
                        sc = response.server_content
                        if sc is None:
                            continue

                        # input_transcription: live text of what the USER is saying
                        if sc.input_transcription and sc.input_transcription.text:
                            token = sc.input_transcription.text
                            logger.debug(f"Transcription token: {token!r}")
                            yield token

                        # Only exit on turn_complete AFTER the user has explicitly stopped.
                        # Without this guard, Gemini's VAD cuts the session during pauses.
                        if getattr(sc, "turn_complete", False):
                            if stop_event.is_set():
                                logger.info("Streaming transcription: turn complete after user stop.")
                                break
                            else:
                                logger.debug(
                                    "Streaming transcription: VAD turn_complete received "
                                    "(user still recording — ignoring to allow continuous speech)."
                                )

                finally:
                    sender_task.cancel()
                    try:
                        await sender_task
                    except asyncio.CancelledError:
                        pass

        except Exception as e:
            logger.error(f"Error in streaming transcription session: {e}")
            raise Exception("Streaming transcription failed. Please try again.") from e

    async def translate_to_english(self, text: str) -> str:
        """
        Translates the input text to English.
        If it is already in English, returns it exactly as is.
        """
        if not text.strip():
            return ""
        try:
            response = await self.gemini_client.aio.models.generate_content(
                model="gemini-2.5-flash",
                contents=[
                    "You are a professional translator. Translate the following text into English. "
                    "If the text is already in English, return it exactly as is without changes. "
                    "Output ONLY the translation, with no explanation, intro, or markdown formatting.\n\n"
                    f"Text: {text}"
                ],
                config=types.GenerateContentConfig(
                    temperature=0.0
                )
            )
            return response.text.strip()
        except Exception as e:
            logger.error(f"Error translating text to English: {e}")
            return text  # Fallback to original text on error

    # English script ranges — Latin only (Basic Latin + Latin Extended)
    _LATIN_SCRIPTS = range(0x0000, 0x0250)

    def _is_expected_script(self, text: str, language_code: str) -> bool:
        """
        Returns True if the transcribed text uses the expected script
        for the chosen language. Used to detect Gemini language_hints failures.
        """
        if not text.strip():
            return True

        # English variants → must be pure Latin (ASCII only)
        if language_code in ("en-IN", "en-US", "en-GB"):
            return all(c.isascii() for c in text if not c.isspace())

        # Auto mode -> if it contains non-ASCII characters, we want to trigger
        # a verification check to see if it's transliterated English or genuine native text.
        if language_code == "auto":
            return all(c.isascii() for c in text if not c.isspace())

        # For non-English, just return True
        return True

    async def fix_script_if_needed(self, text: str, language_code: str) -> str | None:
        """
        If the transcribed text is in the wrong script for the chosen language,
        use the Gemini text API to re-interpret it into the correct script.
        Returns the corrected text if a fix was needed, or None if no fix required.
        """
        if self._is_expected_script(text, language_code):
            return None  # All good, no correction needed

        logger.warning(f"Script verification triggered for language '{language_code}': '{text[:50]}...'")

        try:
            # Build prompt based on whether it is auto or a specific English code
            if language_code == "auto":
                prompt = (
                    f"The following text was transcribed from user speech. "
                    f"It might contain words from a language (like English) written in a different script "
                    f"(like Devanagari or Tamil) due to pronunciation/accent.\n\n"
                    f"Incorrect transcription: \"{text}\"\n\n"
                    f"Instructions:\n"
                    f"1. Check if the text is actually English words written/transliterated phonetically in a non-Latin script. "
                    f"For example, \"वॉट इस द टेम्परेचर\" is phonetic English (\"what is the temperature\") written in Devanagari. "
                    f"\"आज का तापमान\" is actual Hindi language, and \"வணக்கம்\" is actual Tamil language.\n"
                    f"2. If it is phonetic English written in another script, output the correct English spelling of the words using the Latin alphabet (A-Z).\n"
                    f"3. If it is actual non-English language (like Hindi, Tamil, Arabic), output the original transcription text EXACTLY as-is.\n\n"
                    f"Output ONLY the final text. Do not add any explanation, commentary, or extra formatting."
                )
            else:
                prompt = (
                    f"The following text was produced by a speech-to-text engine that incorrectly transcribed "
                    f"speech in the wrong language/script. The user was actually speaking English. "
                    f"The incorrect transcription is: \"{text}\"\n\n"
                    f"Please provide the correct English transcription of what was likely said, "
                    f"using only the Latin alphabet (A-Z). "
                    f"Output ONLY the corrected English transcription. No explanation, no formatting."
                )

            response = await self.gemini_client.aio.models.generate_content(
                model="gemini-2.5-flash",
                contents=[prompt],
                config=types.GenerateContentConfig(temperature=0.0)
            )
            corrected = response.text.strip()
            
            # If auto-mode decided it is genuine non-English, it returns original text.
            # In that case, return None (no change needed).
            if language_code == "auto" and corrected == text.strip():
                logger.info("Script verification: Genuine non-English detected. Preserving original script.")
                return None

            logger.info(f"Script correction result: '{corrected}'")
            return corrected
        except Exception as e:
            logger.error(f"Error correcting script: {e}")
            return None


# Export a singleton instance
gemini_service = GeminiService()
