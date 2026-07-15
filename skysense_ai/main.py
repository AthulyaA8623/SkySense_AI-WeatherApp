# pyrefly: ignore [missing-import]
from fastapi import FastAPI, UploadFile, File, WebSocket
# pyrefly: ignore [missing-import]
from fastapi.middleware.cors import CORSMiddleware
import asyncio
import logging

from config.settings import settings
from models.api_models import WeatherInsightsRequest, WeatherInsightsResponse, WeatherInsightsResponseData, ChatRequest, ForecastInsightsRequest, ForecastInsightsResponse, ForecastInsightsResponseData, ForecastInsight
from utils.exceptions import AIProcessingError, ai_processing_exception_handler
from services.gemini_service import gemini_service
from orchestration.orchestrator import orchestrator
from memory.session_manager import session_manager
from ws.ws_transcribe_handler import ws_transcribe

# Configure logging
logging.basicConfig(level=logging.INFO if not settings.debug else logging.DEBUG)
logger = logging.getLogger(__name__)

# ── Background task: purge expired sessions every 10 minutes ────────────────
async def _cleanup_loop():
    while True:
        await asyncio.sleep(10 * 60)  # every 10 minutes
        removed = await session_manager.clear_expired()
        if removed:
            logger.info(f"[Cleanup] Removed {removed} expired session(s).")

# Initialize FastAPI App
app = FastAPI(
    title=settings.app_name,
    description="Python AI Microservice for SkySense AI",
    version="1.0.0"
)

@app.on_event("startup")
async def startup_event():
    """Start the background session cleanup task when the server boots."""
    asyncio.create_task(_cleanup_loop())
    logger.info("Session cleanup background task started.")

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, replace with specific origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Exception handlers
app.add_exception_handler(AIProcessingError, ai_processing_exception_handler)

# ── Health ───────────────────────────────────────────────────────────────────
@app.get("/health", tags=["Health"])
async def health_check():
    active = await session_manager.active_session_count()
    return {
        "status": "healthy",
        "environment": settings.environment,
        "active_sessions": active,
    }

# ── AI Insights (legacy) ─────────────────────────────────────────────────────
@app.post("/ai/generate-insights", response_model=WeatherInsightsResponse, tags=["AI"])
async def generate_insights(request: WeatherInsightsRequest):
    logger.info(f"Received insights request for city: {request.city}")
    prompt = f"Provide a brief, helpful weather insight for {request.city}."
    if request.temperature is not None and request.humidity is not None:
        prompt += f" The current temperature is {request.temperature}°C and humidity is {request.humidity}%."
    try:
        insight_text = await gemini_service.generate_response(prompt)
        return WeatherInsightsResponse(data=WeatherInsightsResponseData(insights=insight_text))
    except Exception as e:
        logger.error(f"Failed to generate insights: {e}")
        raise AIProcessingError(str(e))

# ── Chat ─────────────────────────────────────────────────────────────────────
@app.post("/ai/chat", tags=["AI"])
async def chat(request: ChatRequest):
    """
    Main chat endpoint. Passes session_id to the orchestrator so the
    session_manager can fetch history before and save turns after the reply.
    """
    logger.info(
        f"Chat | session={request.sessionId} | message='{request.message[:60]}'"
    )
    try:
        reply = await orchestrator.invoke(
            user_message=request.message,
            fallback_location=request.location,
            session_id=request.sessionId,
        )
        return {"reply": reply}
    except Exception as e:
        logger.error(f"Error in chat endpoint: {e}")
        raise AIProcessingError(str(e))

# ── Voice Transcribe (WebSocket – Streaming) ────────────────────────────────
@app.websocket("/ws/transcribe")
async def ws_transcribe_route(websocket: WebSocket):
    """
    WebSocket endpoint for real-time streaming voice transcription.
    Audio frames (PCM) flow in; partial transcription tokens flow back.
    """
    await ws_transcribe(websocket)


# ── Voice Transcribe (HTTP – Batch, kept for backward compat) ────────────────
@app.post("/ai/transcribe", tags=["AI"])
async def transcribe_voice(file: UploadFile = File(...)):
    """
    Endpoint for transcribing voice audio to text using Gemini.
    """
    logger.info(f"Received audio file for transcription: {file.filename}, type: {file.content_type}")
    try:
        audio_bytes = await file.read()
        mime_type = file.content_type or "audio/mp3"
        transcription = await gemini_service.transcribe_audio(audio_bytes, mime_type)
        return {"transcription": transcription}
    except Exception as e:
        logger.error(f"Error transcribing audio: {e}")
        raise AIProcessingError(str(e))

# ── Forecast AI Insights ─────────────────────────────────────────────────────
@app.post("/ai/forecast-insights", response_model=ForecastInsightsResponse, tags=["AI"])
async def forecast_insights(request: ForecastInsightsRequest):
    """
    Generates 4 AI insight cards for the Forecast page tabs:
    - Comfort Score, Solar Potential, Weather Event, UV Alert
    """
    logger.info(f"Forecast insights request for: {request.location}")
    try:
        result = await gemini_service.generate_forecast_insights(request)
        return ForecastInsightsResponse(data=result)
    except Exception as e:
        logger.error(f"Failed to generate forecast insights: {e}")
        raise AIProcessingError(str(e))

# ── Session Management ───────────────────────────────────────────────────────
@app.delete("/session/{session_id}", tags=["Session"])
async def end_session(session_id: str):
    """
    Explicitly ends and clears a session (e.g., user closes the chat window).
    """
    await session_manager.delete_session(session_id)
    return {"status": "session ended", "session_id": session_id}

# ── Entry Point ───────────────────────────────────────────────────────────────
if __name__ == "__main__":
    # pyrefly: ignore [missing-import]
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=settings.debug)

