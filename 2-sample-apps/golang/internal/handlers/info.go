package handlers

import (
	"time"

	"github.com/gofiber/fiber/v2"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"

	"golang/internal/config"
	"golang/internal/models"
	"golang/pkg/utils"
)

func Info(c *fiber.Ctx) error {
	cfg := config.Get()
	tracer := otel.Tracer(cfg.ServiceName)
	ctx, span := tracer.Start(c.UserContext(), "service_info")
	defer span.End()

	requestID := utils.GetRequestID(c)

	span.SetAttributes(
		attribute.String("operation", "service_info"),
		attribute.String("request.id", requestID),
	)

	info := models.ServiceInfo{
		Service:     cfg.ServiceName,
		Version:     cfg.ServiceVersion,
		Description: "Basic Go service with Fiber framework, OpenTelemetry, health check and inter-service communication",
		Endpoints: []string{
			"/health",
			"/call/:service",
			"/info",
			"/database",
			"/chain",
		},
		Timestamp: time.Now(),
		RequestID: requestID,
	}

	_ = ctx
	return c.JSON(info)
}
