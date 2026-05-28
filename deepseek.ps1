# DeepSeek API 调用模块
# 用法: . "$PSScriptRoot\deepseek.ps1"  然后调用 Invoke-DeepSeekWithRetry

$script:ConfigPath = "$PSScriptRoot\config.json"

function Get-DeepSeekConfig {
    $config = @{
        api_key = ""
        model = "deepseek-chat"
        base_url = "https://api.deepseek.com/v1/chat/completions"
        temperature = 0.7
        max_tokens = 4096
        max_retries = 3
    }

    # 优先环境变量
    if ($env:DEEPSEEK_API_KEY) {
        $config.api_key = $env:DEEPSEEK_API_KEY
    }

    if (Test-Path $script:ConfigPath) {
        try {
            $fileConfig = Get-Content $script:ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if (-not $config.api_key -and $fileConfig.deepseek_api_key) {
                $config.api_key = $fileConfig.deepseek_api_key
            }
            if ($fileConfig.deepseek_model) { $config.model = $fileConfig.deepseek_model }
            if ($fileConfig.deepseek_base_url) { $config.base_url = $fileConfig.deepseek_base_url }
            if ($fileConfig.temperature) { $config.temperature = $fileConfig.temperature }
            if ($fileConfig.max_tokens_per_section) { $config.max_tokens = $fileConfig.max_tokens_per_section }
            if ($fileConfig.max_retries) { $config.max_retries = $fileConfig.max_retries }
        }
        catch {
            Write-Warning "Failed to read config.json: $_"
        }
    }

    return $config
}

function Invoke-DeepSeekAPI {
    param(
        [Parameter(Mandatory=$true)]
        [string]$SystemPrompt,

        [Parameter(Mandatory=$true)]
        [string]$UserPrompt,

        [string]$Model,

        [double]$Temperature,

        [int]$MaxTokens
    )

    $config = Get-DeepSeekConfig

    if (-not $Model) { $Model = $config.model }
    if (-not $Temperature) { $Temperature = $config.temperature }
    if (-not $MaxTokens) { $MaxTokens = $config.max_tokens }

    if (-not $config.api_key) {
        Write-Warning "DeepSeek API key not configured. Set `$env:DEEPSEEK_API_KEY or update config.json"
        return $null
    }

    $body = @{
        model = $Model
        messages = @(
            @{ role = "system"; content = $SystemPrompt }
            @{ role = "user"; content = $UserPrompt }
        )
        temperature = $Temperature
        max_tokens = $MaxTokens
    }

    $bodyJson = ConvertTo-Json $body -Depth 4 -Compress
    $bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($bodyJson)

    try {
        $request = [System.Net.WebRequest]::Create($config.base_url)
        $request.Method = "POST"
        $request.ContentType = "application/json; charset=utf-8"
        $request.Headers.Add("Authorization", "Bearer $($config.api_key)")
        $request.Timeout = 120000

        $reqStream = $request.GetRequestStream()
        $reqStream.Write($bodyBytes, 0, $bodyBytes.Length)
        $reqStream.Close()

        $response = $request.GetResponse()
        $respStream = $response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($respStream, [System.Text.Encoding]::UTF8)
        $responseBody = $reader.ReadToEnd()
        $reader.Close()
        $response.Close()

        $obj = $responseBody | ConvertFrom-Json
        if ($obj.choices -and $obj.choices[0].message.content) {
            return $obj.choices[0].message.content
        }
        else {
            Write-Warning "Unexpected API response structure"
            return $null
        }
    }
    catch {
        Write-Warning "DeepSeek API call failed: $($_.Exception.Message)"
        return $null
    }
}

function Invoke-DeepSeekWithRetry {
    param(
        [Parameter(Mandatory=$true)]
        [string]$SystemPrompt,

        [Parameter(Mandatory=$true)]
        [string]$UserPrompt,

        [string]$Model,

        [double]$Temperature,

        [int]$MaxTokens,

        [int]$MaxRetries
    )

    $config = Get-DeepSeekConfig
    if (-not $MaxRetries) { $MaxRetries = $config.max_retries }

    $retries = 0
    $delay = 1

    while ($retries -lt $MaxRetries) {
        $result = Invoke-DeepSeekAPI -SystemPrompt $SystemPrompt -UserPrompt $UserPrompt `
            -Model $Model -Temperature $Temperature -MaxTokens $MaxTokens

        if ($result) {
            return $result
        }

        $retries++
        if ($retries -lt $MaxRetries) {
            Write-Host "Retry $retries/$MaxRetries in ${delay}s..." -ForegroundColor Yellow
            Start-Sleep -Seconds $delay
            $delay *= 2
        }
    }

    Write-Warning "All $MaxRetries retries exhausted. Using fallback content."
    return $null
}
