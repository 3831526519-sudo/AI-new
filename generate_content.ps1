param(
    [Parameter(Mandatory=$true)]
    [string]$Topic,

    [Parameter(Mandatory=$true)]
    [string]$ProjectName,

    [Parameter(Mandatory=$false)]
    [string]$DocType = "创业计划书",

    [Parameter(Mandatory=$false)]
    [int]$WordCount = 5000,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

. "$scriptDir\deepseek.ps1"

# ============================================================
# System Prompt
# ============================================================
$SystemPrompt = @"
你是一位大学作业写作助手，为中国大学生生成课程作业内容。
写作要求：
- 使用中文，语言流畅正式
- 内容要充实具体，不要空洞的套话
- 数据和案例可以合理编造，但要逻辑自洽
- 团队人员使用常见的中文姓名
- 财务数据要有基本的数学合理性（收支要对得上）
- 根据目标字数控制各小节篇幅
- 严格按照"## 小节标题"的格式分隔各小节
- 每个小节标题后紧接该小节的正文内容
"@

# ============================================================
# Section Definitions for 创业计划书
# ============================================================
$AllSectionDefs = @{
    "创业计划书" = @(
        @{
            SectionTitle = "一、项目概述"
            SectionNum = 1
            Subsections = @(
                @{
                    Heading = "1.1 项目名称"
                    Placeholder = "（在此填写项目名称）"
                    Prompt = "写出项目名称和一句话定位语。格式：{项目名称}——{一句话描述}。不要写其他内容。"
                }
                @{
                    Heading = "1.2 项目背景"
                    Placeholder = "（描述项目产生的背景、市场需求、目标用户等）"
                    Prompt = "写项目背景：先写行业大趋势（引用具体报告名称和年份数据），再写当前市场的3-4个具体痛点，最后总结项目应运而生的必要性。约400-500字。"
                }
                @{
                    Heading = "1.3 项目目标"
                    Placeholder = "（明确项目要达成的目标和预期成果）"
                    Prompt = "写项目目标，分短期（1年）、中期（2-3年）、长期（3-5年）三个阶段，每个阶段包含具体可量化的指标（用户数、合作数量、营收等）。约200-300字。"
                }
                @{
                    Heading = "1.4 项目团队"
                    Placeholder = "（介绍团队成员及其背景、职责分工）"
                    Prompt = "写5人核心团队介绍。每人包含：姓名、职位、学历/专业、相关经验、在项目中负责的模块。使用常见中文姓名。约250-350字。"
                }
            )
        },
        @{
            SectionTitle = "二、市场分析"
            SectionNum = 2
            Subsections = @(
                @{
                    Heading = "2.1 目标市场"
                    Placeholder = "（描述目标市场的规模、用户特征、市场趋势等）"
                    Prompt = "写目标市场分析：先给出总体市场规模的引述数据，再描述核心用户画像（年龄段、特征、付费意愿），最后写市场趋势（AI/数字化方向利好）。约300-400字。"
                }
                @{
                    Heading = "2.2 竞争分析"
                    Placeholder = "（分析竞争对手的优势、劣势，以及市场定位）"
                    Prompt = "写竞争分析：分3类竞品（综合平台类、AI工具类、垂直教育类），每类列举1-2个具体竞品名称，分析其优劣势。最后写出本项目的差异化定位。约350-450字。"
                }
                @{
                    Heading = "2.3 SWOT分析"
                    Placeholder = "（列出项目的优势、劣势、机会和威胁）"
                    Prompt = "写SWOT分析，按S/W/O/T四个维度各列出3-4条，每条一句话。优势写技术和定位方面，劣势写经验和资金方面，机会写政策和市场方面，威胁写竞品和监管方面。约250-350字。"
                }
            )
        },
        @{
            SectionTitle = "三、产品/服务介绍"
            SectionNum = 3
            Subsections = @(
                @{
                    Heading = "3.1 产品概述与核心功能"
                    Placeholder = "（详细描述产品或服务的功能、特点、创新点等）"
                    Prompt = "写产品概述：先一句话总述产品定位，然后列出4-5个核心功能模块，每个模块用一个小段落说明功能内容和用户价值。约400-500字。"
                }
                @{
                    Heading = "3.2 技术实现"
                    Placeholder = "（说明产品或服务的技术基础、研发进度、技术难点及解决方案）"
                    Prompt = "写技术实现：分为数据层、服务层、应用层三层架构描述。提及具体技术栈（如大语言模型、RAG技术、推荐算法、前端框架、后端架构等）。再写当前研发进度。约350-450字。"
                }
                @{
                    Heading = "3.3 用户体验流程"
                    Placeholder = "（描述用户使用产品或服务的体验流程和预期效果）"
                    Prompt = "写用户体验流程：用【第一步→第二步→...】的方式描述完整的6步用户使用流程。最后写整体设计理念（如简洁、高效、有温度等）。约250-350字。"
                }
            )
        },
        @{
            SectionTitle = "四、营销策略"
            SectionNum = 4
            Subsections = @(
                @{
                    Heading = "4.1 定价策略"
                    Placeholder = "（说明产品的定价原则、价格区间、价格优势等）"
                    Prompt = "写定价策略：采用Freemium模式，分别写免费版、高级版（月卡/学期卡价格）、团队版的具体功能和定价。价格要考虑大学生消费能力（月卡10-30元区间）。约200-300字。"
                }
                @{
                    Heading = "4.2 推广策略"
                    Placeholder = "（描述产品或服务的推广方式、渠道、预期效果等）"
                    Prompt = "写推广策略：列出4-5种推广方式（校园大使、社群营销、内容营销、KOL合作、节点活动等），每种方式写1-2句具体执行方法。约300-400字。"
                }
                @{
                    Heading = "4.3 销售策略"
                    Placeholder = "（介绍销售模式、合作伙伴、销售目标等）"
                    Prompt = "写销售策略：线上自助订阅为主，线下地推为辅。写支付方式、合作伙伴类型（学生会、教务处等）、中长期销售目标。约200-300字。"
                }
            )
        },
        @{
            SectionTitle = "五、运营计划"
            SectionNum = 5
            Subsections = @(
                @{
                    Heading = "5.1 运营流程"
                    Placeholder = "（描述产品生产或服务提供的流程、时间表、质量控制等）"
                    Prompt = "写运营流程：分内容建设、技术迭代、用户服务三个阶段，每个阶段写主要工作内容、时间安排和质量保障措施。约300-400字。"
                }
                @{
                    Heading = "5.2 供应链管理"
                    Placeholder = "（说明供应链的构建、管理、优化等）"
                    Prompt = "写资源供应管理（作为软件产品，重点写技术资源而非传统供应链）：AI算力供应、数据资源获取、第三方服务接入。约200-300字。"
                }
                @{
                    Heading = "5.3 客户服务"
                    Placeholder = "（介绍客户服务的策略、流程、团队等）"
                    Prompt = "写客户服务体系：三层服务架构（AI客服→人工客服→用户反馈），加上用户成长体系（积分、等级、勋章等激励机制）。约150-250字。"
                }
            )
        },
        @{
            SectionTitle = "六、财务计划"
            SectionNum = 6
            Subsections = @(
                @{
                    Heading = "6.1 初始投资预算"
                    Placeholder = "（列出项目启动所需的初始投资明细及预算）"
                    Prompt = "写初始投资预算：分技术研发、内容建设、市场推广、运营费用、预备资金5个类目，每项给出具体金额（总计约35-50万元范围）。最后写资金来源（自筹+创业基金+天使投资）。约200-300字。"
                }
                @{
                    Heading = "6.2 收入预测"
                    Placeholder = "（提供未来几年的收入预测，包括销售量、单价等）"
                    Prompt = "写三年收入预测：每年列出注册用户数、付费转化率、付费用户数、平均客单价、年收入。第一年收入约数万元，第二年数十万元，第三年数百万元。约200-300字。"
                }
                @{
                    Heading = "6.3 成本预测"
                    Placeholder = "（提供未来几年的成本预测，包括固定成本和变动成本）"
                    Prompt = "写三年成本预测：固定成本（团队薪资、场地、服务器）和变动成本（AI算力、推广、内容更新），每年给出总成本和主要构成。约200-300字。"
                }
                @{
                    Heading = "6.4 盈亏平衡分析"
                    Placeholder = "（计算并分析盈亏平衡点，预测盈利时间）"
                    Prompt = "写盈亏平衡分析：根据前面收入和成本数据，计算第一年亏损额、第二年盈亏状况、第三年净利润。给出盈亏平衡点对应的付费用户数和达到时间。约150-250字。"
                }
            )
        },
        @{
            SectionTitle = "七、风险评估与应对"
            SectionNum = 7
            Subsections = @(
                @{
                    Heading = "7.1 风险因素"
                    Placeholder = "（列出可能面临的主要风险因素）"
                    Prompt = "写5个主要风险因素：技术风险、市场风险、运营风险、政策风险、人才风险。每个风险1-2句话说明具体表现。约200-300字。"
                }
                @{
                    Heading = "7.2 应对策略"
                    Placeholder = "（针对每个风险因素提出相应的应对措施）"
                    Prompt = "写针对上述5个风险的应对策略，每个策略2-3句话，包含具体可执行的措施。约250-350字。"
                }
            )
        },
        @{
            SectionTitle = "八、项目实施时间表"
            SectionNum = 8
            Subsections = @(
                @{
                    Heading = "8.1 实施时间表"
                    Placeholder = "（提供项目从启动到完成的详细时间表，包括关键里程碑）"
                    Prompt = "写实施时间表：从当前年月开始，分6-8个时间段（每段约2-4个月），每个时间段写主要任务和里程碑。第一阶段是产品开发和内测，中间是试点推广，后面是规模扩张。总跨度约3年。用当前年份作为起始年份。约350-500字。"
                }
            )
        },
        @{
            SectionTitle = "九、附录"
            SectionNum = 9
            Subsections = @(
                @{
                    Heading = "9.1 证明材料"
                    Placeholder = "（如市场调研报告、技术专利证书、团队成员简历等）"
                    Prompt = "列出4-5项证明材料清单，如项目申报书、团队简历、原型设计文档、用户反馈报告等。每项一句话。约100-150字。"
                }
                @{
                    Heading = "9.2 支持性文件"
                    Placeholder = "（如财务报表、合作协议、法律文件等）"
                    Prompt = "列出4项支持性文件清单，如财务预测表、市场调研报告、技术架构说明书、合作协议模板等。每项一句话。约100-150字。"
                }
            )
        }
    )
}

# ============================================================
# Get section definitions for the requested doc type
# ============================================================
$SectionDefs = $AllSectionDefs[$DocType]
if (-not $SectionDefs) {
    Write-Error "Unknown document type: $DocType. Supported: $($AllSectionDefs.Keys -join ', ')"
    exit 1
}

# ============================================================
# Fallback content generator
# ============================================================
function Get-FallbackContent {
    param(
        [string]$Heading,
        [string]$Placeholder
    )

    $genericTexts = @{
        "项目背景" = "随着社会经济的快速发展和科技的不断进步，${Topic}领域正面临前所未有的发展机遇。根据相关行业报告显示，该领域市场规模持续扩大，用户需求日益增长。然而，当前市场中仍存在服务供给不足、用户体验待优化等问题。在此背景下，${ProjectName}项目应运而生，旨在通过创新的业务模式和技术手段，为用户提供更优质的产品与服务。"
        "项目目标" = "短期目标（1年内）：完成核心产品开发与上线，在目标市场进行试点推广，积累首批种子用户。中期目标（2-3年）：优化产品功能，扩大市场覆盖范围，实现稳定营收并达到盈亏平衡。长期目标（3-5年）：将${ProjectName}打造为行业领先品牌，覆盖全国主要市场，并逐步向相关领域延伸。"
        "团队" = "本项目团队由多名核心成员组成：项目负责人负责整体规划与技术架构设计，产品与算法负责人负责核心功能设计与研发，前端开发人员负责用户界面与交互体验，后端开发人员负责服务端架构与数据安全，市场与运营人员负责品牌建设与用户增长。团队成员具备相关领域的专业知识和实践经验。"
        "目标市场" = "本项目的核心目标市场为国内相关用户群体。根据相关数据统计，该群体总规模庞大，市场潜力可观。目标用户主要具有以下特征：对新技术接受度高、对性价比敏感、具备一定的消费能力。市场趋势方面，在数字化和智能化浪潮推动下，该领域正处于高速增长期，为创新产品进入市场提供了良好窗口。"
        "竞争分析" = "目前市场上的主要竞争者可分为以下几类：第一类为综合性平台，优势在于资源丰富和品牌知名度，劣势在于个性化服务不足。第二类为工具类产品，优势在于功能强大和交互便捷，劣势在于缺乏行业专业化设计。第三类为垂直领域产品，优势在于与用户场景深度绑定，劣势在于功能相对单一。${ProjectName}的差异化定位在于专注细分场景，提供一站式解决方案。"
    }

    Write-Host "  [FALLBACK] Generating generic content for: $Heading" -ForegroundColor DarkYellow
    return "本部分为${ProjectName}在【$Heading】方面的规划内容。${ProjectName}作为${Topic}领域的创新项目，将在该方面进行深入研究和持续投入，确保项目的顺利推进和目标的实现。"
}

# ============================================================
# Parse AI response into subsections
# ============================================================
function Parse-SectionResponse {
    param(
        [string]$RawResponse,
        [array]$ExpectedSubsections
    )

    $results = @{}
    if (-not $RawResponse) {
        foreach ($sub in $ExpectedSubsections) {
            $results[$sub.Placeholder] = Get-FallbackContent -Heading $sub.Heading -Placeholder $sub.Placeholder
        }
        return $results
    }

    # Split on "## " delimiter
    $chunks = $RawResponse -split "##\s+" | Where-Object { $_ -and $_.Trim() }

    if ($chunks.Count -eq 0) {
        $sub = $ExpectedSubsections[0]
        $results[$sub.Placeholder] = $RawResponse.Trim()
        for ($i = 1; $i -lt $ExpectedSubsections.Count; $i++) {
            $s = $ExpectedSubsections[$i]
            $results[$s.Placeholder] = Get-FallbackContent -Heading $s.Heading -Placeholder $s.Placeholder
        }
        return $results
    }

    # Match chunks to expected subsections by heading text
    foreach ($sub in $ExpectedSubsections) {
        $matched = $false
        $searchKey = $sub.Heading -replace "^\d+\.\d+\s*", ""

        foreach ($chunk in $chunks) {
            if ($chunk -match [regex]::Escape($searchKey) -or $chunk.StartsWith($sub.Heading)) {
                $content = $chunk -replace "^[^\n]*\n", ""
                $results[$sub.Placeholder] = $content.Trim()
                $matched = $true
                break
            }
        }

        if (-not $matched) {
            $shortKey = $searchKey.Substring(0, [Math]::Min(4, $searchKey.Length))
            foreach ($chunk in $chunks) {
                $firstLine = ($chunk -split "\n")[0]
                if ($firstLine -match $shortKey) {
                    $content = $chunk -replace "^[^\n]*\n", ""
                    $results[$sub.Placeholder] = $content.Trim()
                    $matched = $true
                    break
                }
            }
        }

        if (-not $matched) {
            $results[$sub.Placeholder] = Get-FallbackContent -Heading $sub.Heading -Placeholder $sub.Placeholder
        }
    }

    return $results
}

# ============================================================
# Build prompt for a major section
# ============================================================
function Build-SectionPrompt {
    param(
        $SectionDef,
        [string]$Topic,
        [string]$ProjectName
    )

    $lines = @()
    $lines += "请为创业计划书撰写【$($SectionDef.SectionTitle)】章节的完整内容。"
    $lines += ""
    $lines += "项目主题：${Topic}"
    $lines += "项目名称：${ProjectName}"
    $lines += "目标总字数：${WordCount}字"
    $lines += ""
    $lines += "请按以下格式输出（必须严格使用 ## 作为小节标题前缀）："
    $lines += ""

    foreach ($sub in $SectionDef.Subsections) {
        $lines += "## $($sub.Heading)"
        $lines += "要求：$($sub.Prompt)"
        $lines += ""
    }

    return ($lines -join "`n")
}

# ============================================================
# Main: Generate content for all sections
# ============================================================
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  水课作业生成器 - AI Content Generator" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Topic      : $Topic" -ForegroundColor White
Write-Host "  Project    : $ProjectName" -ForegroundColor White
Write-Host "  DocType    : $DocType" -ForegroundColor White
Write-Host "  WordCount  : $WordCount" -ForegroundColor White
Write-Host "  DryRun     : $DryRun" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Initialize output data
$OutputData = @{
    project_name = $ProjectName
    doc_type = $DocType
    topic = $Topic
    generated_at = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
    sections = @{}
}

$totalSections = $SectionDefs.Count
$currentSection = 0
$fallbackCount = 0

foreach ($section in $SectionDefs) {
    $currentSection++
    $sectionLabel = "$currentSection/$totalSections $($section.SectionTitle)"
    Write-Host "[$sectionLabel]" -ForegroundColor Green

    if ($DryRun) {
        Write-Host "  DryRun mode - using fallback content" -ForegroundColor DarkYellow
        foreach ($sub in $section.Subsections) {
            $OutputData.sections[$sub.Placeholder] = Get-FallbackContent -Heading $sub.Heading -Placeholder $sub.Placeholder
            $fallbackCount++
        }
        continue
    }

    $userPrompt = Build-SectionPrompt -SectionDef $section -Topic $Topic -ProjectName $ProjectName

    Write-Host "  Calling DeepSeek API..." -ForegroundColor Gray
    $rawResponse = Invoke-DeepSeekWithRetry `
        -SystemPrompt $SystemPrompt `
        -UserPrompt $userPrompt `
        -MaxTokens 4096

    if (-not $rawResponse) {
        Write-Host "  API failed, using fallback for all subsections" -ForegroundColor DarkYellow
        foreach ($sub in $section.Subsections) {
            $OutputData.sections[$sub.Placeholder] = Get-FallbackContent -Heading $sub.Heading -Placeholder $sub.Placeholder
            $fallbackCount++
        }
        continue
    }

    Write-Host "  Parsing response..." -ForegroundColor Gray
    $parsed = Parse-SectionResponse -RawResponse $rawResponse -ExpectedSubsections $section.Subsections

    foreach ($key in $parsed.Keys) {
        $OutputData.sections[$key] = $parsed[$key]
    }
}

# ============================================================
# Output to content.json
# ============================================================
$outputPath = "$scriptDir\content.json"
$json = ConvertTo-Json $OutputData -Depth 5
[System.IO.File]::WriteAllText($outputPath, $json, [System.Text.UTF8Encoding]::new($true))

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Content generation complete!" -ForegroundColor Green
Write-Host "  Output: $outputPath" -ForegroundColor White
Write-Host "  Sections generated: $totalSections" -ForegroundColor White
Write-Host "  Fallbacks used: $fallbackCount" -ForegroundColor $(if ($fallbackCount -gt 0) { "Yellow" } else { "White" })
Write-Host "========================================" -ForegroundColor Green
