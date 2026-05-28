import os
from PIL import Image, ImageDraw, ImageFont

STATIC_IMAGES = os.path.join(os.path.dirname(os.path.dirname(__file__)), "static", "images")

ORANGE = (255, 107, 53)
TEAL = (46, 196, 182)
BLUE = (76, 110, 245)
WHITE = (255, 255, 255)
GRAY = (134, 142, 150)
DARK = (80, 80, 80)
LIGHT_GRAY = (200, 200, 200)


def _try_font(size, bold=False):
    names = [
        "C:/Windows/Fonts/msyh.ttc",
        "C:/Windows/Fonts/msyhbd.ttc",
        "C:/Windows/Fonts/simsun.ttc",
        "/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc",
        "/usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
    ]
    for name in names:
        if os.path.exists(name):
            try:
                return ImageFont.truetype(name, size)
            except Exception:
                continue
    return ImageFont.load_default()


def _rounded_rect(draw, xy, fill, radius=12):
    x, y, w, h = xy
    draw.rounded_rectangle([x, y, x + w, y + h], radius=radius, fill=fill)


def _draw_box(draw, x, y, w, h, text, bg_color, text_color=WHITE):
    _rounded_rect(draw, (x, y, w, h), bg_color)
    font = _try_font(11, bold=True)
    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    lines = text.split("\n")
    line_h = th // max(len(lines), 1)
    start_y = y + (h - line_h * len(lines)) // 2
    for i, line in enumerate(lines):
        lw = draw.textbbox((0, 0), line, font=font)[2]
        draw.text((x + (w - lw) // 2, start_y + i * line_h), line, fill=text_color, font=font)


def generate_userflow(project_name, output_dir=None):
    output_dir = output_dir or STATIC_IMAGES
    os.makedirs(output_dir, exist_ok=True)

    w, h = 900, 220
    img = Image.new("RGB", (w, h), WHITE)
    draw = ImageDraw.Draw(img)

    title_font = _try_font(14, bold=True)
    draw.text((280, 15), f"{project_name} - 用户使用流程", fill=DARK, font=title_font)

    boxes = [
        (20, 70, 120, 50, "注册绑定课程", ORANGE),
        (175, 70, 120, 50, "智能知识诊断", TEAL),
        (330, 70, 130, 50, "AI规划学习路径", BLUE),
        (495, 70, 110, 50, "按计划学习", ORANGE),
        (640, 70, 110, 50, "AI辅导答疑", TEAL),
        (785, 70, 100, 50, "阶段练习", BLUE),
    ]

    for bx, by_, bw_, bh_, bt, bc in boxes:
        _draw_box(draw, bx, by_, bw_, bh_, bt, bc)

    # arrows between boxes
    arrow_color = (150, 150, 150)
    for i in range(len(boxes) - 1):
        x1 = boxes[i][0] + boxes[i][2]
        x2 = boxes[i + 1][0]
        y_center = 95
        draw.line([(x1, y_center), (x2, y_center)], fill=arrow_color, width=2)
        # arrowhead
        draw.polygon([(x2, y_center), (x2 - 10, y_center - 5), (x2 - 10, y_center + 5)], fill=arrow_color)

    out_path = os.path.join(output_dir, "userflow.png")
    img.save(out_path, "PNG")
    return out_path


def generate_architecture(project_name, output_dir=None):
    output_dir = output_dir or STATIC_IMAGES
    os.makedirs(output_dir, exist_ok=True)

    w, h = 900, 420
    img = Image.new("RGB", (w, h), WHITE)
    draw = ImageDraw.Draw(img)

    title_font = _try_font(14, bold=True)
    draw.text((300, 10), f"{project_name} - 系统技术架构", fill=DARK, font=title_font)

    layer_font = _try_font(10)
    arrow_color = (150, 150, 150)

    # Application Layer
    draw.rectangle([20, 45, 880, 135], fill=(255, 245, 238), outline=LIGHT_GRAY)
    draw.text((30, 50), "应用层", fill=GRAY, font=layer_font)
    _draw_box(draw, 60, 70, 160, 50, "Web端 (React)", ORANGE)
    _draw_box(draw, 270, 70, 180, 50, "移动端 (React Native)", ORANGE)
    _draw_box(draw, 500, 70, 160, 50, "教师管理端", ORANGE)
    _draw_box(draw, 710, 70, 140, 50, "API 网关", BLUE)

    # Service Layer
    draw.rectangle([20, 155, 880, 255], fill=(240, 255, 244), outline=LIGHT_GRAY)
    draw.text((30, 160), "服务层", fill=GRAY, font=layer_font)
    _draw_box(draw, 50, 180, 180, 55, "AI辅导引擎\nLLM + RAG", TEAL)
    _draw_box(draw, 260, 180, 180, 55, "学习路径推荐\nRL + DKT", TEAL)
    _draw_box(draw, 470, 180, 160, 55, "知识诊断服务", TEAL)
    _draw_box(draw, 660, 180, 160, 55, "题库管理服务", TEAL)

    # Data Layer
    draw.rectangle([20, 275, 880, 375], fill=(238, 240, 255), outline=LIGHT_GRAY)
    draw.text((30, 280), "数据层", fill=GRAY, font=layer_font)
    _draw_box(draw, 60, 300, 180, 55, "MySQL\n用户数据", BLUE)
    _draw_box(draw, 280, 300, 180, 55, "MongoDB\n题库与知识", BLUE)
    _draw_box(draw, 500, 300, 180, 55, "Neo4j\n知识图谱", BLUE)
    _draw_box(draw, 720, 300, 140, 55, "Redis\n缓存", BLUE)

    # arrows between layers
    draw.line([(780, 120), (780, 180)], fill=arrow_color, width=2)
    draw.polygon([(780, 180), (775, 170), (785, 170)], fill=arrow_color)
    for cx in [140, 350, 550, 740]:
        draw.line([(cx, 235), (cx, 300)], fill=arrow_color, width=2)
        draw.polygon([(cx, 300), (cx - 5, 290), (cx + 5, 290)], fill=arrow_color)

    out_path = os.path.join(output_dir, "architecture.png")
    img.save(out_path, "PNG")
    return out_path


def generate_swot(project_name, output_dir=None):
    output_dir = output_dir or STATIC_IMAGES
    os.makedirs(output_dir, exist_ok=True)

    w, h = 800, 450
    img = Image.new("RGB", (w, h), WHITE)
    draw = ImageDraw.Draw(img)

    title_font = _try_font(14, bold=True)
    draw.text((310, 10), f"{project_name} - SWOT 分析", fill=DARK, font=title_font)

    cell_font = _try_font(12, bold=True)
    body_font = _try_font(10)

    def draw_swot_cell(x, y, cw, ch, title, items, color):
        _rounded_rect(draw, (x, y, cw, ch), color)
        draw.text((x + 15, y + 12), title, fill=WHITE, font=cell_font)
        yy = y + 42
        for item in items:
            draw.text((x + 15, yy), item, fill=WHITE, font=body_font)
            yy += 22

    draw_swot_cell(15, 45, 375, 190, "S 优势", [
        "  AI研发能力扎实",
        "  精准定位大学辅导空白",
        "  在校团队理解用户需求",
        "  轻量架构成本可控",
    ], TEAL)

    draw_swot_cell(410, 45, 375, 190, "W 劣势", [
        "  商业运营经验有限",
        "  初创阶段资金有限",
        "  缺乏高校官方合作渠道",
    ], ORANGE)

    draw_swot_cell(15, 250, 375, 190, "O 机会", [
        "  国家政策大力支持智慧教育",
        "  生成式AI技术快速成熟",
        "  大学生付费意愿逐年提升",
    ], BLUE)

    draw_swot_cell(410, 250, 375, 190, "T 威胁", [
        "  大厂可能快速跟进竞品",
        "  AI教育伦理监管趋严",
        "  用户信任度建立需时间",
    ], GRAY)

    out_path = os.path.join(output_dir, "swot.png")
    img.save(out_path, "PNG")
    return out_path


def generate_all_images(project_name, output_dir=None):
    return {
        "userflow": generate_userflow(project_name, output_dir),
        "architecture": generate_architecture(project_name, output_dir),
        "swot": generate_swot(project_name, output_dir),
    }
