import json
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from flask import Flask, request, Response
from lib.generator import generate_one_section

app = Flask(__name__)


@app.route("/", methods=["POST"])
@app.route("/api/generate", methods=["POST"])
def handle():
    try:
        data = request.get_json(force=True)
        section_index = int(data.get("section_index", 0))
        topic = data.get("topic", "").strip()
        project_name = data.get("project_name", "").strip()
        word_count = int(data.get("word_count", 5000))

        if not topic or not project_name:
            return Response(
                json.dumps({"error": "Missing topic or project_name"}, ensure_ascii=False),
                status=400,
                mimetype="application/json",
            )

        result = generate_one_section(section_index, topic, project_name, word_count)

        return Response(
            json.dumps(result, ensure_ascii=False),
            mimetype="application/json; charset=utf-8",
        )
    except Exception as e:
        return Response(
            json.dumps({"error": str(e)}, ensure_ascii=False),
            status=500,
            mimetype="application/json",
        )
