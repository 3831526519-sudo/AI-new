import json
import logging
import os
import threading
from flask import Flask, render_template, request, Response
from services.generator import generate_all_sections
from services.renderer import generate_all_images

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Global store for generation results (in-memory; use session or DB for production)
_store = {}
_lock = threading.Lock()


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/api/generate", methods=["POST"])
def generate():
    data = request.get_json()
    topic = data.get("topic", "").strip()
    project_name = data.get("project_name", "").strip()
    word_count = int(data.get("word_count", 5000))
    gen_images = data.get("gen_images", False)

    if not topic or not project_name:
        return {"error": "请填写项目主题和项目名称"}, 400

    def stream():
        all_sections = {}

        for idx, total, section_title, parsed in generate_all_sections(topic, project_name, word_count):
            for k, v in parsed.items():
                all_sections[k] = v

            payload = json.dumps({
                "type": "section",
                "idx": idx,
                "total": total,
                "title": section_title,
                "subsections": parsed,
            }, ensure_ascii=False)
            yield f"data: {payload}\n\n"

        # Generate images if requested
        images = {}
        if gen_images:
            try:
                images = generate_all_images(project_name)
            except Exception as e:
                logger.warning("Image generation failed: %s", e)

        # Build final result
        result = {
            "project_name": project_name,
            "doc_type": "创业计划书",
            "topic": topic,
            "sections": all_sections,
        }

        with _lock:
            _store[project_name] = {
                "result": result,
                "images": images,
            }

        final = json.dumps({
            "type": "complete",
            "project_name": project_name,
            "images": {k: "/static/images/" + os.path.basename(v) for k, v in images.items()},
        }, ensure_ascii=False)
        yield f"data: {final}\n\n"

    return Response(stream(), mimetype="text/event-stream")


@app.route("/api/result/<project_name>")
def get_result(project_name):
    with _lock:
        entry = _store.get(project_name)
    if not entry:
        return {"error": "not found"}, 404
    return entry["result"]


@app.route("/result")
def result_page():
    project_name = request.args.get("project_name", "")
    return render_template("result.html", project_name=project_name)


@app.route("/api/pdf", methods=["POST"])
def download_pdf():
    from weasyprint import HTML

    data = request.get_json()
    html_content = data.get("html", "")

    if not html_content:
        return {"error": "no html"}, 400

    full_html = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<style>
  @page {{ size: A4; margin: 2cm; }}
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{ font-family: "Microsoft YaHei", "微软雅黑", "SimSun", sans-serif; color: #333; line-height: 1.8; background: #fff; padding: 40px 60px; }}
  .cover {{ text-align: center; padding: 120px 0 80px; page-break-after: always; }}
  .cover h1 {{ font-size: 42px; color: #FF6B35; margin-bottom: 10px; letter-spacing: 4px; }}
  .cover .subtitle {{ font-size: 22px; color: #2EC4B6; font-weight: 600; margin-bottom: 60px; }}
  .cover .divider {{ width: 120px; height: 4px; background: linear-gradient(90deg, #FF6B35, #2EC4B6); margin: 40px auto; border-radius: 2px; }}
  .cover .info {{ font-size: 14px; color: #666; margin-top: 60px; }}
  h1.section {{ font-size: 28px; color: #FF6B35; border-bottom: 3px solid #FF6B35; padding-bottom: 8px; margin: 50px 0 20px; page-break-before: always; }}
  h1.section:first-of-type {{ page-break-before: avoid; }}
  h2 {{ font-size: 20px; color: #2EC4B6; margin: 30px 0 12px; padding-left: 12px; border-left: 4px solid #2EC4B6; }}
  p {{ margin: 8px 0; text-indent: 2em; text-align: justify; }}
  p.no-indent {{ text-indent: 0; }}
  .highlight-box {{ background: #FFF5EE; border-radius: 12px; padding: 20px 24px; margin: 16px 0; border: 1px solid #E8E8E8; }}
  .highlight-box p {{ text-indent: 0; margin: 6px 0; }}
  .swot-grid {{ display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin: 20px 0; }}
  .swot-cell {{ border-radius: 10px; padding: 18px; color: #fff; }}
  .swot-cell h3 {{ color: #fff; }}
  .swot-s {{ background: #2EC4B6; }}
  .swot-w {{ background: #FF6B35; }}
  .swot-o {{ background: #4C6EF5; }}
  .swot-t {{ background: #868E96; }}
  .timeline {{ position: relative; margin: 20px 0 20px 30px; padding-left: 30px; border-left: 3px solid #2EC4B6; }}
  .timeline-item {{ position: relative; margin-bottom: 20px; }}
  .timeline-item .time {{ font-weight: bold; color: #FF6B35; font-size: 14px; }}
  .timeline-item .desc {{ color: #555; font-size: 14px; }}
  table {{ width: 100%; border-collapse: collapse; margin: 16px 0; }}
  th {{ background: #FF6B35; color: #fff; padding: 10px 14px; text-align: left; font-size: 14px; }}
  td {{ padding: 10px 14px; border-bottom: 1px solid #EEE; font-size: 14px; }}
  .total-row td {{ font-weight: bold; background: #FFF0E6; color: #FF6B35; }}
  .feature-cards {{ display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin: 16px 0; }}
  .feature-card {{ background: #fff; border-radius: 10px; padding: 16px; border: 1px solid #E8E8E8; }}
  .feature-card h3 {{ color: #2EC4B6; font-size: 15px; margin: 0 0 6px; }}
  .feature-card p {{ text-indent: 0; font-size: 13px; color: #666; margin: 0; }}
  .risk-tags {{ display: flex; flex-wrap: wrap; gap: 10px; margin: 14px 0; }}
  .risk-tag {{ background: #FFF0E6; border: 1px solid #FFD0B0; border-radius: 20px; padding: 6px 16px; font-size: 13px; color: #FF6B35; }}
  .footer {{ text-align: center; color: #CCC; font-size: 12px; margin-top: 60px; padding-top: 20px; border-top: 1px solid #EEE; }}
  @media print {{
    body {{ padding: 0; }}
    h1.section {{ page-break-before: always; }}
  }}
</style>
</head>
<body>
{html_content}
</body>
</html>"""

    pdf_bytes = HTML(string=full_html).write_pdf()

    resp = Response(pdf_bytes, mimetype="application/pdf")
    resp.headers["Content-Disposition"] = "attachment; filename=plan.pdf"
    return resp


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=True)
