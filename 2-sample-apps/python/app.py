import uvicorn

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from config import get_config
from telemetry.tracer import init_tracer, instrument_app
from telemetry.logger import setup_logger
from middleware.tracing import tracing_middleware
from routes.api import router

# Initialize configuration
config = get_config()

# Initialize OpenTelemetry
tracer = init_tracer()

# Setup logger
logger = setup_logger(__name__)
logger.info(f"Starting {config.service_name} with OpenTelemetry")

# Initialize FastAPI
app = FastAPI(
    title=config.service_name.replace('-', ' ').title(),
    description="Basic Python service with FastAPI framework, OpenTelemetry, health check and inter-service communication",
    version=config.service_version,
    docs_url="/docs",
    redoc_url="/redoc"
)

# Instrument app with OpenTelemetry
instrument_app(app)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Add custom middleware
app.middleware("http")(tracing_middleware)

# Include API routes
app.include_router(router)

def main():
    """Main entry point"""
    logger.info(
        "Server started with OpenTelemetry",
        extra={"port": config.port, "service": config.service_name}
    )
    
    uvicorn.run(
        "src.app:app",
        host="0.0.0.0",
        port=config.port,
        reload=False
    )

if __name__ == "__main__":
    main()