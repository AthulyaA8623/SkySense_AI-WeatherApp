from fastapi import Request, status
from fastapi.responses import JSONResponse

class AIProcessingError(Exception):
    def __init__(self, message: str, status_code: int = status.HTTP_500_INTERNAL_SERVER_ERROR):
        self.message = message
        self.status_code = status_code

async def ai_processing_exception_handler(request: Request, exc: AIProcessingError):
    return JSONResponse(
        status_code=exc.status_code,
        content={"status": "error", "message": exc.message},
    )
