from fastapi import Request
import logging

logger = logging.getLogger(__name__)


async def logging_middleware(request: Request, call_next):
    """Middleware for request/response logging"""
    # Log incoming request
    trace_id = getattr(request.state, "trace_id", "unknown")

    logger.info(
        "Request received",
        extra={
            "method": request.method,
            "url": str(request.url),
            "user_agent": request.headers.get("user-agent"),
            "client_ip": request.client.host if request.client else None,
            "traceId": trace_id,
        },
    )

    response = await call_next(request)

    # Log response
    logger.info(
        "Response sent",
        extra={
            "method": request.method,
            "path": str(request.url.path),
            "status_code": response.status_code,
            "traceId": trace_id,
        },
    )

    return response
