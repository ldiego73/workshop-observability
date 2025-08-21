package services

import (
	"context"
	"math/rand"
	"time"

	"golang/internal/config"
	"golang/internal/models"
)

type DatabaseService struct {
	cfg *config.Config
}

func NewDatabaseService() *DatabaseService {
	return &DatabaseService{
		cfg: config.Get(),
	}
}

func (d *DatabaseService) ComplexCalculation(requestID string) models.DatabaseResponse {
	start := time.Now()

	// Simulate database operation with 3 second delay
	time.Sleep(3 * time.Second)

	// Simulate complex calculation
	result := rand.Float64() * 1000
	duration := time.Since(start)

	return models.DatabaseResponse{
		Result:    result,
		Timestamp: time.Now(),
		Service:   d.cfg.ServiceName,
		RequestID: requestID,
		Duration:  duration.String(),
	}
}

// DatabaseServiceInterface defines the interface for database operations
type DatabaseServiceInterface interface {
	ComplexCalculation(requestID string) models.DatabaseResponse
}

// HTTPClientInterface defines the interface for HTTP operations
type HTTPClientInterface interface {
	CallService(ctx context.Context, service, requestID string) (interface{}, int, error)
	CallE2E(ctx context.Context, requestID string) (interface{}, int, error)
}
