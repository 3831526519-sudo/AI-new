import re
import logging
from services.llm import call_deepseek_with_retry

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """你是一位大学作业写作助手，为中国大学生生成课程作业内容。
写作要求：
- 使用中文，语言流畅正式
- 内容要充实具体，不要空洞的套话
- 数据和案例可以合理编造，但要逻辑自洽
- 团队人员使用常见的中文姓名
- 财务数据要有基本的数学合理性（收支要对得上）
- 根据目标字数控制各小节篇幅
- 严格按照"## 小节标题"的格式分隔各小节
- 每个小节标题后紧接该小节的正文内容"""

SECTION_DEFS = [
    {
        "section_title": "一、项目概述",
        "section_num": 1,
        "subsections": [
            {"heading": "1.1 项目名称", "placeholder": "（在此填写项目名称）",
             "prompt": "写出项目名称和一句话定位语。格式：{项目名称}——{一句话描述}。不要写其他内容。"},
            {"heading": "1.2 项目背景", "placeholder": "（描述项目产生的背景、市场需求、目标用户等）",
             "prompt": "写项目背景：先写行业大趋势（引用具体报告名称和年份数据），再写当前市场的3-4个具体痛点，最后总结项目应运而生的必要性。约400-500字。"},
            {"heading": "1.3 项目目标", "placeholder": "（明确项目要达成的目标和预期成果）",
             "prompt": "写项目目标，分短期（1年）、中期（2-3年）、长期（3-5年）三个阶段，每个阶段包含具体可量化的指标（用户数、合作数量、营收等）。约200-300字。"},
            {"heading": "1.4 项目团队", "placeholder": "（介绍团队成员及其背景、职责分工）",
             "prompt": "写5人核心团队介绍。每人包含：姓名、职位、学历/专业、相关经验、在项目中负责的模块。使用常见中文姓名。约250-350字。"},
        ],
    },
    {
        "section_title": "二、市场分析",
        "section_num": 2,
        "subsections": [
            {"heading": "2.1 目标市场", "placeholder": "（描述目标市场的规模、用户特征、市场趋势等）",
             "prompt": "写目标市场分析：先给出总体市场规模的引述数据，再描述核心用户画像（年龄段、特征、付费意愿），最后写市场趋势（AI/数字化方向利好）。约300-400字。"},
            {"heading": "2.2 竞争分析", "placeholder": "（分析竞争对手的优势、劣势，以及市场定位）",
             "prompt": "写竞争分析：分3类竞品（综合平台类、AI工具类、垂直教育类），每类列举1-2个具体竞品名称，分析其优劣势。最后写出本项目的差异化定位。约350-450字。"},
            {"heading": "2.3 SWOT分析", "placeholder": "（列出项目的优势、劣势、机会和威胁）",
             "prompt": "写SWOT分析，按S/W/O/T四个维度各列出3-4条，每条一句话。优势写技术和定位方面，劣势写经验和资金方面，机会写政策和市场方面，威胁写竞品和监管方面。约250-350字。"},
        ],
    },
    {
        "section_title": "三、产品/服务介绍",
        "section_num": 3,
        "subsections": [
            {"heading": "3.1 产品概述与核心功能", "placeholder": "（详细描述产品或服务的功能、特点、创新点等）",
             "prompt": "写产品概述：先一句话总述产品定位，然后列出4-5个核心功能模块，每个模块用一个小段落说明功能内容和用户价值。约400-500字。"},
            {"heading": "3.2 技术实现", "placeholder": "（说明产品或服务的技术基础、研发进度、技术难点及解决方案）",
             "prompt": "写技术实现：分为数据层、服务层、应用层三层架构描述。提及具体技术栈（如大语言模型、RAG技术、推荐算法、前端框架、后端架构等）。再写当前研发进度。约350-450字。"},
            {"heading": "3.3 用户体验流程", "placeholder": "（描述用户使用产品或服务的体验流程和预期效果）",
             "prompt": "写用户体验流程：用【第一步→第二步→...】的方式描述完整的6步用户使用流程。最后写整体设计理念（如简洁、高效、有温度等）。约250-350字。"},
        ],
    },
    {
        "section_title": "四、营销策略",
        "section_num": 4,
        "subsections": [
            {"heading": "4.1 定价策略", "placeholder": "（说明产品的定价原则、价格区间、价格优势等）",
             "prompt": "写定价策略：采用Freemium模式，分别写免费版、高级版（月卡/学期卡价格）、团队版的具体功能和定价。价格要考虑大学生消费能力（月卡10-30元区间）。约200-300字。"},
            {"heading": "4.2 推广策略", "placeholder": "（描述产品或服务的推广方式、渠道、预期效果等）",
             "prompt": "写推广策略：列出4-5种推广方式（校园大使、社群营销、内容营销、KOL合作、节点活动等），每种方式写1-2句具体执行方法。约300-400字。"},
            {"heading": "4.3 销售策略", "placeholder": "（介绍销售模式、合作伙伴、销售目标等）",
             "prompt": "写销售策略：线上自助订阅为主，线下地推为辅。写支付方式、合作伙伴类型（学生会、教务处等）、中长期销售目标。约200-300字。"},
        ],
    },
    {
        "section_title": "五、运营计划",
        "section_num": 5,
        "subsections": [
            {"heading": "5.1 运营流程", "placeholder": "（描述产品生产或服务提供的流程、时间表、质量控制等）",
             "prompt": "写运营流程：分内容建设、技术迭代、用户服务三个阶段，每个阶段写主要工作内容、时间安排和质量保障措施。约300-400字。"},
            {"heading": "5.2 供应链管理", "placeholder": "（说明供应链的构建、管理、优化等）",
             "prompt": "写资源供应管理（作为软件产品，重点写技术资源而非传统供应链）：AI算力供应、数据资源获取、第三方服务接入。约200-300字。"},
            {"heading": "5.3 客户服务", "placeholder": "（介绍客户服务的策略、流程、团队等）",
             "prompt": "写客户服务体系：三层服务架构（AI客服→人工客服→用户反馈），加上用户成长体系（积分、等级、勋章等激励机制）。约150-250字。"},
        ],
    },
    {
        "section_title": "六、财务计划",
        "section_num": 6,
        "subsections": [
            {"heading": "6.1 初始投资预算", "placeholder": "（列出项目启动所需的初始投资明细及预算）",
             "prompt": "写初始投资预算：分技术研发、内容建设、市场推广、运营费用、预备资金5个类目，每项给出具体金额（总计约35-50万元范围）。最后写资金来源（自筹+创业基金+天使投资）。约200-300字。"},
            {"heading": "6.2 收入预测", "placeholder": "（提供未来几年的收入预测，包括销售量、单价等）",
             "prompt": "写三年收入预测：每年列出注册用户数、付费转化率、付费用户数、平均客单价、年收入。第一年收入约数万元，第二年数十万元，第三年数百万元。约200-300字。"},
            {"heading": "6.3 成本预测", "placeholder": "（提供未来几年的成本预测，包括固定成本和变动成本）",
             "prompt": "写三年成本预测：固定成本（团队薪资、场地、服务器）和变动成本（AI算力、推广、内容更新），每年给出总成本和主要构成。约200-300字。"},
            {"heading": "6.4 盈亏平衡分析", "placeholder": "（计算并分析盈亏平衡点，预测盈利时间）",
             "prompt": "写盈亏平衡分析：根据前面收入和成本数据，计算第一年亏损额、第二年盈亏状况、第三年净利润。给出盈亏平衡点对应的付费用户数和达到时间。约150-250字。"},
        ],
    },
    {
        "section_title": "七、风险评估与应对",
        "section_num": 7,
        "subsections": [
            {"heading": "7.1 风险因素", "placeholder": "（列出可能面临的主要风险因素）",
             "prompt": "写5个主要风险因素：技术风险、市场风险、运营风险、政策风险、人才风险。每个风险1-2句话说明具体表现。约200-300字。"},
            {"heading": "7.2 应对策略", "placeholder": "（针对每个风险因素提出相应的应对措施）",
             "prompt": "写针对上述5个风险的应对策略，每个策略2-3句话，包含具体可执行的措施。约250-350字。"},
        ],
    },
    {
        "section_title": "八、项目实施时间表",
        "section_num": 8,
        "subsections": [
            {"heading": "8.1 实施时间表", "placeholder": "（提供项目从启动到完成的详细时间表，包括关键里程碑）",
             "prompt": "写实施时间表：从当前年月开始，分6-8个时间段（每段约2-4个月），每个时间段写主要任务和里程碑。第一阶段是产品开发和内测，中间是试点推广，后面是规模扩张。总跨度约3年。用当前年份作为起始年份。约350-500字。"},
        ],
    },
    {
        "section_title": "九、附录",
        "section_num": 9,
        "subsections": [
            {"heading": "9.1 证明材料", "placeholder": "（如市场调研报告、技术专利证书、团队成员简历等）",
             "prompt": "列出4-5项证明材料清单，如项目申报书、团队简历、原型设计文档、用户反馈报告等。每项一句话。约100-150字。"},
            {"heading": "9.2 支持性文件", "placeholder": "（如财务报表、合作协议、法律文件等）",
             "prompt": "列出4项支持性文件清单，如财务预测表、市场调研报告、技术架构说明书、合作协议模板等。每项一句话。约100-150字。"},
        ],
    },
]


def get_fallback_content(heading, placeholder, topic, project_name):
    return f"本部分为{project_name}在【{heading}】方面的规划内容。{project_name}作为{topic}领域的创新项目，将在该方面进行深入研究和持续投入，确保项目的顺利推进和目标的实现。"


def parse_section_response(raw_response, expected_subsections):
    results = {}

    if not raw_response:
        for sub in expected_subsections:
            results[sub["placeholder"]] = None
        return results

    chunks = [c.strip() for c in re.split(r"##\s+", raw_response) if c and c.strip()]

    if not chunks:
        results[expected_subsections[0]["placeholder"]] = raw_response.strip()
        for sub in expected_subsections[1:]:
            results[sub["placeholder"]] = None
        return results

    for sub in expected_subsections:
        matched = False
        search_key = re.sub(r"^\d+\.\d+\s*", "", sub["heading"])

        for chunk in chunks:
            first_line = chunk.split("\n")[0] if chunk else ""
            if search_key in first_line or chunk.startswith(sub["heading"]):
                content = chunk.split("\n", 1)[1].strip() if "\n" in chunk else ""
                results[sub["placeholder"]] = content
                matched = True
                break

        if not matched:
            short_key = search_key[:4]
            for chunk in chunks:
                first_line = chunk.split("\n")[0] if chunk else ""
                if short_key in first_line:
                    content = chunk.split("\n", 1)[1].strip() if "\n" in chunk else ""
                    results[sub["placeholder"]] = content
                    matched = True
                    break

        if not matched:
            results[sub["placeholder"]] = None

    return results


def build_section_prompt(section_def, topic, project_name, word_count):
    lines = [
        f"请为创业计划书撰写【{section_def['section_title']}】章节的完整内容。",
        "",
        f"项目主题：{topic}",
        f"项目名称：{project_name}",
        f"目标总字数：{word_count}字",
        "",
        "请按以下格式输出（必须严格使用 ## 作为小节标题前缀）：",
        "",
    ]
    for sub in section_def["subsections"]:
        lines.append(f"## {sub['heading']}")
        lines.append(f"要求：{sub['prompt']}")
        lines.append("")

    return "\n".join(lines)


def generate_all_sections(topic, project_name, word_count=5000, progress_callback=None):
    """Generator that yields (idx, total, section_title, subsections_dict) for SSE streaming."""

    total = len(SECTION_DEFS)

    for idx, section in enumerate(SECTION_DEFS):
        user_prompt = build_section_prompt(section, topic, project_name, word_count)
        raw = call_deepseek_with_retry(SYSTEM_PROMPT, user_prompt)

        parsed = parse_section_response(raw, section["subsections"])

        for placeholder, content in parsed.items():
            if content is None:
                heading = ""
                for sub in section["subsections"]:
                    if sub["placeholder"] == placeholder:
                        heading = sub["heading"]
                        break
                parsed[placeholder] = get_fallback_content(heading, placeholder, topic, project_name)
                logger.info("Fallback: %s", placeholder[:30])

        yield idx + 1, total, section["section_title"], parsed
