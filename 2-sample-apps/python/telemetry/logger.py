import logging
from pythonjsonlogger import jsonlogger

def setup_logger(name: str = __name__) -> logging.Logger:
    """Setup JSON logger with OpenTelemetry integration"""
    logger = logging.getLogger(name)
    logger.setLevel(logging.INFO)
    
    # Clear existing handlers to avoid duplication
    logger.handlers.clear()
    
    handler = logging.StreamHandler()
    formatter = jsonlogger.JsonFormatter(
        '%(asctime)s %(name)s %(levelname)s %(message)s %(traceId)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )
    handler.setFormatter(formatter)
    logger.addHandler(handler)
    
    return logger