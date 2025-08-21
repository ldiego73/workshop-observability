package services

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/gofiber/fiber/v2"
	"go.opentelemetry.io/otel"

	"golang/internal/config"
	"golang/internal/telemetry"
)

type HTTPClient struct {
	cfg *config.Config
}

func NewHTTPClient() *HTTPClient {
	return &HTTPClient{
		cfg: config.Get(),
	}
}

func (h *HTTPClient) CallService(ctx context.Context, service, requestID string) (interface{}, int, error) {
	var targetURL string
	switch service {
	case "nodejs":
		targetURL = fmt.Sprintf("%s/health", h.cfg.NodeJSServiceURL)
	case "python":
		targetURL = fmt.Sprintf("%s/health", h.cfg.PythonServiceURL)
	default:
		return nil, 0, fmt.Errorf("unrecognized service: %s", service)
	}

	agent := fiber.Get(targetURL)
	agent.Timeout(10 * time.Second)
	agent.Set("X-Request-ID", requestID)

	// Inject trace context using FiberAgentCarrier
	carrier := telemetry.NewFiberAgentCarrier(agent)
	otel.GetTextMapPropagator().Inject(ctx, carrier)

	statusCode, body, errs := agent.Bytes()
	if len(errs) > 0 {
		return nil, statusCode, fmt.Errorf("http call failed: %v", errs)
	}

	var responseData interface{}
	if err := json.Unmarshal(body, &responseData); err != nil {
		return nil, statusCode, fmt.Errorf("failed to unmarshal response: %w", err)
	}

	return responseData, statusCode, nil
}

func (h *HTTPClient) CallE2E(ctx context.Context, requestID string) (interface{}, int, error) {
	targetURL := fmt.Sprintf("%s/call/python", h.cfg.NodeJSServiceURL)

	agent := fiber.Get(targetURL)
	agent.Timeout(30 * time.Second)
	agent.Set("X-Request-ID", requestID)

	// Use FiberAgentCarrier instead of FiberCarrier
	carrier := telemetry.NewFiberAgentCarrier(agent)
	otel.GetTextMapPropagator().Inject(ctx, carrier)

	statusCode, body, errs := agent.Bytes()
	if len(errs) > 0 {
		return nil, statusCode, fmt.Errorf("e2e call failed: %v", errs)
	}

	var responseData interface{}
	if err := json.Unmarshal(body, &responseData); err != nil {
		return nil, statusCode, fmt.Errorf("failed to unmarshal e2e response: %w", err)
	}

	return responseData, statusCode, nil
}
