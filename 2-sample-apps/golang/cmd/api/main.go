package main

import (
	"os"

	"github.com/gofiber/contrib/otelfiber/v2"
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"

	"golang/internal/config"
	"golang/internal/handlers"
	"golang/internal/middleware"
	"golang/internal/telemetry"
)

func main() {
	// Initialize configuration
	cfg := config.New()

	// Initialize logger
	log := telemetry.NewLogger()
	log.Info("Starting Go application with OpenTelemetry")

	// Initialize OpenTelemetry
	shutdown := telemetry.InitTracer(log, cfg.OTELTracesEndpoint)
	defer shutdown()

	// Initialize Fiber app
	app := fiber.New(fiber.Config{
		ErrorHandler: middleware.ErrorHandler(log),
	})

	// Setup middleware
	app.Use(otelfiber.Middleware())
	app.Use(middleware.RequestID())
	app.Use(logger.New(logger.Config{
		Format: "${time} ${method} ${path} ${status} ${latency}\n",
		Output: os.Stdout,
	}))
	app.Use(recover.New())
	app.Use(middleware.CustomLogging(log))

	// Setup routes
	setupRoutes(app)

	// Start server
	port := cfg.Port
	log.WithField("port", port).Info("Server started")
	log.Fatal(app.Listen(":" + port))
}

func setupRoutes(app *fiber.App) {
	// Initialize handlers dependencies
	handlers.InitHandlers()

	app.Get("/", handlers.Root)
	app.Get("/health", handlers.Health)
	app.Get("/call/:service", handlers.CallService)
	app.Get("/info", handlers.Info)
	app.Get("/database", handlers.Database)
	app.Get("/chain", handlers.Chain)
}
