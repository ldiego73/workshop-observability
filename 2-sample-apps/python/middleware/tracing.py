from datetime import datetime
from fastapi import Request
from opentelemetry import trace

import logging

logger = logging.getLogger(__name__)


async def tracing_middleware(request: Request, call_next):
    """Middleware to add trace ID to logs and request state"""
    # Get current span and extract trace ID
    current_span = trace.get_current_span()
    trace_id = "unknown"

    if current_span and current_span.get_span_context().is_valid:
        trace_id = format(current_span.get_span_context().trace_id, "032x")

    # Add trace ID to request state
    request.state.trace_id = trace_id

    # Process request
    start_time = datetime.now()
    response = await call_next(request)
    process_time = (datetime.now() - start_time).total_seconds()

    # Log request completion
    logger.info(
        "Request processed",
        extra={
            "method": request.method,
            "path": str(request.url.path),
            "status_code": response.status_code,
            "process_time": process_time,
            "client_ip": request.client.host if request.client else None,
            "traceId": trace_id,
        },
    )

    # Add trace ID to response headers
    response.headers["x-trace-id"] = trace_id

    return response
