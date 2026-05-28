param(
    [Parameter(Mandatory=$false)]
    [string]$ContentFile = "$PSScriptRoot\content.json",

    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "项目",

    [Parameter(Mandatory=$false)]
    [string]$DocType = "创业计划书",

    [Parameter(Mandatory=$false)]
    [string]$TemplatePath = "$PSScriptRoot\大学生创业项目计划书模板.docx"
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$imgDir = "$scriptDir\images"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PDF/DOCX Export - Word COM" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Project : $ProjectName" -ForegroundColor White
Write-Host "  DocType : $DocType" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================
# Build replacements hashtable from content.json (AI output)
#    or from hardcoded fallback if JSON not found
# ============================================================
$replacements = @{}

if (Test-Path $ContentFile) {
    Write-Host "Loading content from: $ContentFile" -ForegroundColor Green
    $contentData = Get-Content $ContentFile -Raw -Encoding UTF8 | ConvertFrom-Json

    $sectionCount = 0
    foreach ($prop in $contentData.sections.PSObject.Properties) {
        $placeholderKey = $prop.Name
        $placeholderValue = $prop.Value
        $replacements[$placeholderKey] = $placeholderValue
        $sectionCount++
    }
    Write-Host "  Loaded $sectionCount content sections" -ForegroundColor Gray

    # Also update project name if available
    if ($contentData.project_name) {
        $ProjectName = $contentData.project_name
    }
}
else {
    Write-Warning "content.json not found at: $ContentFile"
    Write-Warning "Run generate_content.ps1 first, or continuing with empty content."
}

# Always add these two template-level replacements
$replacements["大学生创业项目计划书模板"] = "大学生创业项目计划书"
$replacements["（在此填写项目名称）"] = "${ProjectName}——创新项目计划"

Write-Host "Checking Word availability..." -ForegroundColor Gray
try {
    $word = New-Object -ComObject Word.Application
    $wordVersion = $word.Version
    Write-Host "  Word version: $wordVersion - OK" -ForegroundColor Green
}
catch {
    Write-Error "Microsoft Word not found. Please install Word to export DOCX/PDF."
    exit 1
}

$word.Visible = $false
$word.DisplayAlerts = 0

# ============================================================
# Open template and apply content
# ============================================================
Write-Host "Opening template: $TemplatePath" -ForegroundColor Gray
if (-not (Test-Path $TemplatePath)) {
    Write-Error "Template not found: $TemplatePath"
    $word.Quit()
    exit 1
}

$doc = $word.Documents.Open($TemplatePath)
Write-Host "  Template opened." -ForegroundColor Gray

# --- Heading colors (Word BGR format: R + G*256 + B*65536) ---
$orangeRGB = 53 + 107*256 + 255*65536
$tealRGB = 182 + 196*256 + 46*65536
$greenRGB = 90 + 140*256 + 91*65536

Write-Host "Applying heading colors..." -ForegroundColor Gray
foreach ($para in $doc.Paragraphs) {
    $sn = $para.Style.NameLocal
    if ($sn -eq "heading 1" -or $sn -match "标题 1") {
        $para.Range.Font.Color = $orangeRGB
        $para.Range.Font.Bold = $true
    }
    elseif ($sn -eq "heading 2" -or $sn -match "标题 2") {
        $para.Range.Font.Color = $tealRGB
        $para.Range.Font.Bold = $true
    }
    elseif ($sn -eq "heading 3" -or $sn -match "标题 3") {
        $para.Range.Font.Color = $greenRGB
        $para.Range.Font.Bold = $true
    }
}

# --- Replace placeholder text ---
Write-Host "Replacing placeholders..." -ForegroundColor Gray
$replacedCount = 0
foreach ($para in $doc.Paragraphs) {
    $text = $para.Range.Text.Trim()
    foreach ($key in $replacements.Keys) {
        if ($text -eq $key) {
            $para.Range.Text = $replacements[$key] + "`r"
            $replacedCount++
            break
        }
    }
}
Write-Host "  Replaced $replacedCount placeholders" -ForegroundColor Gray

# --- Insert images ---
Write-Host "Inserting images..." -ForegroundColor Gray
$imagesToInsert = @(
    @{ after = "SWOT"; img = "$imgDir\swot.png" },
    @{ after = "3.2"; img = "$imgDir\architecture.png" },
    @{ after = "3.3"; img = "$imgDir\userflow.png" }
)

foreach ($para in $doc.Paragraphs) {
    $text = $para.Range.Text.Trim()
    foreach ($item in $imagesToInsert) {
        if ($text.Contains($item.after) -and $text.Length -lt 40) {
            $imgPath = $item.img
            if (Test-Path $imgPath) {
                $nextPara = $para.Next()
                if ($nextPara) {
                    $range = $nextPara.Range
                    $range.Collapse(0)
                    $null = $range.InlineShapes.AddPicture($imgPath)
                    Write-Host "  Inserted: $imgPath" -ForegroundColor Gray
                }
            }
            else {
                Write-Host "  Image not found, skipped: $imgPath" -ForegroundColor DarkYellow
            }
            break
        }
    }
}

# ============================================================
# Save DOCX and export PDF
# ============================================================
$outDir = "$scriptDir\output"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$outDocx = "$outDir\${ProjectName}_${DocType}_彩色版.docx"
$outPdf = "$outDir\${ProjectName}_${DocType}.pdf"

Write-Host "Saving DOCX: $outDocx" -ForegroundColor Gray
$doc.SaveAs([ref]$outDocx, [ref]16)

Write-Host "Exporting PDF: $outPdf" -ForegroundColor Gray
$doc.ExportAsFixedFormat($outPdf, 17)
Write-Host "  PDF exported successfully!" -ForegroundColor Green

$doc.Close($false)
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Export Complete!" -ForegroundColor Green
Write-Host "  DOCX: $outDocx" -ForegroundColor White
Write-Host "  PDF : $outPdf" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Green
