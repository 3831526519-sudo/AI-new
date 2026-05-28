Add-Type -AssemblyName System.Drawing

$imgDir = "d:\Qoder\姘碶images"
New-Item -ItemType Directory -Path $imgDir -Force | Out-Null

# --- 杈呭姪鍑芥暟 ---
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

# === 鍥?: 鐢ㄦ埛娴佺▼鍥?===
$bmp = New-Object System.Drawing.Bitmap(900, 220)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear([System.Drawing.Color]::White)

$orange = [System.Drawing.Color]::FromArgb(255, 107, 53)
$teal = [System.Drawing.Color]::FromArgb(46, 196, 182)
$blue = [System.Drawing.Color]::FromArgb(76, 110, 245)
$white = [System.Drawing.Color]::White
$arrowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150,150,150), 2)

$boxes = @(
    @{x=20;  y=70; w=120; h=50; t="娉ㄥ唽缁戝畾璇剧▼"; c=$orange},
    @{x=175; y=70; w=120; h=50; t="鏅鸿兘鐭ヨ瘑璇婃柇"; c=$teal},
    @{x=330; y=70; w=130; h=50; t="AI瑙勫垝瀛︿範璺緞"; c=$blue},
    @{x=495; y=70; w=110; h=50; t="鎸夎鍒掑涔?; c=$orange},
    @{x=640; y=70; w=110; h=50; t="AI杈呭绛旂枒"; c=$teal},
    @{x=785; y=70; w=100; h=50; t="闃舵缁冧範"; c=$blue}
)
foreach ($b in $boxes) { Draw-Box $g $b.x $b.y $b.w $b.h $b.t $b.c $white }

for ($i = 0; $i -lt $boxes.Count - 1; $i++) {
    $x1 = $boxes[$i].x + $boxes[$i].w
    $x2 = $boxes[$i+1].x
    Draw-Arrow $g $arrowPen $x1 95 $x2 95
}

$titleFont = New-Object System.Drawing.Font("Microsoft YaHei", 14, [System.Drawing.FontStyle]::Bold)
$g.DrawString("鏅哄浼?- 鐢ㄦ埛浣跨敤娴佺▼", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 280, 15)

$bmp.Save("$imgDir\userflow.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# === 鍥?: 鎶€鏈灦鏋勫浘 ===
$bmp = New-Object System.Drawing.Bitmap(900, 420)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear([System.Drawing.Color]::White)

$g.DrawString("鏅哄浼?- 绯荤粺鎶€鏈灦鏋?, $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 300, 10)

# 搴旂敤灞?
$layerPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(200,200,200), 1)
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255,245,238))), 20, 45, 860, 90)
$g.DrawRectangle($layerPen, 20, 45, 860, 90)
$layerFont = New-Object System.Drawing.Font("Microsoft YaHei", 10)
$g.DrawString("搴旂敤灞?, $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 50)
Draw-Box $g 60 70 160 50 "Web绔?(React)" $orange $white
Draw-Box $g 270 70 180 50 "绉诲姩绔?(React Native)" $orange $white
Draw-Box $g 500 70 160 50 "鏁欏笀绠＄悊绔? $orange $white
Draw-Box $g 710 70 140 50 "API 缃戝叧" $blue $white

# 鏈嶅姟灞?
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240,255,244))), 20, 155, 860, 100)
$g.DrawRectangle($layerPen, 20, 155, 860, 100)
$g.DrawString("鏈嶅姟灞?, $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 160)
Draw-Box $g 50 180 180 55 "AI杈呭寮曟搸`nLLM + RAG" $teal $white
Draw-Box $g 260 180 180 55 "瀛︿範璺緞鎺ㄨ崘`nRL + DKT" $teal $white
Draw-Box $g 470 180 160 55 "鐭ヨ瘑璇婃柇鏈嶅姟" $teal $white
Draw-Box $g 660 180 160 55 "棰樺簱绠＄悊鏈嶅姟" $teal $white

# 鏁版嵁灞?
$g.FillRectangle((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(238,240,255))), 20, 275, 860, 100)
$g.DrawRectangle($layerPen, 20, 275, 860, 100)
$g.DrawString("鏁版嵁灞?, $layerFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)), 30, 280)
Draw-Box $g 60 300 180 55 "MySQL`n鐢ㄦ埛鏁版嵁" $blue $white
Draw-Box $g 280 300 180 55 "MongoDB`n棰樺簱涓庣煡璇? $blue $white
Draw-Box $g 500 300 180 55 "Neo4j`n鐭ヨ瘑鍥捐氨" $blue $white
Draw-Box $g 720 300 140 55 "Redis`n缂撳瓨" $blue $white

# 杩炵嚎
Draw-Arrow $g $arrowPen 780 120 780 180
Draw-Arrow $g $arrowPen 140 235 140 300
Draw-Arrow $g $arrowPen 350 235 350 300
Draw-Arrow $g $arrowPen 550 235 550 300
Draw-Arrow $g $arrowPen 740 235 740 300

$bmp.Save("$imgDir\architecture.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# === 鍥?: SWOT鍒嗘瀽鍥?===
$bmp = New-Object System.Drawing.Bitmap(800, 450)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "AntiAlias"; $g.TextRenderingHint = "AntiAlias"
$g.Clear([System.Drawing.Color]::White)

$g.DrawString("SWOT 鍒嗘瀽", $titleFont, (New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80,80,80))), 310, 10)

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

Draw-SWOTCell $g 15 45 375 190 "S 浼樺娍" @("  AI鐮斿彂鑳藉姏鎵庡疄","  绮惧噯瀹氫綅澶у杈呭绌虹櫧","  鍦ㄦ牎鍥㈤槦鐞嗚В鐢ㄦ埛闇€姹?,"  杞婚噺鏋舵瀯鎴愭湰鍙帶") $green
Draw-SWOTCell $g 410 45 375 190 "W 鍔ｅ娍" @("  鍟嗕笟杩愯惀缁忛獙鏈夐檺","  鍒濆垱闃舵璧勯噾鏈夐檺","  缂轰箯楂樻牎瀹樻柟鍚堜綔娓犻亾") $orangeC
Draw-SWOTCell $g 15 250 375 190 "O 鏈轰細" @("  鍥藉鏀跨瓥澶у姏鏀寔鏅烘収鏁欒偛","  鐢熸垚寮廇I鎶€鏈揩閫熸垚鐔?,"  澶у鐢熶粯璐规剰鎰块€愬勾鎻愬崌") $blueC
Draw-SWOTCell $g 410 250 375 190 "T 濞佽儊" @("  澶у巶鍙兘蹇€熻窡杩涚珵鍝?,"  AI鏁欒偛浼︾悊鐩戠瓒嬩弗","  鐢ㄦ埛淇′换搴﹀缓绔嬮渶鏃堕棿") $grayC

$bmp.Save("$imgDir\swot.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

Write-Host "Images generated successfully!"
