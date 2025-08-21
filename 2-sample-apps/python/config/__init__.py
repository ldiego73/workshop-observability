import os

from typing import Optional

class Config:
    """Application configuration"""
    
    def __init__(self):
        self.port: int = int(os.getenv("PORT", "8000"))
        self.service_name: str = os.getenv("OTEL_SERVICE_NAME", "python")
        self.service_version: str = os.getenv("OTEL_SERVICE_VERSION", "1.0.0")
        self.otel_traces_endpoint: str = os.getenv(
            "OTEL_EXPORTER_OTLP_TRACES_ENDPOINT", 
            "http://localhost:4318/v1/traces"
        )
        
        # Service URLs
        self.golang_service_url: str = os.getenv(
            "GOLANG_SERVICE_URL", 
            "http://golang-service:8080"
        )
        self.nodejs_service_url: str = os.getenv(
            "NODEJS_SERVICE_URL", 
            "http://nodejs-service:3000"
        )
        
        # Timeouts and delays
        self.http_timeout: float = float(os.getenv("HTTP_TIMEOUT", "15.0"))
        self.db_simulation_delay: int = int(os.getenv("DB_SIMULATION_DELAY", "3000"))

# Global config instance
_config: Optional[Config] = None

def get_config() -> Config:
    """Get the global configuration instance"""
    global _config

    if _config is None:
        _config = Config()

    return _config