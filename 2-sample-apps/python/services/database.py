import asyncio
import logging

from datetime import datetime
from opentelemetry import trace
from opentelemetry.trace import Status, StatusCode
from typing import Dict, Any
from config import get_config


class DatabaseService:
    """Database service for simulating database operations"""

    def __init__(self):
        self.config = get_config()
        self.tracer = trace.get_tracer(__name__)
        self.logger = logging.getLogger(__name__)

    async def simulate_operation(
        self, operation: str, duration: int | None = None
    ) -> Dict[str, Any]:
        """Simulate database operation with OpenTelemetry tracing"""
        if duration is None:
            duration = self.config.db_simulation_delay

        with self.tracer.start_as_current_span(f"db.{operation}") as span:
            try:
                span.set_attributes(
                    {
                        "db.system": "postgresql",
                        "db.operation": operation,
                        "db.name": "sample_db",
                        "db.table": "users",
                    }
                )

                trace_id = format(span.get_span_context().trace_id, "032x")

                self.logger.info(
                    "Starting database operation",
                    extra={
                        "operation": operation,
                        "duration": duration,
                        "traceId": trace_id,
                    },
                )

                # Simulate database delay
                await asyncio.sleep(duration / 1000)

                result = {
                    "id": int(datetime.now().timestamp() * 1000) % 1000,
                    "operation": operation,
                    "timestamp": datetime.utcnow().isoformat(),
                    "duration": duration,
                }

                span.set_status(Status(StatusCode.OK))
                self.logger.info(
                    "Database operation completed",
                    extra={"result": result, "traceId": trace_id},
                )

                return result

            except Exception as error:
                span.record_exception(error)
                span.set_status(Status(StatusCode.ERROR, str(error)))
                raise error

    async def health_check(self) -> Dict[str, Any]:
        """Perform health check database operation"""
        return await self.simulate_operation("health_check", 1000)
