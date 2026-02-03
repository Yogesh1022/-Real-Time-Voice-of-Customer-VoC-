"""
Configuration file placeholder - __init__.py for config package
"""

from .settings import settings, Settings
from .lightweight_models import (
    LIGHTWEIGHT_MODELS,
    MODEL_LOADING_STRATEGY,
    QUANTIZATION_CONFIG,
    INFERENCE_CONFIG,
    get_model_config,
    get_total_model_size_mb
)

__all__ = [
    "settings",
    "Settings",
    "LIGHTWEIGHT_MODELS",
    "MODEL_LOADING_STRATEGY",
    "QUANTIZATION_CONFIG",
    "INFERENCE_CONFIG",
    "get_model_config",
    "get_total_model_size_mb"
]
