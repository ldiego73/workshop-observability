#!/bin/bash

echo "🚀 Starting Observability Stack with Vector, Loki, Tempo and Grafana..."

# Set project name to avoid long prefixes
export COMPOSE_PROJECT_NAME=observability

# Build and start all services
docker-compose down
docker-compose up --build -d

echo "⏳ Waiting for services to be ready..."
sleep 30

# Check service health
echo "🔍 Checking service health..."
echo "Go Service: $(curl -s http://localhost:8080/health | jq -r '.status // "ERROR"')"
echo "Node.js Service: $(curl -s http://localhost:3000/health | jq -r '.status // "ERROR"')"
echo "Python Service: $(curl -s http://localhost:8000/health | jq -r '.status // "ERROR"')"
echo "Loki: $(curl -s http://localhost:3100/ready || echo 'Not Ready')"
echo "Tempo: $(curl -s http://localhost:3200/ready || echo 'Not Ready')"

echo "\n📊 Available endpoints:"
echo "• Grafana: http://localhost:3001 (admin/admin)"
echo "• Loki: http://localhost:3100"
echo "• Tempo: http://localhost:3200"
echo "• Go App: http://localhost:8080"
echo "• Node.js App: http://localhost:3000"
echo "• Python App: http://localhost:8000"

echo "\n🧪 Testing end-to-end trace..."
curl -s http://localhost:8080/chain | jq .

echo "\n✅ Stack is ready! Check Grafana for logs and traces."
echo "💡 Tip: Look for 'request_id' in logs to correlate with traces in Tempo"
echo "\n🐳 Container names now use 'observability' prefix instead of '3-sample-apps'"