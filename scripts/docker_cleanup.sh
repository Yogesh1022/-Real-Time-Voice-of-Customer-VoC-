#!/bin/bash
# Docker Cleanup Script - Save 5-10 GB

echo "🧹 Docker Cleanup - Lightweight Mode"
echo "=" | head -c 60 | tr '\n' '='
echo ""

# Get current size
echo "📊 Current Docker disk usage:"
docker system df
echo ""

read -p "⚠️  This will remove stopped containers, unused images, and build cache. Continue? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Cleanup cancelled"
    exit 0
fi

echo "🗑️  Starting cleanup..."
echo ""

# Remove stopped containers
echo "🔸 Removing stopped containers..."
docker container prune -f
echo ""

# Remove unused images (keep running containers)
echo "🔸 Removing unused images..."
docker image prune -a -f
echo ""

# Remove unused volumes
echo "🔸 Removing unused volumes..."
docker volume prune -f
echo ""

# Remove build cache
echo "🔸 Removing build cache..."
docker builder prune -a -f
echo ""

# Remove unused networks
echo "🔸 Removing unused networks..."
docker network prune -f
echo ""

echo "✅ Docker cleanup complete!"
echo ""

# Show new size
echo "📊 New Docker disk usage:"
docker system df
echo ""

echo "💡 Tip: Run this script weekly to keep Docker lean"
echo "   Add to crontab: 0 2 * * 0 /path/to/docker_cleanup.sh"
