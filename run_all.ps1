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
    [switch]$DryRun,

    [Parameter(Mandatory=$false)]
    [switch]$SkipImages
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Magenta
Write-Host "  水课作业一键生成器 - Full Pipeline" -ForegroundColor Magenta
Write-Host "=====================================================" -ForegroundColor Magenta
Write-Host "  Topic      : $Topic" -ForegroundColor White
Write-Host "  Project    : $ProjectName" -ForegroundColor White
Write-Host "  DocType    : $DocType" -ForegroundColor White
Write-Host "  WordCount  : $WordCount" -ForegroundColor White
Write-Host "  DryRun     : $DryRun" -ForegroundColor White
Write-Host "  SkipImages : $SkipImages" -ForegroundColor White
Write-Host "=====================================================" -ForegroundColor Magenta
Write-Host ""

# Step 1: Generate content via DeepSeek API
Write-Host "=== STEP 1/3: Generating content via AI ===" -ForegroundColor Cyan
$genArgs = @{
    Topic = $Topic
    ProjectName = $ProjectName
    DocType = $DocType
    WordCount = $WordCount
}
if ($DryRun) { $genArgs['DryRun'] = $true }

& "$scriptDir\generate_content.ps1" @genArgs
if (-not $?) {
    Write-Error "Content generation failed."
    exit 1
}

# Step 2: Generate images
if (-not $SkipImages) {
    Write-Host ""
    Write-Host "=== STEP 2/3: Generating images ===" -ForegroundColor Cyan
    & "$scriptDir\generate_images.ps1" -ProjectName $ProjectName -Topic $Topic -OutputDir "$scriptDir\images"
    if (-not $?) {
        Write-Warning "Image generation failed, continuing without images."
    }
}
else {
    Write-Host ""
    Write-Host "=== STEP 2/3: Skipping image generation ===" -ForegroundColor DarkYellow
}

# Step 3: Export to DOCX + PDF via Word COM
Write-Host ""
Write-Host "=== STEP 3/3: Exporting DOCX/PDF ===" -ForegroundColor Cyan
& "$scriptDir\export_pdf.ps1" -ContentFile "$scriptDir\content.json" -ProjectName $ProjectName -DocType $DocType
if (-not $?) {
    Write-Error "PDF export failed."
    exit 1
}

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Green
Write-Host "  ALL DONE!" -ForegroundColor Green
Write-Host "  Check output/ folder for your files." -ForegroundColor White
Write-Host "=====================================================" -ForegroundColor Green
