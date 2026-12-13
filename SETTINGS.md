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
https://accounts.spotify.com/authorize?client_id=SEU_CLIENT_ID&response_type=code&redirect_uri=http%3A%2F%2F127.0.0.1%3A8888%2Fcallback&scope=user-read-currently-playing%20user-read-playback-state%20user-modify-playback-state%20playlist-read-private%20playlist-read-collaborative
```

1. Abra a URL montada no navegador e aceite as permissões solicitadas, incluindo leitura de playlists privadas e colaborativas.
2. Se estiver reaproveitando um app e um refresh token antigos, reautorize a conta com esses escopos e gere um novo refresh token. Atualizar só o access token não acrescenta permissões ao refresh token existente.
3. O navegador tentará abrir o callback local. Se o PhoneBox não estiver escutando esse endereço, a página pode mostrar erro; nesse caso, copie da barra de endereços o parâmetro `code` da URL de callback.
4. Use o valor de `code` imediatamente. Ele é temporário e de uso único; não é o refresh token.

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

## Cloudflare

O arquivo `cloudflare-session.html` busca os projetos do Cloudflare Pages e os Workers da conta por meio de um proxy PowerShell local. O proxy também oferece uma ação para tentar novamente um deployment e uma rota para abrir URLs no computador.

### 1. Criar um API Token e obter o Account ID

1. Acesse o [perfil da Cloudflare: API Tokens](https://dash.cloudflare.com/profile/api-tokens) e entre na conta correta.
2. Selecione **Create Token** e, ao final da lista de modelos, escolha **Create Custom Token**.
3. Dê um nome, por exemplo `PhoneBox Monitor`.
4. O procedimento fornecido pede estas permissões:
   - **Account → Cloudflare Pages → Read & Write**
   - **Account → Workers Scripts → Read & Write**
5. Crie o token e copie-o imediatamente.
6. No painel da conta, copie o **Account ID**, que também aparece na URL como `dash.cloudflare.com/SEU_ACCOUNT_ID/...`.

**Permissões:** o proxy faz consultas de leitura, mas também implementa uma ação de retry de deployment. Essa ação exige escrita. Se não for usar retry, reduza as permissões para leitura sempre que a API da Cloudflare permitir, e remova/desative a rota de retry do proxy. Use um token dedicado e revogue-o quando não precisar mais.

### 2. Salvar o proxy PowerShell

No Windows, crie uma pasta, por exemplo `C:\PhoneBoxScripts\`, e baixe o [script `cf-proxy.ps1`](./scripts/powershell/cf-proxy.ps1) e salve-o como `cf-proxy.ps1`, preenchendo os marcadores de Account ID, API Token da Cloudflare e token do GitHub apenas no computador local:

```powershell
$accountId = "COLE_SEU_ACCOUNT_ID_AQUI"
$apiToken  = "COLE_SEU_API_TOKEN_AQUI"

# Localiza o adb.exe do PhoneBox para manter o túnel USB ativo
$adbObj = Get-ChildItem "$env:LOCALAPPDATA\PhoneBox" -Recurse -Filter "adb.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
$adbPath = if ($adbObj) { $adbObj.FullName } else { "adb" }

function Sync-AdbTunnel {
    try { & $adbPath reverse tcp:8787 tcp:8787 2>$null | Out-Null } catch {}
}

Sync-AdbTunnel

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:8787/")
$listener.Start()

$headers = @{
    "Authorization" = "Bearer $apiToken"
    "Content-Type"  = "application/json"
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
                Start-Process $targetUrl
            }
            $payload = '{"ok":true}'
        }
        elseif ($path -eq "/retry") {
            $proj = $request.QueryString["project"]
            $depId = $request.QueryString["deployment"]
            $retryUri = "https://api.cloudflare.com/client/v4/accounts/$accountId/pages/projects/$proj/deployments/$depId/retry"
            $retryRes = Invoke-RestMethod -Uri $retryUri -Headers $headers -Method Post
            $payload = @{ ok = $true; result = $retryRes.result } | ConvertTo-Json -Depth 4 -Compress
        }
        else {
            $pagesRes   = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$accountId/pages/projects" -Headers $headers -Method Get
            $workersRes = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$accountId/workers/scripts" -Headers $headers -Method Get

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
```

**Importante:** o arquivo versionado contém apenas marcadores. Nunca faça commit de credenciais reais. O script consulta as APIs Cloudflare e GitHub e deve ser mantido privado no computador que executa o PhoneBox.

Execute o proxy no PowerShell, ajustando para o caminho onde salvou o arquivo:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\PhoneBoxScripts\cf-proxy.ps1"
```

Para confirmar que está ativo, abra `http://127.0.0.1:8787/` no navegador do computador. Uma resposta JSON com `pages` e `workers` indica que o proxy consultou a API. Listas vazias podem ser válidas quando ainda não há projetos ou Workers na conta. Uma resposta `error` indica falha; confira as credenciais, permissões, Account ID e eventuais erros de execução no PowerShell.

### 3. Conectar o PhoneBox por USB ou Wi-Fi

Ao iniciar, o proxy procura um dispositivo autorizado no ADB e cria o encaminhamento reverso da porta `8787`. Ele verifica a conexão a cada 30 segundos, inclusive quando os widgets ainda não conseguem acessar o proxy. Se houver um dispositivo USB autorizado, ele tem prioridade. Sem USB, o proxy usa o dispositivo ADB por Wi-Fi.

- **USB:** habilite a depuração USB no celular, conecte o cabo e aceite a autorização do computador.
#### Wi-Fi no Android e no PowerShell

1. Conecte o celular e o computador à mesma rede. No Android, abra **Configurações → Sobre o telefone** e toque sete vezes em **Número da versão**. Em alguns aparelhos, esse item fica em **Informações do software**. Confirme o PIN se solicitado.
2. Nas Configurações, procure **Opções do desenvolvedor → Depuração sem fio**. Ative a opção, abra a tela tocando no nome dela e autorize a rede atual se o Android pedir. Desconecte o cabo USB para verificar a conexão por Wi-Fi.
3. Abra o PowerShell no Windows e confira se o Android Debug Bridge (ADB) está disponível:

   ~~~powershell
   adb version
   ~~~

   Se o comando não for encontrado, procure o executável incluído no PhoneBox ou instale o [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) e adicione sua pasta ao PATH. Para localizar a cópia do PhoneBox:

   ~~~powershell
   Get-ChildItem "$env:LOCALAPPDATA\PhoneBox" -Recurse -Filter adb.exe -ErrorAction SilentlyContinue
   ~~~

   Se usar o executável pelo caminho completo, substitua `adb` nos comandos abaixo por `& "C:\caminho\para\adb.exe"`, usando o caminho encontrado.
4. No celular, toque em **Parear dispositivo com código**. Com essa janela aberta, copie o IP e a **porta de pareamento** e execute o comando abaixo, substituindo o endereço de exemplo. Digite o código exibido no celular quando o PowerShell pedir. Faça isso no primeiro uso ou após remover o pareamento. O pareamento no aplicativo PhoneBox é independente do ADB.

   ~~~powershell
   adb pair "192.168.1.50:35641"
   ~~~
5. Volte à tela principal de **Depuração sem fio** e localize **Endereço IP e porta**. Use esse endereço para a **conexão**. A porta pode ser diferente da usada no pareamento. Feche a instância anterior do proxy com **Ctrl+C** e execute o comando abaixo com o caminho do seu script e o endereço atual do Android:

   ~~~powershell
   powershell -ExecutionPolicy Bypass -File "C:\PhoneBoxScripts\cf-proxy.ps1" -AdbWifiAddress "192.168.1.50:37123"
   ~~~

   O script conecta o ADB e cria o túnel reverso da porta `8787`. Aguarde `ADB: Wi-Fi tunnel active` e mantenha o PowerShell aberto. Se mudar o IP ou a porta no Android, reinicie o proxy com o endereço atualizado.
6. Abra `http://127.0.0.1:8787/github` no navegador **do celular**. Se aparecer JSON, a requisição chegou ao proxy. Se o JSON informar `401`, confira o token do GitHub no script local. Se a página exibir dados, recarregue o widget. Para verificar a Cloudflare, abra `http://127.0.0.1:8787/` no celular.

Para diagnosticar a conexão ou ativar o túnel manualmente, abra outra janela do PowerShell e execute os comandos abaixo com a **porta de conexão** atual. Se `adb devices -l` listar o celular com outro identificador, copie esse identificador nos dois comandos com `-s`.

~~~powershell
adb connect "192.168.1.50:37123"
adb devices -l
adb -s "192.168.1.50:37123" reverse tcp:8787 tcp:8787
adb -s "192.168.1.50:37123" reverse --list
~~~

O dispositivo deve aparecer com estado `device`, e a lista do túnel deve mostrar `tcp:8787 tcp:8787`. Se o proxy falhar ao registrar `http://127.0.0.1:8787/`, feche a janela antiga em que ele está rodando e tente iniciar uma única instância.

Opcionalmente, crie um atalho na pasta de inicialização do Windows (`shell:startup`) apontando para:

```text
powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\PhoneBoxScripts\cf-proxy.ps1"
```

Teste primeiro com uma janela visível. Mantenha apenas uma instância do proxy. Para parar o servidor, feche a janela ou encerre o processo PowerShell que executa esse script.

### 4. Instalar o widget

Copie o conteúdo de `cloudflare-session.html` para o campo de widget HTML personalizado do PhoneBox. O proxy `cf-proxy.ps1` precisa estar rodando no computador para atualizar os dados e executar ações.

### Segurança do proxy

O proxy mantém o API Token e o Account ID no arquivo local do computador, mas permite CORS de qualquer origem (`Access-Control-Allow-Origin: *`) e não autentica as chamadas locais. Além disso, a rota `/open` abre uma URL fornecida pela requisição no computador e `/retry` aciona uma operação de escrita na conta. Portanto, execute-o apenas em uma máquina e ambiente confiáveis; não o exponha à rede. Uma página maliciosa aberta no computador pode tentar chamar serviços locais. Para uso compartilhado, restrinja as origens, valide os parâmetros e adicione autenticação; desative as rotas `/open` e `/retry` se não forem necessárias.

## GitHub

O widget `github-session.html` não chama a API do GitHub diretamente: ele consulta a rota `/github` do [proxy `cf-proxy.ps1`](./scripts/powershell/cf-proxy.ps1), que busca o perfil, os repositórios recentes e commits. O proxy já inclui essa rota; preencha o token GitHub no marcador `$githubToken` no próprio arquivo local do computador e reinicie o processo do proxy depois de salvar.

### 1. Criar um Personal Access Token

1. Acesse [GitHub: Personal Access Tokens](https://github.com/settings/tokens).
2. O procedimento fornecido usa um **Classic token**, com a nota `PhoneBox Monitor`, e as permissões `read:user` e `repo`.
3. Gere e copie o token uma única vez. O GitHub não mostrará novamente o valor completo.

**Permissões e validade:** `repo` concede acesso amplo aos repositórios e inclui permissões de escrita nos tokens Classic. Use-o somente se o widget precisar listar repositórios privados. Para repositórios públicos, prefira não conceder acesso privado. Defina uma validade finita se disponível e faça rotação do token periodicamente; evite tokens sem expiração.

### 2. Configurar o proxy

No arquivo local `cf-proxy.ps1`, substitua:

```powershell
$githubToken = "COLE_SEU_GITHUB_TOKEN_AQUI"
```

pelo token recém-gerado. Não inclua o token em `github-session.html`, no README, nem em commits. Salve e reinicie o processo que executa o proxy para carregar a credencial.

### 3. Conectar o widget

Cole o conteúdo de `github-session.html` no campo de widget HTML personalizado do PhoneBox. O proxy precisa estar rodando no computador e o túnel ADB na porta 8787 deve estar ativo para o widget, especialmente no celular, conseguir acessá-lo. Consulte a seção Cloudflare acima para executar o proxy e configurar o túnel.

A rota `/github` retorna o usuário autenticado, até seis repositórios recentes e commits recentes dos três primeiros repositórios. O widget atualiza as informações periodicamente. Se aparecer como offline ou aguardando o proxy, confira se o PowerShell está rodando, se o token não expirou e se o túnel USB está conectado.

**Segurança:** o token fica no proxy local e tem acesso à conta conforme as permissões concedidas. O proxy também permite chamadas CORS de qualquer origem e não autentica clientes locais; execute-o apenas em computador confiável, não o exponha à rede e revogue o token se houver suspeita de exposição.
