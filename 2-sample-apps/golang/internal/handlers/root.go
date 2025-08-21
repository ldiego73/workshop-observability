package handlers

import (
	"golang/internal/config"
	"golang/internal/models"
	"golang/pkg/utils"
	"time"

	"github.com/gofiber/fiber/v2"
)

func Root(c *fiber.Ctx) error {
	cfg := config.Get()
	traceID := utils.GetTraceID(c)

	response := models.RootResponse{
		Message:   "Welcome to Go Service",
		Service:   cfg.ServiceName,
		Version:   cfg.ServiceVersion,
		Timestamp: time.Now(),
		RequestID: utils.GetRequestID(c),
		TraceID:   traceID,
		Endpoints: []string{"/", "/health", "/call/:service", "/info", "/database", "/chain"},
	}

	return c.JSON(response)
}
