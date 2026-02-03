"""
Application Configuration Settings
Centralized configuration management using Pydantic Settings
"""

from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import Field, field_validator
from typing import List, Optional
import os


class Settings(BaseSettings):
    """Application settings with environment variable support"""
    
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore"
    )
    
    # ============================================
    # Application Settings
    # ============================================
    env: str = Field(default="lightweight", description="Environment: lightweight, development, production")
    debug: bool = Field(default=False, description="Enable debug mode")
    log_level: str = Field(default="WARNING", description="Logging level")
    secret_key: str = Field(default="dev-secret-key-change-in-prod", min_length=32)
    
    # ============================================
    # API Settings
    # ============================================
    api_host: str = Field(default="0.0.0.0", description="API host")
    api_port: int = Field(default=8000, ge=1024, le=65535)
    api_workers: int = Field(default=2, ge=1, le=8)
    api_reload: bool = Field(default=False)
    api_cors_origins: List[str] = Field(
        default=["http://localhost:3000", "http://localhost:8000"],
        description="Allowed CORS origins"
    )
    
    # ============================================
    # Database Settings
    # ============================================
    db_host: str = Field(default="postgres")
    db_port: int = Field(default=5432, ge=1024, le=65535)
    db_user: str = Field(default="postgres")
    db_password: str = Field(default="changeme123")
    db_name: str = Field(default="voc_analytics")
    db_max_connections: int = Field(default=50, ge=10, le=200)
    db_retention_days: int = Field(default=30, ge=7, le=365)
    
    @property
    def database_url(self) -> str:
        """Construct async database URL"""
        return f"postgresql+asyncpg://{self.db_user}:{self.db_password}@{self.db_host}:{self.db_port}/{self.db_name}"
    
    @property
    def database_url_sync(self) -> str:
        """Construct sync database URL for migrations"""
        return f"postgresql://{self.db_user}:{self.db_password}@{self.db_host}:{self.db_port}/{self.db_name}"
    
    # ============================================
    # Redis Settings
    # ============================================
    redis_host: str = Field(default="redis")
    redis_port: int = Field(default=6379, ge=1024, le=65535)
    redis_max_memory: str = Field(default="2gb")
    redis_ttl_posts: int = Field(default=3600, description="Cache TTL for posts in seconds")
    redis_ttl_predictions: int = Field(default=1800, description="Cache TTL for predictions")
    redis_ttl_aggregations: int = Field(default=300, description="Cache TTL for aggregations")
    
    @property
    def redis_url(self) -> str:
        """Construct Redis URL"""
        return f"redis://{self.redis_host}:{self.redis_port}/0"
    
    # ============================================
    # ML Model Settings
    # ============================================
    use_quantized_models: bool = Field(default=True, description="Use INT8 quantized models")
    max_loaded_models: int = Field(default=2, ge=1, le=5, description="Max models in memory")
    model_size: str = Field(default="small", pattern="^(tiny|small|base|large)$")
    model_device: str = Field(default="cpu", pattern="^(cpu|cuda|mps)$")
    
    # Sentiment Analysis
    sentiment_model: str = Field(default="distilroberta-base")
    sentiment_threshold_positive: float = Field(default=0.7, ge=0.5, le=1.0)
    sentiment_threshold_negative: float = Field(default=0.3, ge=0.0, le=0.5)
    
    # Classification
    classification_model: str = Field(default="distilbert-base-uncased")
    classification_categories: int = Field(default=5, ge=2, le=20)
    
    # NER
    ner_model: str = Field(default="dslim/bert-base-NER")
    ner_confidence_threshold: float = Field(default=0.85, ge=0.5, le=1.0)
    
    # Topic Modeling
    topic_model_min_cluster_size: int = Field(default=15, ge=5, le=100)
    topic_model_nr_topics: int = Field(default=20, ge=5, le=100)
    topic_model_low_memory: bool = Field(default=True)
    
    # ============================================
    # Data Ingestion Settings
    # ============================================
    batch_size: int = Field(default=50, ge=10, le=1000)
    worker_threads: int = Field(default=2, ge=1, le=8)
    max_queue_size: int = Field(default=10000, ge=100, le=100000)
    
    # Bluesky
    bluesky_websocket_url: str = Field(default="wss://jetstream2.us-east.bsky.network/subscribe")
    bluesky_keywords: str = Field(default="electric vehicle,EV,tesla,rivian,lucid,ford lightning")
    bluesky_reconnect_delay: int = Field(default=5, ge=1, le=60)
    
    @property
    def bluesky_keywords_list(self) -> List[str]:
        """Parse keywords as list"""
        return [kw.strip().lower() for kw in self.bluesky_keywords.split(",")]
    
    # Reddit
    reddit_client_id: Optional[str] = Field(default=None)
    reddit_client_secret: Optional[str] = Field(default=None)
    reddit_user_agent: str = Field(default="VoC Analytics Bot 1.0")
    reddit_subreddits: str = Field(default="electricvehicles,teslamotors,Rivian,Lucid,electriccars")
    reddit_limit: int = Field(default=100, ge=10, le=1000)
    reddit_interval_seconds: int = Field(default=300, ge=60, le=3600)
    
    @property
    def reddit_subreddits_list(self) -> List[str]:
        """Parse subreddits as list"""
        return [sub.strip() for sub in self.reddit_subreddits.split(",")]
    
    # ============================================
    # MLflow Settings
    # ============================================
    mlflow_tracking_uri: str = Field(default="http://mlflow:5000")
    mlflow_experiment_name: str = Field(default="voc_sentiment_analysis")
    mlflow_keep_top_n: int = Field(default=3, ge=1, le=10)
    mlflow_retention_days: int = Field(default=14, ge=7, le=90)
    
    # ============================================
    # Monitoring Settings
    # ============================================
    prometheus_port: int = Field(default=9090, ge=1024, le=65535)
    log_retention_days: int = Field(default=7, ge=1, le=30)
    log_max_size_mb: int = Field(default=10, ge=1, le=100)
    
    # ============================================
    # Security Settings
    # ============================================
    jwt_secret_key: str = Field(default="dev-jwt-secret-min-32-characters", min_length=32)
    jwt_algorithm: str = Field(default="HS256")
    jwt_expire_minutes: int = Field(default=60, ge=5, le=1440)
    bcrypt_rounds: int = Field(default=12, ge=4, le=16)
    
    # ============================================
    # Feature Flags
    # ============================================
    enable_bluesky: bool = Field(default=True)
    enable_reddit: bool = Field(default=True)
    enable_anomaly_detection: bool = Field(default=True)
    enable_topic_modeling: bool = Field(default=True)
    enable_websocket_updates: bool = Field(default=True)
    enable_email_alerts: bool = Field(default=False)
    enable_slack_alerts: bool = Field(default=False)
    
    # ============================================
    # Alert Configuration
    # ============================================
    alert_email_enabled: bool = Field(default=False)
    alert_email_smtp_host: Optional[str] = Field(default=None)
    alert_email_smtp_port: int = Field(default=587, ge=1, le=65535)
    alert_email_username: Optional[str] = Field(default=None)
    alert_email_password: Optional[str] = Field(default=None)
    alert_email_from: Optional[str] = Field(default=None)
    alert_email_to: Optional[str] = Field(default=None)
    
    alert_slack_enabled: bool = Field(default=False)
    alert_slack_webhook_url: Optional[str] = Field(default=None)
    
    # ============================================
    # Performance Tuning
    # ============================================
    python_max_memory_mb: int = Field(default=4096, ge=1024, le=32768)
    torch_num_threads: int = Field(default=2, ge=1, le=8)
    inference_batch_size: int = Field(default=32, ge=8, le=128)
    feature_extraction_batch_size: int = Field(default=100, ge=10, le=1000)
    
    cache_model_predictions: bool = Field(default=True)
    cache_feature_vectors: bool = Field(default=True)
    cache_aggregations: bool = Field(default=True)
    
    # ============================================
    # Development Settings
    # ============================================
    dev_mode: bool = Field(default=False)
    dev_auto_reload: bool = Field(default=False)
    dev_verbose_logging: bool = Field(default=False)
    dev_mock_ml_models: bool = Field(default=False)
    dev_sample_data_size: int = Field(default=1000, ge=10, le=100000)
    
    @field_validator("log_level")
    @classmethod
    def validate_log_level(cls, v: str) -> str:
        """Validate log level"""
        valid_levels = ["DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"]
        v = v.upper()
        if v not in valid_levels:
            raise ValueError(f"log_level must be one of {valid_levels}")
        return v
    
    @field_validator("env")
    @classmethod
    def validate_environment(cls, v: str) -> str:
        """Validate environment"""
        valid_envs = ["lightweight", "development", "staging", "production"]
        v = v.lower()
        if v not in valid_envs:
            raise ValueError(f"env must be one of {valid_envs}")
        return v
    
    def is_production(self) -> bool:
        """Check if running in production"""
        return self.env == "production"
    
    def is_lightweight(self) -> bool:
        """Check if running in lightweight mode"""
        return self.env == "lightweight"
    
    def is_development(self) -> bool:
        """Check if running in development"""
        return self.env in ["development", "lightweight"]


# Global settings instance
settings = Settings()


# Export commonly used settings
__all__ = ["settings", "Settings"]
