package handlers

import (
	"sync"

	"golang/internal/services"
	"golang/internal/telemetry"
)

var (
	httpClient *services.HTTPClient
	dbService  *services.DatabaseService
	log        = telemetry.NewLogger()
	once       sync.Once
)

// InitHandlers initializes all handler dependencies
func InitHandlers() {
	once.Do(func() {
		httpClient = services.NewHTTPClient()
		dbService = services.NewDatabaseService()
	})
}
