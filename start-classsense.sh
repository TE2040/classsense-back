#!/bin/bash

# ClassSense Startup Script for WSL2
echo "🚀 Starting ClassSense IoT Classroom Management System..."
echo "========================================================"

# Navigate to backend directory
cd ~/projects/classsense/backend

# Validate docker-compose.yml
echo "🔍 Validating docker-compose.yml..."
if ! docker-compose config > /dev/null 2>&1; then
    echo "❌ Error: docker-compose.yml has syntax errors"
    echo "Please check the file and fix any YAML syntax issues"
    exit 1
fi

# Start Docker services
echo "🐳 Starting Docker services..."
docker-compose up -d

# Wait for services to start
echo "⏳ Waiting for services to initialize (30 seconds)..."
sleep 30

# Check service status
echo "📋 Services Status:"
docker-compose ps

echo ""
echo "🔧 To start Spring Boot services, run these commands in separate terminals:"
echo "   cd ~/projects/classsense/backend/auth-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/device-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/data-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/alert-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/user-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/notification-service && mvn spring-boot:run"

echo ""
echo "🌐 To start Next.js Frontend:"
echo "   cd ~/projects/classsense/frontend && npm run dev"

echo ""
echo "🎉 ClassSense Startup Complete!"
echo "==============================="
echo "📋 Services Status:"
docker-compose ps
echo ""
echo "🌐 Frontend: http://localhost:3000"
echo "🔐 Auth Service: http://localhost:8081"
echo "📡 Device Service: http://localhost:8082"
echo "📊 Data Service: http://localhost:8084"
echo "🔔 Alert Service: http://localhost:8085"
echo "👤 User Service: http://localhost:8083"
echo "📢 Notification Service: http://localhost:8087"
echo "🗄️  PostgreSQL: localhost:5432 (iotuser/iotpass)"
echo "📈 InfluxDB: http://localhost:8086"
echo "キャッシング Redis: localhost:6379"
echo "📡 MQTT Broker: localhost:1883"
echo ""
echo "💡 Tip: Run each Spring Boot service in a separate terminal"
echo "💡 Tip: Run frontend in another terminal with 'npm run dev'"
