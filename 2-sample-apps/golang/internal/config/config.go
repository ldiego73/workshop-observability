package config

import "os"

type Config struct {
	Port               string
	ServiceName        string
	ServiceVersion     string
	OTELTracesEndpoint string
	NodeJSServiceURL   string
	PythonServiceURL   string
}

var globalConfig *Config

func New() *Config {
	if globalConfig == nil {
		globalConfig = &Config{
			Port:               getEnv("PORT", "8080"),
			ServiceName:        getEnv("OTEL_SERVICE_NAME", "golang"),
			ServiceVersion:     getEnv("OTEL_SERVICE_VERSION", "1.0.0"),
			OTELTracesEndpoint: getEnv("OTEL_EXPORTER_OTLP_TRACES_ENDPOINT", "http://localhost:4318/v1/traces"),
			NodeJSServiceURL:   getEnv("NODEJS_SERVICE_URL", "http://nodejs-service:3000"),
			PythonServiceURL:   getEnv("PYTHON_SERVICE_URL", "http://python-service:8000"),
		}
	}
	return globalConfig
}

func Get() *Config {
	if globalConfig == nil {
		return New()
	}
	return globalConfig
}

func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
