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

func Health(c *fiber.Ctx) error {
	cfg := config.Get()
	tracer := otel.Tracer(cfg.ServiceName)
	ctx, span := tracer.Start(c.UserContext(), "health_check")
	defer span.End()

	requestID := utils.GetRequestID(c)

	span.SetAttributes(
		attribute.String("service.name", "golang"),
		attribute.String("request.id", requestID),
	)

	response := models.HealthResponse{
		Status:    "healthy",
		Timestamp: time.Now(),
		Service:   cfg.ServiceName,
		Version:   cfg.ServiceVersion,
		RequestID: requestID,
	}

	_ = ctx
	return c.JSON(response)
}
