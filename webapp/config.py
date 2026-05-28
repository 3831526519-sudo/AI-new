import os
import json

PROJECT_ROOT = os.path.dirname(os.path.abspath(__file__))
PARENT_ROOT = os.path.dirname(PROJECT_ROOT)


def load_config():
    config = {
        "api_key": os.getenv("DEEPSEEK_API_KEY", ""),
        "model": os.getenv("DEEPSEEK_MODEL", "deepseek-chat"),
        "base_url": os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com/v1/chat/completions"),
        "temperature": float(os.getenv("DEEPSEEK_TEMPERATURE", "0.7")),
        "max_tokens": int(os.getenv("DEEPSEEK_MAX_TOKENS", "4096")),
        "max_retries": int(os.getenv("DEEPSEEK_MAX_RETRIES", "3")),
    }

    # Fallback to config.json if env vars not set
    if not config["api_key"]:
        config_path = os.path.join(PARENT_ROOT, "config.json")
        if os.path.exists(config_path):
            with open(config_path, "r", encoding="utf-8") as f:
                file_config = json.load(f)
            config["api_key"] = file_config.get("deepseek_api_key", "")
            config["model"] = file_config.get("deepseek_model", config["model"])
            config["base_url"] = file_config.get("deepseek_base_url", config["base_url"])
            config["temperature"] = file_config.get("temperature", config["temperature"])
            config["max_tokens"] = file_config.get("max_tokens_per_section", config["max_tokens"])
            config["max_retries"] = file_config.get("max_retries", config["max_retries"])

    return config
