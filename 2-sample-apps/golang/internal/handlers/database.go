package handlers

import (
	"github.com/gofiber/fiber/v2"
	"github.com/sirupsen/logrus"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"

	"golang/internal/config"
	"golang/pkg/utils"
)

func Database(c *fiber.Ctx) error {
	cfg := config.Get()
	tracer := otel.Tracer(cfg.ServiceName)
	ctx, span := tracer.Start(c.UserContext(), "database_operation")
	defer span.End()

	requestID := utils.GetRequestID(c)

	log.WithFields(logrus.Fields{
		"request_id": requestID,
		"trace_id":   utils.GetTraceID(c),
	}).Info("Database operation requested")

	span.SetAttributes(
		attribute.String("db.operation", "complex_calculation"),
		attribute.String("request.id", requestID),
	)

	// Perform database operation
	response := dbService.ComplexCalculation(requestID)

	span.SetAttributes(
		attribute.Float64("calculation.result", response.Result),
		attribute.String("operation.duration", response.Duration),
	)

	log.WithFields(logrus.Fields{
		"request_id": requestID,
		"result":     response.Result,
		"duration":   response.Duration,
		"trace_id":   utils.GetTraceID(c),
	}).Info("Database operation completed")

	_ = ctx
	return c.JSON(response)
}
