# Configuração das integrações

Este documento reúne os pré-requisitos e passos para preparar as integrações usadas pelos widgets do PhoneBox. As instruções abaixo cobrem os widgets de playlist e letras do Spotify, com base no procedimento fornecido para este repositório. Os passos do GitHub e da Cloudflare serão acrescentados quando suas instruções específicas forem fornecidas.

## Spotify

Os arquivos `playlist-spotify-widget.html` e `lyrics-spotify-widget.html` renovam um access token usando `CLIENT_ID`, `CLIENT_SECRET` e `REFRESH_TOKEN`, e então consultam a API do Spotify. Os widgets usam endpoints de reprodução; para controlar a reprodução, a conta Spotify precisa ter uma sessão ativa em um dispositivo compatível e a assinatura pode exigir Spotify Premium, conforme o endpoint e as regras atuais do Spotify.

### 1. Criar um aplicativo Spotify

1. Acesse o [Spotify Developer Dashboard](https://developer.spotify.com/dashboard) e entre com a conta Spotify que será usada pelo widget.
2. Crie um aplicativo, por exemplo, com o nome `PhoneBox Widget`.
3. Na configuração do aplicativo, habilite a Web API.
4. Cadastre um Redirect URI para o callback local do PhoneBox. Use o mesmo URI, caractere por caractere, nas configurações do app, na URL de autorização e no comando de troca do código. O procedimento anotado usa `http://127.0.0.1:8888/callback`; isso só funcionará se o PhoneBox e o navegador puderem acessar esse endereço local. Se o agente mostrar outro host ou porta, ajuste os três lugares para o mesmo endereço.
5. Copie o **Client ID** e o **Client Secret** na página de configurações do aplicativo. Mantenha-os privados.

> O material original tinha dois Redirect URIs diferentes (`http://[IP]:8888/call-back` e `http://127.0.0.1:8888/callback`). Eles não são intercambiáveis: escolha o endereço de callback realmente usado pelo PhoneBox e mantenha-o idêntico nos três pontos descritos acima.

### 2. Autorizar a conta e obter o código

Substitua `SEU_CLIENT_ID` pelo Client ID. O valor de `redirect_uri` nesta URL precisa ser o mesmo URI cadastrado no Dashboard e usado na troca do código. A URL abaixo corresponde ao callback `http://127.0.0.1:8888/callback`:

```text
https://accounts.spotify.com/authorize?client_id=SEU_CLIENT_ID&response_type=code&redirect_uri=http%3A%2F%2F127.0.0.1%3A8888%2Fcallback&scope=user-read-currently-playing%20user-read-playback-state%20user-modify-playback-state%20playlist-read-private
```

1. Abra a URL montada no navegador e aceite as permissões solicitadas.
2. O navegador tentará abrir o callback local. Se o PhoneBox não estiver escutando esse endereço, a página pode mostrar erro; nesse caso, copie da barra de endereços o parâmetro `code` da URL de callback.
3. Use o valor de `code` imediatamente. Ele é temporário e de uso único; não é o refresh token.

### 3. Trocar o código por um refresh token no PowerShell

No PowerShell do Windows, preencha os valores locais abaixo. Use exatamente o mesmo Redirect URI usado na etapa anterior:

```powershell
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
```

Guarde o refresh token em um local privado. Se o Spotify responder com erro de redirect URI, confira se o URI cadastrado, o URI de autorização e o URI do PowerShell são idênticos. Não compartilhe o código temporário, o refresh token ou o Client Secret.

### 4. Configurar os widgets no PhoneBox

Nos arquivos HTML, substitua os valores de exemplo pelas credenciais da sua própria aplicação:

```javascript
const CLIENT_ID = "SEU_CLIENT_ID";
const CLIENT_SECRET = "SEU_CLIENT_SECRET";
const REFRESH_TOKEN = "SEU_REFRESH_TOKEN";
```

Faça isso em cada widget Spotify que for usar e cole o HTML configurado no campo de widget HTML personalizado do PhoneBox, conforme a interface do agente.

**Atenção à segurança:** estes widgets fazem a troca do refresh token diretamente no JavaScript do navegador/WebView. Assim, o Client Secret e o refresh token ficam acessíveis a quem puder inspecionar o código do widget ou o armazenamento do agente. Use apenas em um ambiente pessoal e confiável, não publique nem compartilhe uma cópia preenchida e revogue/renove as credenciais se forem expostas. Para uso compartilhado ou por terceiros, mova a renovação do token para um backend seguro e não inclua o Client Secret no HTML.

## GitHub e Cloudflare

As seções de integração desses serviços serão documentadas quando os procedimentos específicos de configuração forem adicionados.
