from fastapi import APIRouter, Request
from controllers.health import health_controller
from controllers.service import service_call_controller
from controllers.database import database_controller
from controllers.info import info_controller, root_controller
from models.responses import (
    HealthResponse,
    ServiceCallResponse,
    DatabaseResponse,
    InfoResponse,
    RootResponse,
)

# Create API router
router = APIRouter()


@router.get("/", response_model=RootResponse, summary="Root endpoint")
async def root(request: Request):
    """Welcome endpoint with service information"""
    return await root_controller(request)


@router.get("/health", response_model=HealthResponse, summary="Health check")
async def health_check(request: Request):
    """Health check endpoint with database simulation"""
    return await health_controller(request)


@router.get(
    "/call/{service}",
    response_model=ServiceCallResponse,
    summary="Call external service",
)
async def call_service(service: str, request: Request):
    """Call external service (golang or nodejs)"""
    return await service_call_controller(service, request)


@router.get(
    "/db/{operation}", response_model=DatabaseResponse, summary="Database operation"
)
async def database_operation(operation: str, request: Request):
    """Simulate database operation"""
    return await database_controller(operation, request)


@router.get("/info", response_model=InfoResponse, summary="Service information")
async def service_info(request: Request):
    """Get service information and available endpoints"""
    return await info_controller(request)
