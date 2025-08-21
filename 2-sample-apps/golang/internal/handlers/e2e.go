package handlers

import (
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/sirupsen/logrus"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"

	"golang/internal/config"
	"golang/internal/models"
	"golang/internal/telemetry"
	"golang/pkg/utils"
)

func Chain(c *fiber.Ctx) error {
	cfg := config.Get()
	tracer := otel.Tracer(cfg.ServiceName)
	ctx, span := tracer.Start(c.UserContext(), "e2e_trace")
	defer span.End()

	requestID := utils.GetRequestID(c)
	log := telemetry.NewLogger()

	log.WithFields(logrus.Fields{
		"request_id": requestID,
		"trace_id":   utils.GetTraceID(c),
	}).Info("E2E trace started")

	span.SetAttributes(
		attribute.String("operation", "e2e_trace"),
		attribute.String("request.id", requestID),
	)

	// Call the E2E chain through HTTP client
	responseData, statusCode, err := httpClient.CallE2E(ctx, requestID)
	if err != nil {
		log.WithFields(logrus.Fields{
			"request_id": requestID,
			"error":      err.Error(),
			"trace_id":   utils.GetTraceID(c),
		}).Error("E2E HTTP call error")

		span.SetAttributes(attribute.String("error", err.Error()))
		return c.Status(fiber.StatusServiceUnavailable).JSON(models.CallResponse{
			Message:   "Error in E2E call",
			Timestamp: time.Now(),
			Caller:    cfg.ServiceName,
			Target:    "nodejs->python",
			Error:     err.Error(),
			RequestID: requestID,
		})
	}

	log.WithFields(logrus.Fields{
		"request_id":  requestID,
		"status_code": statusCode,
		"trace_id":    utils.GetTraceID(c),
	}).Info("E2E trace completed successfully")

	span.SetAttributes(
		attribute.Int("http.status_code", statusCode),
		attribute.String("http.target", "nodejs->python"),
	)

	return c.JSON(models.CallResponse{
		Message:   "E2E trace successful",
		Timestamp: time.Now(),
		Caller:    cfg.ServiceName,
		Target:    "nodejs->python",
		Response:  responseData,
		RequestID: requestID,
	})
}
