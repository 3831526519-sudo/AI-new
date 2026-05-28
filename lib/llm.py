import time
import logging
import requests
from lib.config import load_config

logger = logging.getLogger(__name__)


def call_deepseek(system_prompt, user_prompt, model=None, temperature=None, max_tokens=None, max_retries=None):
    config = load_config()

    model = model or config["model"]
    temperature = temperature if temperature is not None else config["temperature"]
    max_tokens = max_tokens or config["max_tokens"]
    max_retries = max_retries or config["max_retries"]

    if not config["api_key"]:
        logger.warning("DeepSeek API key not configured.")
        return None

    headers = {
        "Authorization": f"Bearer {config['api_key']}",
        "Content-Type": "application/json; charset=utf-8",
    }

    body = {
        "model": model,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
        "temperature": temperature,
        "max_tokens": max_tokens,
    }

    delay = 1
    for attempt in range(max_retries):
        try:
            resp = requests.post(config["base_url"], headers=headers, json=body, timeout=120)
            resp.raise_for_status()
            data = resp.json()
            if data.get("choices") and data["choices"][0].get("message", {}).get("content"):
                return data["choices"][0]["message"]["content"]
            logger.warning("Unexpected API response: %s", str(data)[:200])
        except Exception as e:
            logger.warning("API call failed (attempt %s/%s): %s", attempt + 1, max_retries, e)

        if attempt < max_retries - 1:
            time.sleep(delay)
            delay *= 2

    logger.warning("All %s retries exhausted.", max_retries)
    return None
