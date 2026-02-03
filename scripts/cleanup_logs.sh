#!/bin/bash
# Log Cleanup Script - Save 3-5 GB

echo "🧹 Log Cleanup - 7-day retention"
echo "=" | head -c 60 | tr '\n' '='
echo ""

# Check if logs directory exists
if [ ! -d "logs" ]; then
    echo "❌ logs/ directory not found"
    exit 1
fi

# Get current size
BEFORE=$(du -sh logs 2>/dev/null | cut -f1)
echo "📊 Current logs size: $BEFORE"
echo ""

# Delete logs older than 7 days
echo "🗑️  Deleting logs older than 7 days..."
find logs -name "*.log" -mtime +7 -delete
find logs -name "*.log.*" -mtime +7 -delete

# Compress old logs
echo "📦 Compressing remaining old logs..."
find logs -name "*.log.*" ! -name "*.gz" -exec gzip {} \; 2>/dev/null

# Get new size
AFTER=$(du -sh logs 2>/dev/null | cut -f1)
echo ""
echo "✅ Cleanup complete!"
echo "📊 New logs size: $AFTER"
echo ""

echo "💡 Logs older than 7 days have been deleted"
echo "💡 Older logs have been compressed"
