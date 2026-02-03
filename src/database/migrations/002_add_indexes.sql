-- Add Indexes for Performance
-- Run after initial schema

-- ============================================
-- Indexes for social_media_posts
-- ============================================

-- Primary queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_created_at 
    ON social_media_posts(created_at DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_platform 
    ON social_media_posts(platform);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_author 
    ON social_media_posts(author_username);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_content_hash 
    ON social_media_posts(content_hash);

-- Full-text search index (for keyword search)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_content_fts 
    ON social_media_posts USING GIN(to_tsvector('english', content));

-- Composite indexes for common queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_platform_created 
    ON social_media_posts(platform, created_at DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_posts_subreddit_created 
    ON social_media_posts(subreddit, created_at DESC) 
    WHERE subreddit IS NOT NULL;


-- ============================================
-- Indexes for sentiment_predictions
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sentiment_post_id 
    ON sentiment_predictions(post_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sentiment_label 
    ON sentiment_predictions(sentiment_label);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sentiment_analyzed_at 
    ON sentiment_predictions(analyzed_at DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_sentiment_score 
    ON sentiment_predictions(sentiment_score DESC);


-- ============================================
-- Indexes for classification_results
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_classification_post_id 
    ON classification_results(post_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_classification_category 
    ON classification_results(category);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_classification_classified_at 
    ON classification_results(classified_at DESC);


-- ============================================
-- Indexes for ner_results
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ner_post_id 
    ON ner_results(post_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ner_entity_text 
    ON ner_results(entity_text);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ner_entity_type 
    ON ner_results(entity_type);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ner_extracted_at 
    ON ner_results(extracted_at DESC);

-- Composite for brand queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_ner_type_text 
    ON ner_results(entity_type, entity_text);


-- ============================================
-- Indexes for topic_assignments
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_topic_post_id 
    ON topic_assignments(post_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_topic_id 
    ON topic_assignments(topic_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_topic_assigned_at 
    ON topic_assignments(assigned_at DESC);


-- ============================================
-- Indexes for detected_anomalies
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_type 
    ON detected_anomalies(anomaly_type);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_severity 
    ON detected_anomalies(severity);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_status 
    ON detected_anomalies(status);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_detected_at 
    ON detected_anomalies(detected_at DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_entity 
    ON detected_anomalies(affected_entity);

-- For dashboard queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_anomaly_status_detected 
    ON detected_anomalies(status, detected_at DESC);


-- ============================================
-- Indexes for aggregated_metrics
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_time_bucket 
    ON aggregated_metrics(time_bucket DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_platform 
    ON aggregated_metrics(platform);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_entity 
    ON aggregated_metrics(entity);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_entity_type 
    ON aggregated_metrics(entity_type);

-- Composite for common queries
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_platform_time 
    ON aggregated_metrics(platform, time_bucket DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_metrics_entity_time 
    ON aggregated_metrics(entity, time_bucket DESC);


-- ============================================
-- Indexes for users
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_email 
    ON users(email);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_role 
    ON users(role) 
    WHERE is_active = TRUE;


-- ============================================
-- Indexes for system_logs
-- ============================================

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_logs_level 
    ON system_logs(level);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_logs_component 
    ON system_logs(component);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_logs_logged_at 
    ON system_logs(logged_at DESC);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_logs_request_id 
    ON system_logs(request_id) 
    WHERE request_id IS NOT NULL;


-- ============================================
-- Update Statistics
-- ============================================

ANALYZE social_media_posts;
ANALYZE sentiment_predictions;
ANALYZE classification_results;
ANALYZE ner_results;
ANALYZE topic_assignments;
ANALYZE detected_anomalies;
ANALYZE aggregated_metrics;
ANALYZE users;
ANALYZE system_logs;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Database indexes created successfully!';
    RAISE NOTICE 'Performance optimizations applied';
END $$;
