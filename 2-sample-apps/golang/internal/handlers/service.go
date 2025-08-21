package handlers

import (
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/sirupsen/logrus"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"

	"golang/internal/config"
	"golang/internal/models"
	"golang/pkg/utils"
)

func CallService(c *fiber.Ctx) error {
	cfg := config.Get()
	tracer := otel.Tracer(cfg.ServiceName)
	ctx, span := tracer.Start(c.UserContext(), "call_service")
	defer span.End()

	service := c.Params("service")
	requestID := utils.GetRequestID(c)

	log.WithFields(logrus.Fields{
		"request_id":     requestID,
		"target_service": service,
		"trace_id":       utils.GetTraceID(c),
	}).Info("Service call requested")

	span.SetAttributes(
		attribute.String("service.target", service),
		attribute.String("request.id", requestID),
	)

	// Validate service parameter
	if service != "nodejs" && service != "python" {
		log.WithFields(logrus.Fields{
			"request_id": requestID,
			"service":    service,
			"trace_id":   utils.GetTraceID(c),
		}).Error("Unrecognized service")

		span.SetAttributes(attribute.String("error", "unrecognized_service"))
		return c.Status(fiber.StatusBadRequest).JSON(models.CallResponse{
			Message:   "Unrecognized service",
			Timestamp: time.Now(),
			Caller:    cfg.ServiceName,
			Target:    service,
			Error:     "Service must be 'nodejs' or 'python'",
			RequestID: requestID,
		})
	}

	// Call the service
	responseData, statusCode, err := httpClient.CallService(ctx, service, requestID)
	if err != nil {
		log.WithFields(logrus.Fields{
			"request_id": requestID,
			"error":      err.Error(),
			"service":    service,
			"trace_id":   utils.GetTraceID(c),
		}).Error("HTTP call error")

		span.SetAttributes(attribute.String("error", err.Error()))
		return c.Status(fiber.StatusServiceUnavailable).JSON(models.CallResponse{
			Message:   "Error calling service",
			Timestamp: time.Now(),
			Caller:    cfg.ServiceName,
			Target:    service,
			Error:     err.Error(),
			RequestID: requestID,
		})
	}

	log.WithFields(logrus.Fields{
		"request_id":  requestID,
		"status_code": statusCode,
		"target":      service,
		"trace_id":    utils.GetTraceID(c),
	}).Info("HTTP call completed successfully")

	span.SetAttributes(
		attribute.Int("http.status_code", statusCode),
		attribute.String("service.target", service),
	)

	return c.JSON(models.CallResponse{
		Message:   "Successful call",
		Timestamp: time.Now(),
		Caller:    "golang",
		Target:    service,
		Response:  responseData,
		RequestID: requestID,
	})
}
