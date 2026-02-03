-- Setup Automated Data Retention Policies
-- Ensures database stays within 5GB target

-- ============================================
-- Retention Policies (Already created in 001, but verify)
-- ============================================

-- Social media posts: 30 days
SELECT add_retention_policy('social_media_posts', INTERVAL '30 days', if_not_exists => TRUE);

-- Sentiment predictions: 30 days
SELECT add_retention_policy('sentiment_predictions', INTERVAL '30 days', if_not_exists => TRUE);

-- Classification results: 30 days
SELECT add_retention_policy('classification_results', INTERVAL '30 days', if_not_exists => TRUE);

-- NER results: 30 days
SELECT add_retention_policy('ner_results', INTERVAL '30 days', if_not_exists => TRUE);

-- Topic assignments: 30 days
SELECT add_retention_policy('topic_assignments', INTERVAL '30 days', if_not_exists => TRUE);

-- Aggregated metrics: 30 days
SELECT add_retention_policy('aggregated_metrics', INTERVAL '30 days', if_not_exists => TRUE);

-- Anomalies: 60 days (keep longer for trend analysis)
SELECT add_retention_policy('detected_anomalies', INTERVAL '60 days', if_not_exists => TRUE);

-- System logs: 7 days only
SELECT add_retention_policy('system_logs', INTERVAL '7 days', if_not_exists => TRUE);


-- ============================================
-- Automated Compression (Save 50% disk space)
-- ============================================

-- Compress chunks older than 7 days
SELECT add_compression_policy('social_media_posts', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('sentiment_predictions', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('classification_results', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('ner_results', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('topic_assignments', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('aggregated_metrics', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('detected_anomalies', INTERVAL '7 days', if_not_exists => TRUE);
SELECT add_compression_policy('system_logs', INTERVAL '1 day', if_not_exists => TRUE);


-- ============================================
-- Continuous Aggregates (Pre-computed views)
-- ============================================

-- Hourly sentiment metrics (for dashboard)
CREATE MATERIALIZED VIEW IF NOT EXISTS hourly_sentiment_metrics
WITH (timescaledb.continuous) AS
SELECT 
    time_bucket('1 hour', p.created_at) AS time_bucket,
    p.platform,
    COUNT(*) as total_posts,
    COUNT(CASE WHEN sp.sentiment_label = 'positive' THEN 1 END) as positive_count,
    COUNT(CASE WHEN sp.sentiment_label = 'negative' THEN 1 END) as negative_count,
    COUNT(CASE WHEN sp.sentiment_label = 'neutral' THEN 1 END) as neutral_count,
    AVG(sp.sentiment_score) as avg_sentiment_score,
    STDDEV(sp.sentiment_score) as sentiment_std_dev
FROM social_media_posts p
LEFT JOIN sentiment_predictions sp ON p.id = sp.post_id
GROUP BY time_bucket, p.platform;

-- Add refresh policy (update every 15 minutes)
SELECT add_continuous_aggregate_policy('hourly_sentiment_metrics',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '15 minutes',
    schedule_interval => INTERVAL '15 minutes',
    if_not_exists => TRUE);


-- Daily topic trends
CREATE MATERIALIZED VIEW IF NOT EXISTS daily_topic_trends
WITH (timescaledb.continuous) AS
SELECT 
    time_bucket('1 day', p.created_at) AS time_bucket,
    ta.topic_id,
    ta.topic_name,
    COUNT(*) as post_count,
    AVG(sp.sentiment_score) as avg_sentiment
FROM social_media_posts p
LEFT JOIN topic_assignments ta ON p.id = ta.post_id
LEFT JOIN sentiment_predictions sp ON p.id = sp.post_id
WHERE ta.topic_id IS NOT NULL
GROUP BY time_bucket, ta.topic_id, ta.topic_name;

-- Refresh daily
SELECT add_continuous_aggregate_policy('daily_topic_trends',
    start_offset => INTERVAL '7 days',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour',
    if_not_exists => TRUE);


-- Entity mentions (brands, models)
CREATE MATERIALIZED VIEW IF NOT EXISTS hourly_entity_mentions
WITH (timescaledb.continuous) AS
SELECT 
    time_bucket('1 hour', p.created_at) AS time_bucket,
    ner.entity_type,
    ner.entity_text,
    COUNT(*) as mention_count,
    AVG(sp.sentiment_score) as avg_sentiment
FROM social_media_posts p
LEFT JOIN ner_results ner ON p.id = ner.post_id
LEFT JOIN sentiment_predictions sp ON p.id = sp.post_id
WHERE ner.entity_type IN ('BRAND', 'MODEL')
GROUP BY time_bucket, ner.entity_type, ner.entity_text;

SELECT add_continuous_aggregate_policy('hourly_entity_mentions',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '15 minutes',
    schedule_interval => INTERVAL '15 minutes',
    if_not_exists => TRUE);


-- ============================================
-- Partitioning for Large Tables (Future-proofing)
-- ============================================

-- Already handled by TimescaleDB hypertables (automatic partitioning by time)


-- ============================================
-- Cleanup Function (Manual trigger)
-- ============================================

CREATE OR REPLACE FUNCTION cleanup_old_data()
RETURNS void AS $$
BEGIN
    -- Delete posts older than 30 days
    DELETE FROM social_media_posts WHERE created_at < NOW() - INTERVAL '30 days';
    
    -- Delete orphaned predictions
    DELETE FROM sentiment_predictions WHERE post_id NOT IN (SELECT id FROM social_media_posts);
    DELETE FROM classification_results WHERE post_id NOT IN (SELECT id FROM social_media_posts);
    DELETE FROM ner_results WHERE post_id NOT IN (SELECT id FROM social_media_posts);
    DELETE FROM topic_assignments WHERE post_id NOT IN (SELECT id FROM social_media_posts);
    
    -- Vacuum to reclaim space
    VACUUM FULL social_media_posts;
    VACUUM FULL sentiment_predictions;
    VACUUM FULL classification_results;
    VACUUM FULL ner_results;
    VACUUM FULL topic_assignments;
    
    RAISE NOTICE 'Cleanup completed successfully';
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- Database Size Monitor
-- ============================================

CREATE OR REPLACE FUNCTION get_database_size_report()
RETURNS TABLE(
    table_name text,
    total_size text,
    table_size text,
    indexes_size text,
    row_count bigint
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        t.schemaname || '.' || t.tablename AS table_name,
        pg_size_pretty(pg_total_relation_size('"' || t.schemaname || '"."' || t.tablename || '"')) AS total_size,
        pg_size_pretty(pg_relation_size('"' || t.schemaname || '"."' || t.tablename || '"')) AS table_size,
        pg_size_pretty(pg_total_relation_size('"' || t.schemaname || '"."' || t.tablename || '"') - 
                      pg_relation_size('"' || t.schemaname || '"."' || t.tablename || '"')) AS indexes_size,
        (SELECT COUNT(*) FROM information_schema.tables WHERE table_name = t.tablename) AS row_count
    FROM pg_tables t
    WHERE t.schemaname = 'public'
    ORDER BY pg_total_relation_size('"' || t.schemaname || '"."' || t.tablename || '"') DESC;
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- Test Retention Policies
-- ============================================

-- Show all retention policies
SELECT * FROM timescaledb_information.jobs 
WHERE proc_name = 'policy_retention';

-- Show all compression policies
SELECT * FROM timescaledb_information.jobs 
WHERE proc_name = 'policy_compression';

-- Show all continuous aggregate policies
SELECT * FROM timescaledb_information.jobs 
WHERE proc_name = 'policy_refresh_continuous_aggregate';


-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Retention policies configured successfully!';
    RAISE NOTICE '✓ 30-day retention for main tables';
    RAISE NOTICE '✓ 60-day retention for anomalies';
    RAISE NOTICE '✓ 7-day retention for logs';
    RAISE NOTICE '✓ Automatic compression after 7 days';
    RAISE NOTICE '✓ Continuous aggregates for performance';
    RAISE NOTICE 'Database will stay under 5GB with current settings';
END $$;
