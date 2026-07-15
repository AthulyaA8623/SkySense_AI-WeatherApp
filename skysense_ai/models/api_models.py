"""
API Models Module

Defines the Pydantic data models used for requests and responses in the SkySense API.
This includes models for weather insights and chat interactions.
"""
from pydantic import BaseModel, Field
from typing import Optional

class WeatherInsightsRequest(BaseModel):
    city: str = Field(..., description="The name of the city to generate insights for", json_schema_extra={"example": "Thanjavur"})
    temperature: float | None = Field(None, description="Optional current temperature", json_schema_extra={"example": 31.0})
    humidity: float | None = Field(None, description="Optional current humidity", json_schema_extra={"example": 70.0})

class WeatherInsightsResponseData(BaseModel):
    insights: str = Field(..., description="The AI generated weather insights")

class WeatherInsightsResponse(BaseModel):
    status: str = "success"
    data: WeatherInsightsResponseData

class ChatRequest(BaseModel):
    message: str = Field(..., description="The user's chat message")
    location: str | None = Field(None, description="Optional geolocated city from the client")
    sessionId: str | None = Field(None, description="Optional session ID for memory tracking")

# ── Forecast AI Insights ──────────────────────────────────────────────────────

class ForecastInsightsRequest(BaseModel):
    location: str = Field(..., description="City name")
    tempC: float = Field(..., description="Current temperature in Celsius")
    humidity: int = Field(..., description="Current humidity percent")
    uvIndex: float = Field(..., description="Current UV index")
    windKph: float = Field(..., description="Current wind speed in km/h")
    conditionText: str = Field(..., description="Current weather condition text")
    chanceOfRain: int = Field(..., description="Chance of rain percent")
    sunrise: Optional[str] = Field(None, description="Today's sunrise time")
    sunset: Optional[str] = Field(None, description="Today's sunset time")
    feelsLikeC: Optional[float] = Field(None, description="Feels like temperature in Celsius")

class ForecastInsight(BaseModel):
    title: str
    subtitle: str
    detail: str

class ForecastInsightsResponseData(BaseModel):
    comfortScore: ForecastInsight
    solarPotential: ForecastInsight
    weatherEvent: ForecastInsight
    uvAlert: ForecastInsight

class ForecastInsightsResponse(BaseModel):
    status: str = "success"
    data: ForecastInsightsResponseData
