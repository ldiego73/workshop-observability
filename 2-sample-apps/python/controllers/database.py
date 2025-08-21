import logging

from fastapi import Request, HTTPException
from models.responses import DatabaseResponse, ErrorResponse
from services.database import DatabaseService
from config import get_config

logger = logging.getLogger(__name__)
db_service = DatabaseService()

async def database_controller(operation: str, request: Request) -> DatabaseResponse:
    """Database operation controller"""
    config = get_config()
    trace_id = getattr(request.state, 'trace_id', 'unknown')
    
    logger.info(
        "Database operation requested",
        extra={"operation": operation, "traceId": trace_id}
    )
    
    try:
        result = await db_service.simulate_operation(operation)
        
        return DatabaseResponse(
            message="Database operation successful",
            result=result,
            traceId=trace_id
        )
        
    except Exception as error:
        logger.error(
            "Database operation failed",
            extra={"error": str(error), "traceId": trace_id}
        )
        
        error_response = ErrorResponse(
            message="Database operation failed",
            error=str(error),
            traceId=trace_id
        )
        raise HTTPException(status_code=500, detail=error_response.dict())
