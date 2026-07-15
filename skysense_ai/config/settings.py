"""
Configuration Settings Module

Loads and manages environment-specific configuration settings for the SkySense AI Engine using Pydantic Settings.
Variables such as environment, debug mode, and API keys are defined here.
"""
import os
from pydantic_settings import BaseSettings, SettingsConfigDict
from dotenv import load_dotenv

load_dotenv()

class Settings(BaseSettings):
    app_name: str = "SkySense AI Engine"
    environment: str = os.getenv("ENVIRONMENT", "development")
    debug: bool = os.getenv("DEBUG", "True").lower() in ("true", "1", "t")
    
    # API Keys
    gemini_api_key: str | None = os.getenv("GEMINI_API_KEY")

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

# Instantiate global settings
settings = Settings()
