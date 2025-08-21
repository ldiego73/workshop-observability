import httpx
import logging
from typing import Dict, Any
from config import get_config

class HttpService:
    """HTTP client service for making external API calls"""
    
    def __init__(self):
        self.config = get_config()
        self.timeout = self.config.http_timeout
        self.logger = logging.getLogger(__name__)
    
    def _get_target_url(self, service: str) -> str:
        """Get target URL for a service"""
        urls = {
            "golang": f"{self.config.golang_service_url}/health",
            "nodejs": f"{self.config.nodejs_service_url}/health"
        }
        
        if service not in urls:
            raise ValueError(f"Unrecognized service: {service}. Must be 'golang' or 'nodejs'")
        
        return urls[service]
    
    async def call_service(self, service: str, trace_id: str) -> Dict[str, Any]:
        """Call external service"""
        target_url = self._get_target_url(service)
        
        self.logger.info(
            "Making HTTP call",
            extra={"url": target_url, "traceId": trace_id}
        )
        
        async with httpx.AsyncClient(timeout=self.timeout) as client:
            response = await client.get(
                target_url,
                headers={"x-trace-id": trace_id}
            )
            response.raise_for_status()
        
        self.logger.info(
            "HTTP call completed successfully",
            extra={
                "status_code": response.status_code,
                "target": service,
                "traceId": trace_id
            }
        )
        
        return response.json()