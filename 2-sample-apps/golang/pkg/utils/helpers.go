package utils

import (
	"github.com/gofiber/fiber/v2"
	trace2 "go.opentelemetry.io/otel/trace"
)

func GetRequestID(c *fiber.Ctx) string {
	if requestID, ok := c.Locals("request_id").(string); ok {
		return requestID
	}
	return ""
}

func GetTraceID(c *fiber.Ctx) string {
	span := trace2.SpanFromContext(c.UserContext())
	if span.SpanContext().IsValid() {
		return span.SpanContext().TraceID().String()
	}
	return ""
}

func GetSpanID(c *fiber.Ctx) string {
	span := trace2.SpanFromContext(c.UserContext())
	if span.SpanContext().IsValid() {
		return span.SpanContext().SpanID().String()
	}
	return ""
}
