-- Initial Database Schema for VoC Analytics
-- Run on container startup

-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb CASCADE;

-- ============================================
-- Main Tables
-- ============================================

-- Social Media Posts (Main fact table)
CREATE TABLE IF NOT EXISTS social_media_posts (
    id BIGSERIAL PRIMARY KEY,
    post_id VARCHAR(255) UNIQUE NOT NULL,
    platform VARCHAR(50) NOT NULL, -- 'bluesky', 'reddit'
    author_username VARCHAR(255),
    author_id VARCHAR(255),
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    ingested_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Metadata
    url TEXT,
    language VARCHAR(10) DEFAULT 'en',
    subreddit VARCHAR(255), -- For Reddit posts
    score INTEGER DEFAULT 0, -- Upvotes/likes
    num_comments INTEGER DEFAULT 0,
    
    -- Pre-computed features (for faster querying)
    word_count INTEGER,
    char_count INTEGER,
    has_url BOOLEAN DEFAULT FALSE,
    has_mention BOOLEAN DEFAULT FALSE,
    has_hashtag BOOLEAN DEFAULT FALSE,
    
    -- Deduplication
    content_hash VARCHAR(64), -- SHA256 hash for dedup
    
    -- Indexing
    CONSTRAINT valid_platform CHECK (platform IN ('bluesky', 'reddit', 'twitter', 'kaggle'))
);

-- Convert to hypertable for time-series optimization (7-day chunks)
SELECT create_hypertable('social_media_posts', 'created_at', 
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

-- Add retention policy (auto-delete data older than 30 days)
SELECT add_retention_policy('social_media_posts', INTERVAL '30 days', if_not_exists => TRUE);


-- Sentiment Predictions (ML output)
CREATE TABLE IF NOT EXISTS sentiment_predictions (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT REFERENCES social_media_posts(id) ON DELETE CASCADE,
    
    -- Sentiment scores
    sentiment_label VARCHAR(20) NOT NULL, -- 'positive', 'negative', 'neutral'
    sentiment_score FLOAT NOT NULL, -- Confidence (0-1)
    positive_score FLOAT,
    negative_score FLOAT,
    neutral_score FLOAT,
    
    -- Model info
    model_name VARCHAR(100) DEFAULT 'distilroberta-base',
    model_version VARCHAR(50),
    
    -- Metadata
    analyzed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    processing_time_ms INTEGER,
    
    CONSTRAINT valid_sentiment CHECK (sentiment_label IN ('positive', 'negative', 'neutral')),
    CONSTRAINT valid_score CHECK (sentiment_score BETWEEN 0 AND 1)
);

-- Convert to hypertable
SELECT create_hypertable('sentiment_predictions', 'analyzed_at',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

-- Add retention policy
SELECT add_retention_policy('sentiment_predictions', INTERVAL '30 days', if_not_exists => TRUE);


-- Classification Results
CREATE TABLE IF NOT EXISTS classification_results (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT REFERENCES social_media_posts(id) ON DELETE CASCADE,
    
    -- Classification
    category VARCHAR(50) NOT NULL, -- 'complaint', 'question', 'praise', 'feature_request', 'general'
    confidence FLOAT NOT NULL,
    
    -- All category scores
    complaint_score FLOAT,
    question_score FLOAT,
    praise_score FLOAT,
    feature_request_score FLOAT,
    general_score FLOAT,
    
    -- Model info
    model_name VARCHAR(100) DEFAULT 'distilbert-base-uncased',
    model_version VARCHAR(50),
    
    -- Metadata
    classified_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT valid_category CHECK (category IN ('complaint', 'question', 'praise', 'feature_request', 'general')),
    CONSTRAINT valid_confidence CHECK (confidence BETWEEN 0 AND 1)
);

SELECT create_hypertable('classification_results', 'classified_at',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

SELECT add_retention_policy('classification_results', INTERVAL '30 days', if_not_exists => TRUE);


-- Named Entity Recognition Results
CREATE TABLE IF NOT EXISTS ner_results (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT REFERENCES social_media_posts(id) ON DELETE CASCADE,
    
    -- Entity info
    entity_text VARCHAR(255) NOT NULL,
    entity_type VARCHAR(50) NOT NULL, -- 'BRAND', 'MODEL', 'FEATURE', 'LOCATION', 'PERSON'
    confidence FLOAT NOT NULL,
    
    -- Position in text
    start_pos INTEGER,
    end_pos INTEGER,
    
    -- Metadata
    extracted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT valid_entity_type CHECK (entity_type IN ('BRAND', 'MODEL', 'FEATURE', 'LOCATION', 'PERSON', 'ORG')),
    CONSTRAINT valid_ner_confidence CHECK (confidence BETWEEN 0 AND 1)
);

SELECT create_hypertable('ner_results', 'extracted_at',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

SELECT add_retention_policy('ner_results', INTERVAL '30 days', if_not_exists => TRUE);


-- Topic Assignments
CREATE TABLE IF NOT EXISTS topic_assignments (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT REFERENCES social_media_posts(id) ON DELETE CASCADE,
    
    -- Topic info
    topic_id INTEGER NOT NULL,
    topic_name VARCHAR(255),
    topic_keywords TEXT[], -- Array of keywords
    probability FLOAT,
    
    -- Metadata
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    model_version VARCHAR(50),
    
    CONSTRAINT valid_topic_prob CHECK (probability IS NULL OR probability BETWEEN 0 AND 1)
);

SELECT create_hypertable('topic_assignments', 'assigned_at',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

SELECT add_retention_policy('topic_assignments', INTERVAL '30 days', if_not_exists => TRUE);


-- Detected Anomalies (keep longer - 60 days)
CREATE TABLE IF NOT EXISTS detected_anomalies (
    id BIGSERIAL PRIMARY KEY,
    
    -- Anomaly type
    anomaly_type VARCHAR(50) NOT NULL, -- 'sentiment_spike', 'volume_spike', 'topic_emergence'
    severity VARCHAR(20) NOT NULL, -- 'low', 'medium', 'high', 'critical'
    
    -- Details
    description TEXT NOT NULL,
    affected_entity VARCHAR(255), -- Brand, topic, etc.
    metric_value FLOAT,
    baseline_value FLOAT,
    z_score FLOAT,
    
    -- Time window
    detected_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    window_start TIMESTAMP WITH TIME ZONE,
    window_end TIMESTAMP WITH TIME ZONE,
    
    -- Related data
    related_post_ids BIGINT[],
    sample_post_id BIGINT REFERENCES social_media_posts(id),
    
    -- Status
    status VARCHAR(20) DEFAULT 'new', -- 'new', 'acknowledged', 'resolved', 'false_positive'
    acknowledged_at TIMESTAMP WITH TIME ZONE,
    acknowledged_by VARCHAR(255),
    
    CONSTRAINT valid_severity CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    CONSTRAINT valid_anomaly_status CHECK (status IN ('new', 'acknowledged', 'resolved', 'false_positive'))
);

SELECT create_hypertable('detected_anomalies', 'detected_at',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

-- Keep anomalies for 60 days
SELECT add_retention_policy('detected_anomalies', INTERVAL '60 days', if_not_exists => TRUE);


-- Aggregated Metrics (for fast dashboard queries)
CREATE TABLE IF NOT EXISTS aggregated_metrics (
    id BIGSERIAL PRIMARY KEY,
    
    -- Time bucket
    time_bucket TIMESTAMP WITH TIME ZONE NOT NULL,
    bucket_size INTERVAL NOT NULL, -- '1 hour', '1 day', etc.
    
    -- Dimensions
    platform VARCHAR(50),
    entity VARCHAR(255), -- Brand, topic, subreddit, etc.
    entity_type VARCHAR(50), -- 'brand', 'topic', 'subreddit'
    
    -- Metrics
    total_posts INTEGER DEFAULT 0,
    positive_posts INTEGER DEFAULT 0,
    negative_posts INTEGER DEFAULT 0,
    neutral_posts INTEGER DEFAULT 0,
    avg_sentiment_score FLOAT,
    
    -- Engagement
    total_score INTEGER DEFAULT 0, -- Sum of upvotes/likes
    total_comments INTEGER DEFAULT 0,
    avg_score FLOAT,
    
    -- Category counts
    complaint_count INTEGER DEFAULT 0,
    question_count INTEGER DEFAULT 0,
    praise_count INTEGER DEFAULT 0,
    feature_request_count INTEGER DEFAULT 0,
    
    -- Metadata
    computed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Unique constraint
    UNIQUE(time_bucket, platform, entity, entity_type)
);

SELECT create_hypertable('aggregated_metrics', 'time_bucket',
                         chunk_time_interval => INTERVAL '7 days',
                         if_not_exists => TRUE);

SELECT add_retention_policy('aggregated_metrics', INTERVAL '30 days', if_not_exists => TRUE);


-- ============================================
-- Supporting Tables
-- ============================================

-- Users (for authentication)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    hashed_password VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) DEFAULT 'viewer', -- 'admin', 'analyst', 'viewer'
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_login TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_role CHECK (role IN ('admin', 'analyst', 'viewer'))
);

-- Insert default admin user (password: admin123 - CHANGE IN PRODUCTION!)
INSERT INTO users (username, email, hashed_password, full_name, role)
VALUES ('admin', 'admin@vocanalytics.com', 
        '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5UpCb8gvP8.wy', 
        'System Administrator', 'admin')
ON CONFLICT DO NOTHING;


-- MLflow Experiments (for tracking)
CREATE TABLE IF NOT EXISTS mlflow (
    id SERIAL PRIMARY KEY,
    experiment_id VARCHAR(255) UNIQUE NOT NULL,
    experiment_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);


-- Alerts Log
CREATE TABLE IF NOT EXISTS alerts_log (
    id BIGSERIAL PRIMARY KEY,
    anomaly_id BIGINT REFERENCES detected_anomalies(id),
    
    -- Alert details
    alert_type VARCHAR(50) NOT NULL, -- 'email', 'slack', 'webhook'
    recipient VARCHAR(255),
    subject VARCHAR(500),
    message TEXT,
    
    -- Status
    sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    delivered BOOLEAN DEFAULT FALSE,
    delivery_status VARCHAR(50),
    error_message TEXT
);


-- System Logs (for debugging)
CREATE TABLE IF NOT EXISTS system_logs (
    id BIGSERIAL PRIMARY KEY,
    
    -- Log details
    level VARCHAR(20) NOT NULL, -- 'DEBUG', 'INFO', 'WARNING', 'ERROR', 'CRITICAL'
    component VARCHAR(100) NOT NULL, -- 'ingestion', 'ml_pipeline', 'api', etc.
    message TEXT NOT NULL,
    
    -- Context
    user_id INTEGER REFERENCES users(id),
    request_id VARCHAR(100),
    
    -- Stack trace (for errors)
    stack_trace TEXT,
    
    -- Timestamp
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT valid_log_level CHECK (level IN ('DEBUG', 'INFO', 'WARNING', 'ERROR', 'CRITICAL'))
);

SELECT create_hypertable('system_logs', 'logged_at',
                         chunk_time_interval => INTERVAL '1 day',
                         if_not_exists => TRUE);

-- Keep logs for only 7 days
SELECT add_retention_policy('system_logs', INTERVAL '7 days', if_not_exists => TRUE);


-- ============================================
-- Performance Optimization
-- ============================================

COMMIT;

VACUUM ANALYZE;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Database schema initialized successfully!';
    RAISE NOTICE 'TimescaleDB enabled with 30-day auto-retention';
    RAISE NOTICE 'Hypertables created with 7-day chunks';
END $$;
