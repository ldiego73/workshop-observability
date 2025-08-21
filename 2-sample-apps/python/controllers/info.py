import logging

from fastapi import Request
from models.responses import InfoResponse, RootResponse

logger = logging.getLogger(__name__)

async def info_controller(request: Request) -> InfoResponse:
    """Service info controller"""
    trace_id = getattr(request.state, 'trace_id', 'unknown')
    
    logger.info(
        "Service info requested",
        extra={"traceId": trace_id}
    )
    
    return InfoResponse(traceId=trace_id)

async def root_controller(request: Request) -> RootResponse:
    """Root endpoint controller"""
    trace_id = getattr(request.state, 'trace_id', 'unknown')
    
    logger.info(
        "Root endpoint accessed",
        extra={"traceId": trace_id}
    )
    
    return RootResponse(traceId=trace_id)