param(
    [ValidatePattern('^(?:[a-zA-Z0-9.-]+|\[[0-9a-fA-F:]+\]):[0-9]{1,5}$')]
    [string]$AdbWifiAddress
)

$accountId = "COLE_SEU_ACCOUNT_ID_AQUI"
$apiToken  = "COLE_SEU_API_TOKEN_AQUI"
$githubToken = "COLE_SEU_GITHUB_TOKEN_AQUI"

$adbObj = Get-ChildItem "$env:LOCALAPPDATA\PhoneBox" -Recurse -Filter "adb.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
$adbPath = if ($adbObj) { $adbObj.FullName } else { "adb" }

$lastAdbStatus = $null

function Write-AdbStatus {
    param([string]$Message)
    if ($script:lastAdbStatus -ne $Message) {
        Write-Host $Message
        $script:lastAdbStatus = $Message
    }
}

function Get-AdbDevices {
    & $adbPath devices -l 2>$null | ForEach-Object {
        if ($_ -match '^(?<serial>\S+)\s+device(?:\s|$)') {
            $serial = $Matches.serial
            $wifi = $_ -notmatch '\busb:\S+' -and
                $serial -match '(:\d+$|\._adb-tls-connect\._tcp\.?$)'
            [pscustomobject]@{ Serial = $serial; Wifi = $wifi }
        }
    }
}

function Sync-AdbTunnel {
    try {
        $devices = @(Get-AdbDevices)
        $usb = @($devices | Where-Object { -not $_.Wifi })
        if ($usb.Count -gt 1) {
            Write-AdbStatus 'ADB: multiple USB devices connected. Leave only the PhoneBox connected.'
            return
        }

        if ($usb.Count -eq 1) {
            & $adbPath -s $usb[0].Serial reverse tcp:8787 tcp:8787 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-AdbStatus "ADB: USB tunnel active ($($usb[0].Serial))."
                return
            }
        }

        $wifi = @($devices | Where-Object { $_.Wifi })
        if ($AdbWifiAddress) {
            $wifi = @($wifi | Where-Object { $_.Serial -eq $AdbWifiAddress })
            if ($wifi.Count -eq 0) {
                & $adbPath connect $AdbWifiAddress 2>$null | Out-Null
                $wifi = @(Get-AdbDevices | Where-Object { $_.Serial -eq $AdbWifiAddress })
            }
        }

        if ($wifi.Count -eq 1) {
            & $adbPath -s $wifi[0].Serial reverse tcp:8787 tcp:8787 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-AdbStatus "ADB: Wi-Fi tunnel active ($($wifi[0].Serial))."
                return
            }
        }

        if ($wifi.Count -gt 1) {
            Write-AdbStatus 'ADB: multiple Wi-Fi devices connected. Set -AdbWifiAddress.'
        } else {
            Write-AdbStatus 'ADB: waiting for an authorized device and a working reverse tunnel on port 8787.'
        }
    } catch {
        Write-AdbStatus "ADB: $($_.Exception.Message)"
    }
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:8787/")
$listener.Start()

$cfHeaders = @{
    "Authorization" = "Bearer $apiToken"
    "Content-Type"  = "application/json"
}

$ghHeaders = @{
    "Authorization" = "Bearer $githubToken"
    "Accept"        = "application/vnd.github+json"
    "User-Agent"    = "PhoneBox-Monitor"
}

$lastAdbCheck = [datetime]::MinValue
$pendingContext = $null

while ($listener.IsListening) {
    if (((Get-Date) - $lastAdbCheck).TotalSeconds -ge 30) {
        Sync-AdbTunnel
        $lastAdbCheck = Get-Date
    }

    # Keep one pending request while periodically checking ADB, even without HTTP traffic.
    if ($null -eq $pendingContext) {
        $pendingContext = $listener.GetContextAsync()
    }
    if (-not $pendingContext.Wait(1000)) { continue }

    $context = $pendingContext.Result
    $pendingContext = $null
    $request  = $context.Request
    $response = $context.Response

    $response.Headers.Add("Access-Control-Allow-Origin", "*")
    $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
    $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")
    $response.ContentType = "application/json; charset=utf-8"

    if ($request.HttpMethod -eq "OPTIONS") {
        $response.StatusCode = 204
        $response.Close()
        continue
    }

    $path = $request.Url.AbsolutePath

    try {
        if ($path -eq "/open") {
            $targetUrl = $request.QueryString["url"]
            if ($targetUrl -and $targetUrl -match "^https?://") {
                Start-Process "chrome.exe" -ArgumentList $targetUrl
            }
            $payload = '{"ok":true}'
        }
        elseif ($path -eq "/retry") {
            $proj = $request.QueryString["project"]
            $depId = $request.QueryString["deployment"]
            $retryUri = "https://api.cloudflare.com/client/v4/accounts/$accountId/pages/projects/$proj/deployments/$depId/retry"
            $retryRes = Invoke-RestMethod -Uri $retryUri -Headers $cfHeaders -Method Post
            $payload = @{ ok = $true; result = $retryRes.result } | ConvertTo-Json -Depth 4 -Compress
        }
        elseif ($path -eq "/github") {
            $userRes  = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $ghHeaders -Method Get
            $reposRaw = Invoke-RestMethod -Uri "https://api.github.com/user/repos?sort=pushed&direction=desc&per_page=6&affiliation=owner,collaborator" -Headers $ghHeaders -Method Get
            $reposArr = @($reposRaw)

            $recentCommits = @()
            foreach ($r in $reposArr | Select-Object -First 3) {
                try {
                    $cList = Invoke-RestMethod -Uri "https://api.github.com/repos/$($r.full_name)/commits?per_page=2" -Headers $ghHeaders -Method Get
                    foreach ($c in @($cList)) {
                        $recentCommits += @{
                            repo    = $r.full_name
                            branch  = $r.default_branch
                            sha     = $c.sha.Substring(0, 7)
                            fullSha = $c.sha
                            message = ($c.commit.message -split "`n")[0]
                            date    = $c.commit.author.date
                        }
                    }
                } catch {}
            }

            $recentCommits = @($recentCommits | Sort-Object { $_.date } -Descending | Select-Object -First 5)

            $payload = @{
                user    = $userRes.login
                repos   = @($reposArr)
                commits = @($recentCommits)
            } | ConvertTo-Json -Depth 6 -Compress
        }
        else {
            $pagesRes   = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$accountId/pages/projects" -Headers $cfHeaders -Method Get
            $workersRes = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$accountId/workers/scripts" -Headers $cfHeaders -Method Get

            $payload = @{
                accountId = $accountId
                pages     = $pagesRes.result
                workers   = $workersRes.result
            } | ConvertTo-Json -Depth 6 -Compress
        }

        $buffer = [System.Text.Encoding]::UTF8.GetBytes($payload)
        $response.ContentLength64 = $buffer.Length
        $response.OutputStream.Write($buffer, 0, $buffer.Length)
    }
    catch {
        $errMsg = $_.Exception.Message -replace '"', '\"'
        $err = "{`"error`":`"$errMsg`"}"
        $buffer = [System.Text.Encoding]::UTF8.GetBytes($err)
        $response.StatusCode = 500
        $response.ContentLength64 = $buffer.Length
        $response.OutputStream.Write($buffer, 0, $buffer.Length)
    }

    $response.Close()
}
