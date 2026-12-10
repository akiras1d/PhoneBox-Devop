$clientId = "SEU_CLIENT_ID"
$clientSecret = "SEU_CLIENT_SECRET"
$code = "CODIGO_TEMPORARIO_DA_URL"
$redirectUri = "http://127.0.0.1:8888/callback"

$auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${clientId}:${clientSecret}"))
$body = @{
  grant_type = "authorization_code"
  code = $code
  redirect_uri = $redirectUri
}

$result = Invoke-RestMethod -Uri "https://accounts.spotify.com/api/token" -Method Post -Headers @{
  Authorization = "Basic $auth"
} -ContentType "application/x-www-form-urlencoded" -Body $body

$result.refresh_token
