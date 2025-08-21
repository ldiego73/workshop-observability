from datetime import datetime
from typing import Optional, Any, List
from pydantic import BaseModel, Field
from config import get_config

def get_timestamp() -> str:
    """Get current timestamp"""
    return datetime.utcnow().isoformat()

def get_service_name() -> str:
    """Get service name from config"""
    return get_config().service_name

def get_service_version() -> str:
    """Get service version from config"""
    return get_config().service_version

class BaseResponse(BaseModel):
    """Base response model with common fields"""
    timestamp: str = Field(default_factory=get_timestamp)
    service: str = Field(default_factory=get_service_name)
    version: str = Field(default_factory=get_service_version)

class HealthResponse(BaseResponse):
    """Health check response model"""
    status: str = "healthy"
    database: Optional[dict] = None

class ServiceCallResponse(BaseResponse):
    """Service call response model"""
    message: str
    caller: str
    target: str
    response: Optional[Any] = None
    error: Optional[str] = None
    traceId: Optional[str] = None

class DatabaseResponse(BaseResponse):
    """Database operation response model"""
    message: str
    result: Optional[dict] = None
    error: Optional[str] = None
    traceId: Optional[str] = None

class InfoResponse(BaseResponse):
    """Service info response model"""
    description: str = "Basic Python service with FastAPI framework, OpenTelemetry, health check and inter-service communication"
    endpoints: List[str] = Field(default_factory=lambda: ["/health", "/call/{service}", "/db/{operation}", "/info", "/docs"])
    traceId: Optional[str] = None

class RootResponse(BaseResponse):
    """Root endpoint response model"""
    message: str = "Welcome to Python Service"
    endpoints: List[str] = Field(default_factory=lambda: ["/", "/health", "/call/{service}", "/db/{operation}", "/info", "/docs"])
    traceId: Optional[str] = None

class ErrorResponse(BaseModel):
    """Error response model"""
    message: str
    timestamp: str = Field(default_factory=get_timestamp)
    caller: str = Field(default_factory=get_service_name)
    target: Optional[str] = None
    error: str
    traceId: Optional[str] = None