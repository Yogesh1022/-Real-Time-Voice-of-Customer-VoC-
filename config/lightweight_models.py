"""
Lightweight ML Model Configuration
Optimized for 30GB storage and 8-16GB RAM
"""

from typing import Dict, Any


# ============================================
# Model Registry - Lightweight Versions
# ============================================

LIGHTWEIGHT_MODELS = {
    # Sentiment Analysis (320 MB vs 1.4 GB)
    "sentiment": {
        "model_name": "distilroberta-base",
        "tokenizer": "distilroberta-base",
        "task": "sentiment-analysis",
        "quantize": True,
        "dtype": "int8",
        "max_length": 256,  # vs 512 (faster)
        "batch_size": 32,
        "cache_predictions": True,
        "expected_f1": 0.88,  # vs 0.92 for full model
        "memory_mb": 320
    },
    
    # Multi-class Classification (260 MB)
    "classification": {
        "model_name": "distilbert-base-uncased",
        "tokenizer": "distilbert-base-uncased",
        "task": "text-classification",
        "num_labels": 5,  # complaint, question, praise, feature_request, general
        "quantize": True,
        "dtype": "int8",
        "max_length": 256,
        "batch_size": 32,
        "cache_predictions": True,
        "expected_f1": 0.85,
        "memory_mb": 260
    },
    
    # Named Entity Recognition (260 MB)
    "ner": {
        "model_name": "dslim/bert-base-NER",
        "tokenizer": "dslim/bert-base-NER",
        "task": "token-classification",
        "quantize": True,
        "dtype": "int8",
        "max_length": 256,
        "batch_size": 16,  # Smaller for token classification
        "confidence_threshold": 0.85,
        "cache_predictions": True,
        "expected_f1": 0.90,
        "memory_mb": 260
    },
    
    # Sentence Embeddings (80 MB vs 120 MB)
    "embeddings": {
        "model_name": "sentence-transformers/all-MiniLM-L6-v2",
        "task": "feature-extraction",
        "quantize": False,  # Already lightweight
        "device": "cpu",
        "normalize": True,
        "batch_size": 64,
        "dimension": 384,
        "cache_vectors": True,
        "memory_mb": 80
    },
    
    # Topic Modeling (150 MB quantized)
    "topic_model": {
        "embedding_model": "sentence-transformers/all-MiniLM-L6-v2",
        "min_cluster_size": 15,  # vs 10
        "nr_topics": 20,  # vs auto (controlled size)
        "low_memory": True,
        "reduce_frequent_words": True,
        "calculate_probabilities": False,  # Save memory
        "quantize": True,
        "expected_coherence": 0.65,
        "memory_mb": 150
    },
    
    # Clustering (Lightweight - no model file)
    "clustering": {
        "algorithm": "MiniBatchKMeans",
        "n_clusters": 20,
        "batch_size": 1000,
        "max_iter": 100,
        "n_init": 3,  # vs 10 (faster)
        "use_umap": True,
        "umap_components": 50,  # vs 100
        "memory_mb": 50
    },
    
    # Anomaly Detection (Lightweight - no model file)
    "anomaly": {
        "algorithm": "IsolationForest",
        "contamination": 0.05,
        "n_estimators": 100,
        "max_samples": 256,
        "max_features": 1.0,
        "bootstrap": False,
        "memory_mb": 30
    },
    
    # Urgency Scoring (Lightweight gradient boosting)
    "urgency": {
        "algorithm": "LightGBM",
        "num_leaves": 31,
        "max_depth": 5,
        "learning_rate": 0.1,
        "n_estimators": 100,
        "min_child_samples": 20,
        "memory_mb": 20
    }
}


# ============================================
# Model Loading Strategy
# ============================================

MODEL_LOADING_STRATEGY = {
    # Lazy loading - load only when needed
    "lazy_loading": True,
    
    # Maximum models in memory simultaneously
    "max_loaded_models": 2,
    
    # Models to preload at startup (most frequently used)
    "preload_models": ["sentiment", "embeddings"],
    
    # Model eviction policy (LRU - Least Recently Used)
    "eviction_policy": "lru",
    
    # Cache model outputs
    "cache_outputs": True,
    "cache_ttl_seconds": 3600  # 1 hour
}


# ============================================
# Quantization Configuration
# ============================================

QUANTIZATION_CONFIG = {
    "enabled": True,
    "dtype": "int8",  # 8-bit integer (4x smaller)
    "calibration_samples": 100,
    "per_channel": True,
    "observe_variance": True
}


# ============================================
# Inference Configuration
# ============================================

INFERENCE_CONFIG = {
    "device": "cpu",  # Force CPU for student laptops
    "num_threads": 2,  # Control CPU usage
    "batch_size_default": 32,
    "max_length_default": 256,
    "use_cache": True,
    "use_fp16": False,  # Disable on CPU
    "optimize_for_inference": True
}


# ============================================
# Feature Engineering Settings
# ============================================

FEATURE_CONFIG = {
    "extract_basic_features": True,
    "extract_sentiment_features": True,
    "extract_topic_features": True,
    "extract_entity_features": True,
    
    # Reduce feature dimensionality
    "max_tfidf_features": 100,  # vs 500
    "max_ngram_features": 50,   # vs 200
    
    # Cache feature vectors
    "cache_features": True,
    "feature_cache_size_mb": 500
}


# ============================================
# Model-Specific Hyperparameters
# ============================================

HYPERPARAMETERS = {
    "sentiment": {
        "positive_threshold": 0.7,
        "negative_threshold": 0.3,
        "neutral_range": (0.3, 0.7)
    },
    
    "classification": {
        "categories": [
            "complaint",
            "question",
            "praise",
            "feature_request",
            "general"
        ],
        "min_confidence": 0.6
    },
    
    "ner": {
        "entity_types": [
            "BRAND",      # Tesla, Rivian, Lucid
            "MODEL",      # Model 3, R1T, Air
            "FEATURE",    # autopilot, range, charging
            "LOCATION",   # Supercharger locations
            "PERSON"      # Elon Musk, etc.
        ],
        "min_confidence": 0.85
    },
    
    "topic_model": {
        "topics": [
            "Battery & Range",
            "Charging Infrastructure",
            "Autopilot/FSD",
            "Build Quality",
            "Customer Service",
            "Pricing & Value",
            "Delivery Experience",
            "Software Updates",
            "Competition",
            "Environmental Impact"
        ],
        "update_interval_minutes": 60
    },
    
    "anomaly": {
        "z_score_threshold": 3.0,
        "spike_multiplier": 2.5,
        "min_samples_required": 100
    }
}


# ============================================
# Performance Optimization
# ============================================

OPTIMIZATION_CONFIG = {
    # PyTorch optimizations
    "torch_num_threads": 2,
    "torch_num_interop_threads": 1,
    "torch_compile": False,  # Disable on lightweight
    
    # Memory management
    "clear_cache_after_inference": True,
    "gc_after_batch": True,
    "max_memory_mb": 2048,  # 2GB limit for ML
    
    # Batch processing
    "dynamic_batching": True,
    "max_batch_wait_ms": 100,
    
    # Model caching
    "model_cache_dir": "/root/.cache/huggingface",
    "clear_unused_models_interval_minutes": 30
}


# ============================================
# Model Paths
# ============================================

MODEL_PATHS = {
    "cache_dir": "/root/.cache/huggingface",
    "local_models_dir": "./models",
    "mlflow_models_dir": "./mlruns",
    "custom_models_dir": "./models/custom"
}


# ============================================
# Training Configuration (for retraining)
# ============================================

TRAINING_CONFIG = {
    "enabled": False,  # Disable by default in lightweight mode
    "batch_size": 16,
    "learning_rate": 2e-5,
    "epochs": 3,
    "warmup_steps": 500,
    "weight_decay": 0.01,
    "gradient_accumulation_steps": 2,
    "fp16": False,  # Disable on CPU
    "save_strategy": "epoch",
    "evaluation_strategy": "epoch",
    "save_total_limit": 3,  # Keep only top 3 checkpoints
    "load_best_model_at_end": True,
    "metric_for_best_model": "f1"
}


# ============================================
# Validation & Testing
# ============================================

VALIDATION_CONFIG = {
    "validate_on_startup": True,
    "run_inference_test": True,
    "test_samples": 10,
    "expected_latency_ms": 100,
    "alert_on_failure": True
}


def get_model_config(model_name: str) -> Dict[str, Any]:
    """
    Get configuration for a specific model
    
    Args:
        model_name: Name of the model (sentiment, classification, ner, etc.)
        
    Returns:
        Model configuration dictionary
    """
    if model_name not in LIGHTWEIGHT_MODELS:
        raise ValueError(f"Unknown model: {model_name}. Available: {list(LIGHTWEIGHT_MODELS.keys())}")
    
    config = LIGHTWEIGHT_MODELS[model_name].copy()
    
    # Add global settings
    config["loading_strategy"] = MODEL_LOADING_STRATEGY
    config["quantization"] = QUANTIZATION_CONFIG if config.get("quantize", False) else None
    config["inference"] = INFERENCE_CONFIG
    config["optimization"] = OPTIMIZATION_CONFIG
    
    # Add model-specific hyperparameters
    if model_name in HYPERPARAMETERS:
        config["hyperparameters"] = HYPERPARAMETERS[model_name]
    
    return config


def get_total_model_size_mb() -> int:
    """Calculate total model size in MB"""
    return sum(model.get("memory_mb", 0) for model in LIGHTWEIGHT_MODELS.values())


def get_preload_models() -> list:
    """Get list of models to preload"""
    return MODEL_LOADING_STRATEGY["preload_models"]


# Summary
SUMMARY = {
    "total_models": len(LIGHTWEIGHT_MODELS),
    "total_size_mb": get_total_model_size_mb(),
    "preload_models": get_preload_models(),
    "max_loaded_simultaneously": MODEL_LOADING_STRATEGY["max_loaded_models"],
    "quantization_enabled": QUANTIZATION_CONFIG["enabled"],
    "expected_memory_usage_mb": 1500,  # Peak usage with 2 models loaded
    "target_storage_gb": 3  # All models cached
}


if __name__ == "__main__":
    # Print configuration summary
    print("=" * 60)
    print("LIGHTWEIGHT ML MODEL CONFIGURATION")
    print("=" * 60)
    print(f"Total Models: {SUMMARY['total_models']}")
    print(f"Total Size: {SUMMARY['total_size_mb']} MB ({SUMMARY['total_size_mb'] / 1024:.2f} GB)")
    print(f"Expected Memory Usage: {SUMMARY['expected_memory_usage_mb']} MB")
    print(f"Target Storage: {SUMMARY['target_storage_gb']} GB")
    print(f"Preload Models: {', '.join(SUMMARY['preload_models'])}")
    print(f"Max Loaded Simultaneously: {SUMMARY['max_loaded_simultaneously']}")
    print(f"Quantization: {'Enabled' if SUMMARY['quantization_enabled'] else 'Disabled'}")
    print("=" * 60)
    
    # Print individual model details
    print("\nModel Details:")
    print("-" * 60)
    for name, config in LIGHTWEIGHT_MODELS.items():
        print(f"{name.upper()}")
        print(f"  Model: {config.get('model_name', config.get('algorithm', 'N/A'))}")
        print(f"  Memory: {config['memory_mb']} MB")
        print(f"  Quantized: {config.get('quantize', False)}")
        if 'expected_f1' in config:
            print(f"  Expected F1: {config['expected_f1']}")
        print()
