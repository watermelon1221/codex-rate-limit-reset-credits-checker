$ErrorActionPreference = 'Stop'

$authPath = Join-Path $HOME '.codex/auth.json'
if (-not (Test-Path -LiteralPath $authPath)) {
    Write-Error "auth.json not found: $authPath"
    exit 1
}

$auth = Get-Content -LiteralPath $authPath -Raw | ConvertFrom-Json
$token = $auth.tokens.access_token

if ([string]::IsNullOrWhiteSpace($token)) {
    Write-Error "access_token missing in auth.json"
    exit 1
}

$uri = 'https://chatgpt.com/backend-api/wham/rate-limit-reset-credits'
$headers = @{
    Authorization = "Bearer $token"
    Accept        = 'application/json'
}

try {
    $resp = Invoke-RestMethod -Uri $uri -Headers $headers -Method Get

    Write-Host ("available_count: " + $resp.available_count)
    Write-Host ""

    $i = 1
    foreach ($c in $resp.credits) {
        $grantedLocal = if ($c.granted_at) {
            ([datetimeoffset]::Parse($c.granted_at)).ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss zzz')
        } else { $null }

        $expiresLocal = if ($c.expires_at) {
            ([datetimeoffset]::Parse($c.expires_at)).ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss zzz')
        } else { $null }

        Write-Host ("[$i]")
        Write-Host ("  status: " + $c.status)
        Write-Host ("  title: " + $c.title)
        Write-Host ("  granted_at: " + $grantedLocal)
        Write-Host ("  expires_at: " + $expiresLocal)
        Write-Host ""

        $i++
    }
}
catch {
    $statusCode = $null
    try {
        if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
            $statusCode = [int]$_.Exception.Response.StatusCode
        }
    } catch {}

    if ($statusCode -eq 401) {
        Write-Host "401 Unauthorized: credentials expired or Authorization header is incorrect"
    } else {
        Write-Host ("request failed, status_code: " + $statusCode)
        Write-Host $_.Exception.Message
    }

    exit 1
}
