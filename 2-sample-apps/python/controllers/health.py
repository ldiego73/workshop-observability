import logging

from fastapi import Request
from models.responses import HealthResponse
from services.database import DatabaseService

logger = logging.getLogger(__name__)
db_service = DatabaseService()

async def health_controller(request: Request) -> HealthResponse:
    """Health check controller"""
    trace_id = getattr(request.state, 'trace_id', 'unknown')
    
    logger.info(
        "Health check requested",
        extra={"traceId": trace_id}
    )
    
    try:
        db_result = await db_service.health_check()
        response = HealthResponse(database=db_result)
        
        logger.info(
            "Health check responded",
            extra={"response": response.dict(), "traceId": trace_id}
        )
        
        return response
    except Exception as error:
        logger.error(
            "Health check failed",
            extra={"error": str(error), "traceId": trace_id}
        )
        return HealthResponse(status="unhealthy", database=None)
