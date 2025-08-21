package models

import "time"

type HealthResponse struct {
	Status    string    `json:"status"`
	Timestamp time.Time `json:"timestamp"`
	Service   string    `json:"service"`
	Version   string    `json:"version"`
	RequestID string    `json:"request_id"`
}

type CallResponse struct {
	Message   string      `json:"message"`
	Timestamp time.Time   `json:"timestamp"`
	Caller    string      `json:"caller"`
	Target    string      `json:"target"`
	Response  interface{} `json:"response,omitempty"`
	Error     string      `json:"error,omitempty"`
	RequestID string      `json:"request_id"`
}

type DatabaseResponse struct {
	Result    float64   `json:"result"`
	Timestamp time.Time `json:"timestamp"`
	Service   string    `json:"service"`
	RequestID string    `json:"request_id"`
	Duration  string    `json:"duration"`
}

type ServiceInfo struct {
	Service     string    `json:"service"`
	Version     string    `json:"version"`
	Description string    `json:"description"`
	Endpoints   []string  `json:"endpoints"`
	Timestamp   time.Time `json:"timestamp"`
	RequestID   string    `json:"request_id"`
}

type RootResponse struct {
	Message   string    `json:"message"`
	Service   string    `json:"service"`
	Version   string    `json:"version"`
	Timestamp time.Time `json:"timestamp"`
	RequestID string    `json:"request_id"`
	TraceID   string    `json:"trace_id"`
	Endpoints []string  `json:"endpoints"`
}
