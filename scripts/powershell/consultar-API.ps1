function Convert-SecureStringToPlainText {
  param([System.Security.SecureString]$SecureValue)

  $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
  try {
    [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
  } finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
  }
}

function Show-RequestFailure {
  param(
    [string]$Step,
    [System.Management.Automation.ErrorRecord]$Record
  )

  $response = $Record.Exception.Response
  if ($response) {
    $status = [int]$response.StatusCode
    Write-Host ("{0}: HTTP {1}" -f $Step, $status)

    $retryAfter = $response.Headers["Retry-After"]
    if ($retryAfter) {
      Write-Host ("Retry-After: {0} segundos" -f $retryAfter)
    }
  } else { 
    Write-Host ("{0}: {1}" -f $Step, $Record.Exception.Message)
  }
}

$clientId = Read-Host "Client ID"
$clientSecretSecure = Read-Host "Client Secret" -AsSecureString
$refreshTokenSecure = Read-Host "Refresh Token" -AsSecureString

$clientSecret = Convert-SecureStringToPlainText $clientSecretSecure
$refreshToken = Convert-SecureStringToPlainText $refreshTokenSecure
$basic = [Convert]::ToBase64String(
  [Text.Encoding]::ASCII.GetBytes("${clientId}:${clientSecret}")
)

try {
  $token = Invoke-RestMethod `
    -Uri "https://accounts.spotify.com/api/token" `
    -Method Post `
    -Headers @{ Authorization = "Basic $basic" } `
    -ContentType "application/x-www-form-urlencoded" `
    -Body @{
      grant_type = "refresh_token"
      refresh_token = $refreshToken
    } `
    -ErrorAction Stop
} catch {
  Show-RequestFailure "Renovacao do token" $_
  return
}

if (-not $token.access_token) {
  Write-Host "A renovacao nao retornou um access token."
  return
}

Write-Host "Renovacao do token: sucesso. Token não exibido."

try {
  $playback = Invoke-WebRequest `
    -UseBasicParsing `
    -Uri "https://api.spotify.com/v1/me/player/currently-playing" `
    -Headers @{ Authorization = "Bearer $($token.access_token)" } `
    -ErrorAction Stop

  $status = [int]$playback.StatusCode
} catch {
  $response = $_.Exception.Response
  if (-not $response) {
    Show-RequestFailure "Consulta de reproducao" $_
    return
  }

  $status = [int]$response.StatusCode
  Write-Host ("Consulta de reproducao: HTTP {0}" -f $status)

  $retryAfter = $response.Headers["Retry-After"]
  if ($retryAfter) {
    Write-Host ("Retry-After: {0} segundos" -f $retryAfter)
  }
}

if ($status -eq 200 -and $playback.Content) {
  $data = $playback.Content | ConvertFrom-Json
  Write-Host "Consulta de reproducao: sucesso."
  $data.item | Select-Object name, @{Name="Artista"; Expression={$_.artists[0].name}}
} elseif ($status -eq 204) {
  Write-Host "Consulta aceita, mas nao ha reproducao ativa."
} elseif ($status -eq 429) {
  Write-Host "A API de reproducao esta limitando as consultas."
}
