#!/bin/bash

# ClassSense Startup Script for WSL2
echo "🚀 Starting ClassSense IoT Classroom Management System..."
echo "========================================================"

# Function to check if a service is running
is_service_running() {
    local service_name=$1
    if docker-compose ps | grep -q "$service_name.*running"; then
        return 0
    else
        return 1
    fi
}

# Function to wait for service
wait_for_service() {
    local service_name=$1
    local timeout=${2:-30}
    local count=0
    
    echo "⏳ Waiting for $service_name to start..."
    while [ $count -lt $timeout ]; do
        if is_service_running "$service_name"; then
            echo "✅ $service_name is running!"
            return 0
        fi
        sleep 1
        ((count++))
    done
    
    echo "❌ $service_name failed to start within $timeout seconds"
    return 1
}

# Navigate to backend directory
cd ~/projects/classsense/backend

# Start Docker services
echo "🐳 Starting Docker services..."
docker-compose up -d

# Wait for services to start
echo "⏳ Waiting for services to initialize..."
sleep 30

# Check service status
echo "📋 Services Status:"
docker-compose ps

# Start Spring Boot services in background
echo "☕ Starting Spring Boot services..."

# Start each service in a separate terminal session
# Note: gnome-terminal might not work in WSL2. Using screen or nohup instead.
# For now, we'll just print instructions

echo "🔧 To start Spring Boot services, run these commands in separate terminals:"
echo "   cd ~/projects/classsense/backend/auth-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/device-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/data-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/alert-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/user-service && mvn spring-boot:run"
echo "   cd ~/projects/classsense/backend/notification-service && mvn spring-boot:run"

# Start Next.js frontend
echo "🌐 Starting Next.js Frontend..."
echo "   cd ~/projects/classsense/frontend && npm run dev"

# Wait a bit for services to initialize
sleep 10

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
echo "📢 Notification Service: http://localhost:8086"
echo "🗄️  PostgreSQL: localhost:5432 (iotuser/iotpass)"
echo "📈 InfluxDB: http://localhost:8086 (admin/adminpassword)"
echo "キャッシング Redis: localhost:6379"
echo "📡 MQTT Broker: localhost:1883"
echo ""
echo "💡 Tip: Run each Spring Boot service in a separate terminal"
echo "💡 Tip: Run frontend in another terminal with 'npm run dev'"