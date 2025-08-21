package telemetry

import "github.com/gofiber/fiber/v2"

type FiberCarrier struct {
	Agent *fiber.Ctx
}

// NewFiberCarrier creates a new FiberCarrier
func NewFiberCarrier(ctx *fiber.Ctx) *FiberCarrier {
	return &FiberCarrier{Agent: ctx}
}

// Get retrieves the value for a given key
func (fc FiberCarrier) Get(key string) string {
	return fc.Agent.Get(key)
}

// Set stores the key-value pair
func (fc FiberCarrier) Set(key, value string) {
	fc.Agent.Set(key, value)
}

// Keys returns all the keys in the carrier
func (fc FiberCarrier) Keys() []string {
	keys := make([]string, 0)
	for key := range fc.Agent.Request().Header.All() {
		keys = append(keys, string(key))
	}
	return keys
}

// FiberAgentCarrier for HTTP client
type FiberAgentCarrier struct {
	Agent *fiber.Agent
}

// NewFiberAgentCarrier creates a new FiberAgentCarrier
func NewFiberAgentCarrier(agent *fiber.Agent) *FiberAgentCarrier {
	return &FiberAgentCarrier{Agent: agent}
}

// Get retrieves the value for a given key (not applicable for outgoing requests)
func (fac FiberAgentCarrier) Get(key string) string {
	return ""
}

// Set stores the key-value pair in request headers
func (fac FiberAgentCarrier) Set(key, value string) {
	fac.Agent.Set(key, value)
}

// Keys returns empty slice (not applicable for outgoing requests)
func (fac FiberAgentCarrier) Keys() []string {
	return []string{}
}
