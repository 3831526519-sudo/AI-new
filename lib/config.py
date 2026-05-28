import os


def load_config():
    return {
        "api_key": os.getenv("DEEPSEEK_API_KEY", ""),
        "model": os.getenv("DEEPSEEK_MODEL", "deepseek-chat"),
        "base_url": os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com/v1/chat/completions"),
        "temperature": float(os.getenv("DEEPSEEK_TEMPERATURE", "0.7")),
        "max_tokens": int(os.getenv("DEEPSEEK_MAX_TOKENS", "4096")),
        "max_retries": int(os.getenv("DEEPSEEK_MAX_RETRIES", "3")),
    }
