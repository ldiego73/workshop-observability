package middleware

import (
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/sirupsen/logrus"
	"go.opentelemetry.io/otel/trace"
)

func CustomLogging(log *logrus.Logger) fiber.Handler {
	return func(c *fiber.Ctx) error {
		start := time.Now()
		err := c.Next()
		latency := time.Since(start)
		requestID := getRequestID(c)

		log.WithFields(logrus.Fields{
			"request_id": requestID,
			"method":     c.Method(),
			"path":       c.Path(),
			"status":     c.Response().StatusCode(),
			"latency":    latency,
			"client_ip":  c.IP(),
			"user_agent": c.Get("User-Agent"),
			"trace_id":   getTraceID(c),
			"span_id":    getSpanID(c),
		}).Info("Request processed")

		return err
	}
}

func getRequestID(c *fiber.Ctx) string {
	if requestID, ok := c.Locals("request_id").(string); ok {
		return requestID
	}
	return ""
}

func getTraceID(c *fiber.Ctx) string {
	span := trace.SpanFromContext(c.UserContext())
	if span.SpanContext().IsValid() {
		return span.SpanContext().TraceID().String()
	}
	return ""
}

func getSpanID(c *fiber.Ctx) string {
	span := trace.SpanFromContext(c.UserContext())
	if span.SpanContext().IsValid() {
		return span.SpanContext().SpanID().String()
	}
	return ""
}
