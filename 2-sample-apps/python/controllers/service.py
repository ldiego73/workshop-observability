import logging
import httpx

from fastapi import Request, HTTPException
from config import get_config
from models.responses import ServiceCallResponse, ErrorResponse
from services.http import HttpService

logger = logging.getLogger(__name__)
http_service = HttpService()

async def service_call_controller(service: str, request: Request) -> ServiceCallResponse:
    """Service call controller"""
    config = get_config()
    trace_id = getattr(request.state, 'trace_id', 'unknown')
    
    logger.info(
        "Service call requested",
        extra={"target_service": service, "traceId": trace_id}
    )
    
    try:
        response_data = await http_service.call_service(service, trace_id)
        
        return ServiceCallResponse(
            message="Successful call",
            caller=config.service_name,
            target=service,
            response=response_data,
            traceId=trace_id
        )
        
    except ValueError as e:
        # Invalid service name
        logger.error(
            "Unrecognized service",
            extra={"service": service, "traceId": trace_id}
        )
        
        error_response = ErrorResponse(
            message="Unrecognized service",
            target=service,
            error=str(e),
            traceId=trace_id
        )
        raise HTTPException(status_code=400, detail=error_response.dict())
        
    except httpx.RequestError as e:
        # HTTP request failed
        logger.error(
            "HTTP call error",
            extra={"error": str(e), "traceId": trace_id}
        )
        
        error_response = ErrorResponse(
            message="Error calling service",
            target=service,
            error=str(e),
            traceId=trace_id
        )
        raise HTTPException(status_code=503, detail=error_response.dict())
