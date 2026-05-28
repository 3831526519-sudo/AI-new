param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "智学伴",

    [Parameter(Mandatory=$false)]
    [string]$Topic = "AI教育",

    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "$PSScriptRoot\images"
)

Add-Type -AssemblyName System.Drawing

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

# --- Helper functions ---
function New-RoundedRect($g, $pen, $brush, $x, $y, $w, $h, $r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($x, $y, $r, $r, 180, 90)
    $path.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $path.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90)
    $path.AddArc($x, $y + $h - $r, $r, $r, 90, 90)
    $path.CloseFigure()
    if ($brush) { $g.FillPath($brush, $path) }
    if ($pen) { $g.DrawPath($pen, $path) }
    $path.Dispose()
}

function Draw-Arrow($g, $pen, $x1, $y1, $x2, $y2) {
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    $angle = [Math]::Atan2($y2 - $y1, $x2 - $x1)
    $sz = 8
    $p1x = $x2 - $sz * [Math]::Cos($angle - 0.4)
    $p1y = $y2 - $sz * [Math]::Sin($angle - 0.4)
    $p2x = $x2 - $sz * [Math]::Cos($angle + 0.4)
    $p2y = $y2 - $sz * [Math]::Sin($angle + 0.4)
    $g.FillPolygon($pen.Brush, @([System.Drawing.Point]::new($x2,$y2),[System.Drawing.Point]::new($p1x,$p1y),[System.Drawing.Point]::new($p2x,$p2y)))
}

function Draw-Box($g, $x, $y, $w, $h, $text, $bgColor, $textColor) {
    $brush = New-Object System.Drawing.SolidBrush($bgColor)
    $pen = New-Object System.Drawing.Pen($bgColor, 2)
    New-RoundedRect $g $pen $brush $x $y $w $h 12
    $tf = New-Object System.Drawing.Font("Microsoft YaHei", 11, [System.Drawing.FontStyle]::Bold)
    $tb = New-Object System.Drawing.SolidBrush($textColor)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = "Center"; $sf.LineAlignment = "Center"
    $rect = New-Object System.Drawing.RectangleF($x, $y, $w, $h)
    $g.DrawString($text, $tf, $tb, $rect, $sf)
    $brush.Dispose(); $pen.Dispose(); $tf.Dispose(); $tb.Dispose(); $sf.Dispose()
}

$orange = [System.Drawing.Color]::FromArgb(255, 107, 53)
$teal = [System.Drawing.Color]::FromArgb(46, 196, 182)
$blue = [System.Drawing.Color]::FromArgb(76, 110, 245)
$white = [System.Drawing.Color]::White
$arrowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150,150,150), 2)
$titleFont = New-Object System.Drawing.Font("Microsoft YaHei", 14, [System.Drawing.FontStyle]::Bold)

Write-Host "Generating images for: $ProjectName ($Topic)" -ForegroundColor Green

# === Image 1: User Flow ===
$bmp = New-Object System.Drawing.Bitmap(900, 220)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)
$g.DrawString("${ProjectName} - 用户使用流程", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 280, 15)

$boxes = @(
    @{x=20;  y=70; w=120; h=50; t="注册绑定课程"; c=$orange},
    @{x=175; y=70; w=120; h=50; t="智能知识诊断"; c=$teal},
    @{x=330; y=70; w=130; h=50; t="AI规划学习路径"; c=$blue},
    @{x=495; y=70; w=110; h=50; t="按计划学习"; c=$orange},
    @{x=640; y=70; w=110; h=50; t="AI辅导答疑"; c=$teal},
    @{x=785; y=70; w=100; h=50; t="阶段练习"; c=$blue}
)
foreach ($b in $boxes) { Draw-Box $g $b.x $b.y $b.w $b.h $b.t $b.c $white }

for ($i = 0; $i -lt $boxes.Count - 1; $i++) {
    $x1 = $boxes[$i].x + $boxes[$i].w
    $x2 = $boxes[$i+1].x
    Draw-Arrow $g $arrowPen $x1 95 $x2 95
}

$bmp.Save("$OutputDir\userflow.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "  userflow.png OK" -ForegroundColor Gray

# === Image 2: Architecture ===
$bmp = New-Object System.Drawing.Bitmap(900, 420)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)

$g.DrawString("${ProjectName} - 系统技术架构", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 300, 10)

$layerPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(200,200,200), 1)
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255,245,238))), 20, 45, 860, 90)
$g.DrawRectangle($layerPen, 20, 45, 860, 90)
$layerFont = New-Object System.Drawing.Font("Microsoft YaHei", 10)
$g.DrawString("应用层", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 50)
Draw-Box $g 60 70 160 50 "Web端 (React)" $orange $white
Draw-Box $g 270 70 180 50 "移动端 (React Native)" $orange $white
Draw-Box $g 500 70 160 50 "教师管理端" $orange $white
Draw-Box $g 710 70 140 50 "API 网关" $blue $white

$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240,255,244))), 20, 155, 860, 100)
$g.DrawRectangle($layerPen, 20, 155, 860, 100)
$g.DrawString("服务层", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 160)
Draw-Box $g 50 180 180 55 "AI辅导引擎`nLLM + RAG" $teal $white
Draw-Box $g 260 180 180 55 "学习路径推荐`nRL + DKT" $teal $white
Draw-Box $g 470 180 160 55 "知识诊断服务" $teal $white
Draw-Box $g 660 180 160 55 "题库管理服务" $teal $white

$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(238,240,255))), 20, 275, 860, 100)
$g.DrawRectangle($layerPen, 20, 275, 860, 100)
$g.DrawString("数据层", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 280)
Draw-Box $g 60 300 180 55 "MySQL`n用户数据" $blue $white
Draw-Box $g 280 300 180 55 "MongoDB`n题库与知识" $blue $white
Draw-Box $g 500 300 180 55 "Neo4j`n知识图谱" $blue $white
Draw-Box $g 720 300 140 55 "Redis`n缓存" $blue $white

Draw-Arrow $g $arrowPen 780 120 780 180
Draw-Arrow $g $arrowPen 140 235 140 300
Draw-Arrow $g $arrowPen 350 235 350 300
Draw-Arrow $g $arrowPen 550 235 550 300
Draw-Arrow $g $arrowPen 740 235 740 300

$bmp.Save("$OutputDir\architecture.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "  architecture.png OK" -ForegroundColor Gray

# === Image 3: SWOT Analysis ===
$bmp = New-Object System.Drawing.Bitmap(800, 450)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)

$g.DrawString("${ProjectName} - SWOT 分析", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 310, 10)

$swotFont = New-Object System.Drawing.Font("Microsoft YaHei", 12, [System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font("Microsoft YaHei", 10)

function Draw-SWOTCell($g, $x, $y, $w, $h, $title, $items, $bgColor) {
    $brush = New-Object System.Drawing.SolidBrush($bgColor)
    New-RoundedRect $g $null $brush $x $y $w $h 15
    $g.DrawString($title, $swotFont, (New-Object System.Drawing.SolidBrush($white)), ($x+15), ($y+12))
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255,255,255))
    $yy = $y + 42
    foreach ($item in $items) {
        $g.DrawString($item, $bodyFont, $tb, ($x+15), $yy)
        $yy += 22
    }
    $brush.Dispose(); $tb.Dispose()
}

$green = [System.Drawing.Color]::FromArgb(46, 196, 182)
$orangeC = [System.Drawing.Color]::FromArgb(255, 107, 53)
$blueC = [System.Drawing.Color]::FromArgb(76, 110, 245)
$grayC = [System.Drawing.Color]::FromArgb(134, 142, 150)

Draw-SWOTCell $g 15 45 375 190 "S 优势" @("  AI研发能力扎实","  精准定位大学辅导空白","  在校团队理解用户需求","  轻量架构成本可控") $green
Draw-SWOTCell $g 410 45 375 190 "W 劣势" @("  商业运营经验有限","  初创阶段资金有限","  缺乏高校官方合作渠道") $orangeC
Draw-SWOTCell $g 15 250 375 190 "O 机会" @("  国家政策大力支持智慧教育","  生成式AI技术快速成熟","  大学生付费意愿逐年提升") $blueC
Draw-SWOTCell $g 410 250 375 190 "T 威胁" @("  大厂可能快速跟进竞品","  AI教育伦理监管趋严","  用户信任度建立需时间") $grayC

$bmp.Save("$OutputDir\swot.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "  swot.png OK" -ForegroundColor Gray

Write-Host "=== Images generated successfully! ===" -ForegroundColor Green
