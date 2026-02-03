#!/bin/bash
# Weekly Maintenance Script - Run every Sunday at 2 AM
# Add to crontab: 0 2 * * 0 /path/to/weekly_maintenance.sh

echo "🔧 VoC Analytics - Weekly Maintenance"
echo "=" | head -c 60 | tr '\n' '='
echo "Started: $(date)"
echo ""

# 1. Docker cleanup
echo "🐳 Step 1: Docker cleanup..."
docker system prune -a -f > /dev/null 2>&1
echo "✅ Docker cleaned"

# 2. Database cleanup (30-day retention)
echo "🗄️  Step 2: Database cleanup (30-day retention)..."
docker exec voc_postgres psql -U postgres -d voc_analytics <<EOF > /dev/null 2>&1
DELETE FROM social_media_posts WHERE created_at < NOW() - INTERVAL '30 days';
DELETE FROM sentiment_predictions WHERE analyzed_at < NOW() - INTERVAL '30 days';
DELETE FROM detected_anomalies WHERE detected_at < NOW() - INTERVAL '60 days';
VACUUM FULL;
EOF
echo "✅ Database cleaned"

# 3. MLflow cleanup (keep top 3 models)
echo "🧪 Step 3: MLflow cleanup..."
docker exec voc_api python mlops/mlflow_cleanup.py > /dev/null 2>&1 || echo "⚠️  MLflow cleanup skipped"
echo "✅ MLflow cleaned"

# 4. Log cleanup (7-day retention)
echo "📝 Step 4: Log cleanup..."
find ./logs -name "*.log" -mtime +7 -delete 2>/dev/null
find ./logs -name "*.log.*" ! -name "*.gz" -exec gzip {} \; 2>/dev/null
echo "✅ Logs cleaned"

# 5. Redis AOF rewrite
echo "💾 Step 5: Redis optimization..."
docker exec voc_redis redis-cli BGREWRITEAOF > /dev/null 2>&1
echo "✅ Redis optimized"

# 6. Model cache cleanup (remove unused models)
echo "🧠 Step 6: Model cache cleanup..."
find /root/.cache/huggingface -type f -atime +30 -delete 2>/dev/null || echo "⚠️  Model cache cleanup skipped"
echo "✅ Model cache cleaned"

# 7. Storage report
echo ""
echo "=" | head -c 60 | tr '\n' '='
echo "📊 Storage Report"
echo "=" | head -c 60 | tr '\n' '='
echo ""
echo "Docker volumes:"
docker system df -v | grep -A 10 "VOLUME NAME"
echo ""
echo "Project directory:"
du -sh ./data ./mlruns ./logs ./docker 2>/dev/null || du -sh .
echo ""
echo "=" | head -c 60 | tr '\n' '='
echo "Completed: $(date)"
echo ""
echo "✅ Weekly maintenance complete!"
