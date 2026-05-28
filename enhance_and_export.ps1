Add-Type -AssemblyName System.Drawing

$imgDir = "d:\Qoder\水\images"
New-Item -ItemType Directory -Path $imgDir -Force | Out-Null

# --- Helper: rounded rect ---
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

# === Image 1: User Flow ===
$bmp = New-Object System.Drawing.Bitmap(900, 220)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)
$g.DrawString("User Flow", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 320, 15)

$labels = @("Register", "Diagnosis", "AI Path", "Study", "AI Tutor", "Practice")
$colors = @($orange, $teal, $blue, $orange, $teal, $blue)
for ($i = 0; $i -lt 6; $i++) {
    $bx = 20 + $i * 150
    Draw-Box $g $bx 70 130 50 $labels[$i] $colors[$i] $white
    if ($i -lt 5) { Draw-Arrow $g $arrowPen ($bx + 130) 95 ($bx + 150) 95 }
}
$bmp.Save("$imgDir\userflow.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# === Image 2: Architecture ===
$bmp = New-Object System.Drawing.Bitmap(900, 400)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)
$g.DrawString("System Architecture", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 280, 10)

$layerPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(200,200,200), 1)
$layerFont = New-Object System.Drawing.Font("Microsoft YaHei", 10)

# App layer
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255,245,238))), 20, 45, 860, 90)
$g.DrawRectangle($layerPen, 20, 45, 860, 90)
$g.DrawString("App Layer", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 50)
Draw-Box $g 60 70 200 50 "Web (React)" $orange $white
Draw-Box $g 300 70 220 50 "Mobile (RN)" $orange $white
Draw-Box $g 560 70 180 50 "Admin Panel" $orange $white
Draw-Box $g 770 70 100 50 "Gateway" $blue $white

# Service layer
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240,255,244))), 20, 155, 860, 100)
$g.DrawRectangle($layerPen, 20, 155, 860, 100)
$g.DrawString("Service Layer", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 160)
Draw-Box $g 50 180 180 55 "AI Tutor LLM+RAG" $teal $white
Draw-Box $g 260 180 180 55 "Path RL+DKT" $teal $white
Draw-Box $g 470 180 170 55 "Diagnosis Svc" $teal $white
Draw-Box $g 670 180 170 55 "Question Bank" $teal $white

# Data layer
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(238,240,255))), 20, 275, 860, 100)
$g.DrawRectangle($layerPen, 20, 275, 860, 100)
$g.DrawString("Data Layer", $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 280)
Draw-Box $g 60 300 180 55 "MySQL" $blue $white
Draw-Box $g 280 300 180 55 "MongoDB" $blue $white
Draw-Box $g 500 300 180 55 "Neo4j Graph" $blue $white
Draw-Box $g 720 300 140 55 "Redis" $blue $white

Draw-Arrow $g $arrowPen 820 120 820 180
Draw-Arrow $g $arrowPen 140 235 140 300
Draw-Arrow $g $arrowPen 350 235 350 300
Draw-Arrow $g $arrowPen 555 235 555 300
Draw-Arrow $g $arrowPen 755 235 755 300

$bmp.Save("$imgDir\architecture.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# === Image 3: SWOT ===
$bmp = New-Object System.Drawing.Bitmap(800, 450)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear($white)
$g.DrawString("SWOT Analysis", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 280, 10)

$swotFont = New-Object System.Drawing.Font("Microsoft YaHei", 13, [System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font("Microsoft YaHei", 10)

function Draw-SWOT($g, $x, $y, $w, $h, $title, $items, $bgColor) {
    $brush = New-Object System.Drawing.SolidBrush($bgColor)
    New-RoundedRect $g $null $brush $x $y $w $h 15
    $g.DrawString($title, $swotFont, (New-Object System.Drawing.SolidBrush($white)), ($x+15), ($y+12))
    $tb = New-Object System.Drawing.SolidBrush($white)
    $yy = $y + 45
    foreach ($item in $items) {
        $g.DrawString($item, $bodyFont, $tb, ($x+15), $yy)
        $yy += 24
    }
    $brush.Dispose(); $tb.Dispose()
}

$green = [System.Drawing.Color]::FromArgb(46, 196, 182)
$orangeC = [System.Drawing.Color]::FromArgb(255, 107, 53)
$blueC = [System.Drawing.Color]::FromArgb(76, 110, 245)
$grayC = [System.Drawing.Color]::FromArgb(134, 142, 150)

Draw-SWOT $g 15 45 375 190 "S - Strengths" @("  AI R&D capability","  Precise market positioning","  Campus team advantage","  Lightweight architecture") $green
Draw-SWOT $g 410 45 375 190 "W - Weaknesses" @("  Limited business experience","  Limited startup funding","  No official university channels") $orangeC
Draw-SWOT $g 15 250 375 190 "O - Opportunities" @("  National smart education policy","  GenAI tech maturation","  Rising student willingness to pay") $blueC
Draw-SWOT $g 410 250 375 190 "T - Threats" @("  Big tech may launch similar products","  AI education regulation tightening","  User trust takes time to build") $grayC

$bmp.Save("$imgDir\swot.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

Write-Host "=== Images generated ==="

# =====================================================
# Part 2: Enhance DOCX with colors + images, export PDF
# =====================================================
Write-Host "Opening Word..."
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0

$docPath = "d:\Qoder\水\智学伴_创业项目计划书.docx"
$pdfPath = "d:\Qoder\水\智学伴_创业项目计划书.pdf"
$doc = $word.Documents.Open($docPath)

# --- Color headings ---
# wdColorRGB
$orangeRGB = 3499775    # RGB(255,107,53) = 53*65536 + 107*256 + 255
$tealRGB = 11977774     # RGB(46,196,182) = 182*65536 + 196*256 + 46
$greenRGB = 5917754     # RGB(91,140,90) = 90*65536 + 140*256 + 91

foreach ($para in $doc.Paragraphs) {
    $styleName = $para.Style.NameLocal
    if ($styleName -match "1$") {
        # Heading 1 - orange
        $para.Range.Font.Color = $orangeRGB
        $para.Range.Font.Bold = $true
    }
    elseif ($styleName -match "2$") {
        # Heading 2 - teal
        $para.Range.Font.Color = $tealRGB
        $para.Range.Font.Bold = $true
    }
    elseif ($styleName -match "3$") {
        # Heading 3 - green
        $para.Range.Font.Color = $greenRGB
        $para.Range.Font.Bold = $true
    }
}

# --- Insert images at strategic positions ---
# Find paragraphs to insert images after
$insertPoints = @{
    "2.3 SWOT" = "$imgDir\swot.png"
    "3.2" = "$imgDir\architecture.png"
    "3.3" = "$imgDir\userflow.png"
}

foreach ($para in $doc.Paragraphs) {
    $text = $para.Range.Text.Trim()
    foreach ($key in $insertPoints.Keys) {
        if ($text.StartsWith($key) -and $text.Length -lt 30) {
            # Move to end of next paragraph (after the heading's content)
            $nextPara = $para.Next()
            if ($nextPara) {
                $range = $nextPara.Range
                $range.Collapse(0) # wdCollapseEnd
                $range.InlineShapes.AddPicture($insertPoints[$key])
                Write-Host "Inserted image after: $text"
            }
            break
        }
    }
}

# --- Export as PDF ---
# wdExportFormatPDF = 17
$doc.ExportAsFixedFormat($pdfPath, 17)
Write-Host "=== PDF exported to: $pdfPath ==="

$doc.Close($false)
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Host "Done!"
