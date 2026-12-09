$accountId = "a9a8f62904f9b52a97a2a8da4f571445"
$apiToken  = "cfut_KJeyAFot9p5epBCaFVWqqD0gNF2udlWwCk1rTQGm2401946d"
$githubToken = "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"

$adbObj = Get-ChildItem "$env:LOCALAPPDATA\PhoneBox" -Recurse -Filter "adb.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
$adbPath = if ($adbObj) { $adbObj.FullName } else { "adb" }

function Sync-AdbTunnel {
    try { & $adbPath reverse tcp:8787 tcp:8787 2>$null | Out-Null } catch {}
}

Sync-AdbTunnel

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

$lastAdbCheck = Get-Date

while ($listener.IsListening) {
    if (((Get-Date) - $lastAdbCheck).TotalSeconds -ge 30) {
        Sync-AdbTunnel
        $lastAdbCheck = Get-Date
    }

    $context  = $listener.GetContext()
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
