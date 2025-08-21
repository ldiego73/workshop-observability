export interface Config {
  port: number;
  serviceName: string;
  serviceVersion: string;
  otelTracesEndpoint: string;
  otelMetricsEndpoint: string;
  golangServiceURL: string;
  pythonServiceURL: string;
  httpTimeout: number;
  dbSimulationDelay: number;
}

export const config: Config = {
  port: parseInt(process.env.PORT || '3000'),
  serviceName: process.env.OTEL_SERVICE_NAME || 'nodejs-service',
  serviceVersion: process.env.OTEL_SERVICE_VERSION || '1.0.0',
  otelTracesEndpoint: process.env.OTEL_EXPORTER_OTLP_TRACES_ENDPOINT || 'http://localhost:4318/v1/traces',
  otelMetricsEndpoint: process.env.OTEL_EXPORTER_OTLP_METRICS_ENDPOINT || 'http://localhost:4318/v1/metrics',

  // Service URLs
  golangServiceURL: process.env.GOLANG_SERVICE_URL || 'http://golang-service:8080',
  pythonServiceURL: process.env.PYTHON_SERVICE_URL || 'http://python-service:8000',

  // Timeouts
  httpTimeout: parseInt(process.env.HTTP_TIMEOUT || '15000'),
  dbSimulationDelay: parseInt(process.env.DB_SIMULATION_DELAY || '3000')
};
