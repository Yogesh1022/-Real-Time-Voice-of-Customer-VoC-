#!/bin/bash
# Start VoC Analytics in Lightweight Mode (30GB)

set -e  # Exit on error

echo "🚀 Starting Real-Time VoC Analytics (Lightweight Mode)"
echo "=" | head -c 60 | tr '\n' '='
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker is not running"
    echo "Please start Docker Desktop and try again"
    exit 1
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp .env.example .env
    echo "✅ .env file created"
    echo "⚠️  Please edit .env and add your Reddit API credentials (optional)"
    echo "   Get credentials at: https://www.reddit.com/prefs/apps"
    echo ""
fi

# Load environment variables
export $(cat .env | grep -v '^#' | xargs)

# Create required directories
echo "📁 Creating directories..."
mkdir -p data/raw data/processed logs models mlruns

# Stop existing containers
echo "🛑 Stopping existing containers..."
docker-compose -f docker-compose.lightweight.yml down 2>/dev/null || true

# Pull latest images
echo "📥 Pulling Docker images..."
docker-compose -f docker-compose.lightweight.yml pull

# Build application image
echo "🔨 Building application image (this may take 5-10 minutes first time)..."
docker-compose -f docker-compose.lightweight.yml build --no-cache

# Start services
echo "🚀 Starting services..."
docker-compose -f docker-compose.lightweight.yml up -d

# Wait for services to be ready
echo "⏳ Waiting for services to start..."
sleep 10

# Check service health
echo "🏥 Checking service health..."

# Check PostgreSQL
echo -n "  • PostgreSQL: "
if docker exec voc_postgres pg_isready -U postgres > /dev/null 2>&1; then
    echo "✅ Ready"
else
    echo "❌ Not ready"
fi

# Check Redis
echo -n "  • Redis: "
if docker exec voc_redis redis-cli ping > /dev/null 2>&1; then
    echo "✅ Ready"
else
    echo "❌ Not ready"
fi

# Check API
echo -n "  • FastAPI: "
sleep 5
if curl -s http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ Ready"
else
    echo "⚠️  Starting up (may take 30-60 seconds)..."
fi

# Run database migrations
echo "🗄️  Running database migrations..."
docker exec voc_postgres psql -U postgres -d voc_analytics -f /docker-entrypoint-initdb.d/001_initial_schema.sql > /dev/null 2>&1 || true

# Setup automated cleanup
echo "🧹 Setting up automated cleanup..."
docker exec voc_api python -c "from src.database.auto_cleanup import setup_auto_cleanup; setup_auto_cleanup()" 2>/dev/null || echo "⚠️  Will setup on first API call"

# Print success message
echo ""
echo "=" | head -c 60 | tr '\n' '='
echo ""
echo "✅ VoC Analytics started successfully!"
echo ""
echo "📊 Access Points:"
echo "  • Main Dashboard:  http://localhost:8000"
echo "  • API Docs:        http://localhost:8000/docs"
echo "  • MLflow UI:       http://localhost:5000"
echo "  • Grafana:         http://localhost:3000 (admin/admin)"
echo "  • Prometheus:      http://localhost:9090"
echo ""
echo "📁 Storage Target: 25-30 GB"
echo "💾 Data Retention: 30 days (auto-cleanup enabled)"
echo ""
echo "🔍 View logs:"
echo "  docker-compose -f docker-compose.lightweight.yml logs -f api"
echo ""
echo "🛑 Stop services:"
echo "  docker-compose -f docker-compose.lightweight.yml down"
echo ""
echo "=" | head -c 60 | tr '\n' '='
echo ""

# Check current storage usage
echo "💾 Current storage usage:"
du -sh . 2>/dev/null || echo "  Run 'du -sh .' to check storage"
echo ""

echo "🎉 Ready to go! Open http://localhost:8000 in your browser"
