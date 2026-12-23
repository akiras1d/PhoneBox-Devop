# PhoneBox-Devop

Repositório dos widgets HTML personalizados do agente PhoneBox. Cada ficha abaixo descreve o que o código atual faz, suas configurações e os pré-requisitos para executá-lo.

## Download do agente PhoneBox

O agente PhoneBox para Windows conecta o computador ao aplicativo PhoneBox no Android. Os widgets deste repositório são instalados pelo painel do aplicativo.

[![Projeto original](https://img.shields.io/badge/Projeto_original-24292F?style=for-the-badge)](https://github.com/ersinkoc/phonebox)
[![Guia em português](https://img.shields.io/badge/Guia_em_portugu%C3%AAs-0969DA?style=for-the-badge)](https://github.com/ersinkoc/phonebox/blob/main/docs/README.pt-BR.md)
[![Versões e downloads](https://img.shields.io/badge/Vers%C3%B5es_e_downloads-1A7F37?style=for-the-badge)](https://github.com/ersinkoc/phonebox/releases)

O PhoneBox foi criado por [Ersin Koç](https://github.com/ersinkoc). Este repositório reúne widgets personalizados e scripts auxiliares para o PhoneBox.

### Primeiros passos

1. Instale e abra o agente PhoneBox no Windows.
2. Abra o PhoneBox no Android e conecte o celular ao computador por USB ou faça o pareamento por Wi‑Fi pelo aplicativo.
3. Escolha um dos [widgets disponíveis](#widgets), abra o arquivo HTML indicado na ficha e copie o código para um bloco HTML personalizado no PhoneBox.
4. Para os widgets que consultam serviços externos, siga o [guia de configuração](./SETTINGS.md). O guia inclui as credenciais necessárias e o túnel ADB para as integrações que usam o proxy no Windows.

## Organização dos arquivos

- `widgets/html/`: código HTML dos widgets.
- `scripts/powershell/`: scripts auxiliares para Windows e ADB.
- `assets/images/`: capturas de demonstração dos widgets.

## Widgets

### Relógio & Bento Dashboard

**Identificador:** `card-time`  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/card-time.html)  
**Tecnologias:** HTML5, CSS3, JavaScript, SVG, Open-Meteo.

#### Funcionalidades

- Exibe a hora local em formato de 24 horas com dígitos vetoriais de pontos em matriz 5 × 7; os dois-pontos piscam a cada segundo e os segundos aparecem na vertical.
- Apresenta a data local em português, incluindo mês, dia e dia da semana.
- Consulta a temperatura atual, sensação térmica, máxima e mínima do dia para Valparaíso, SP, usando coordenadas fixas no código e a API Open-Meteo. Atualiza o clima a cada 30 minutos e troca o ícone conforme o código meteorológico.
- Mostra o progresso do dia em três segmentos de oito horas, com percentual acumulado.
- Verifica a disponibilidade de um serviço local na porta 8787 e mostra o estado da conexão como Online ou Offline. A verificação ocorre a cada 10 segundos.

#### Configurações utilizadas

- O fundo da página é transparente; a moldura do Bento e os cartões usam superfícies escuras translúcidas, bordas claras discretas e desfoque de fundo para acompanhar o visual dos outros painéis. A transparência depende de o contêiner/WebView do PhoneBox permitir mostrar o fundo atrás do HTML.
- A localidade do relógio e calendário vem do relógio do dispositivo que executa o widget.
- O local do clima está definido no código como Valparaíso, SP (latitude `-21.2267`, longitude `-50.8675`).
- O indicador de conexão verifica `127.0.0.1:8787`; para o PhoneBox no celular, o endereço depende de um proxy local ativo e do túnel ADB descritos em [SETTINGS.md](./SETTINGS.md).

#### Tipografia

- JetBrains Mono nos dígitos, segundos e indicadores; o arquivo carrega a fonte pelo Google Fonts e usa fontes monoespaçadas do sistema como fallback.
- O acesso ao Google Fonts requer conexão à internet. Sem ela, o widget usa o fallback.

#### Pré-requisitos no PhoneBox

- Um campo de widget HTML personalizado que aceite HTML, CSS e JavaScript.
- Acesso à internet para obter os dados meteorológicos e, opcionalmente, a fonte JetBrains Mono.
- O relógio, calendário e progresso diário funcionam sem credenciais.
- O status Online/Offline só representa o serviço acessível na porta local 8787; execute o proxy e configure o túnel USB se quiser monitorar a conexão com o computador.

#### Demonstração

![Demonstração do Relógio & Bento Dashboard](./assets/images/clock-demo.png)

### Previsão do tempo

**Identificador:** weather-forecast  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/weather-forecast.html)  
**Tecnologias:** HTML5, CSS3, JavaScript e API Open-Meteo.

#### Funcionalidades

- Organiza a previsão em três páginas: condições atuais, próximas 24 horas e próximos 7 dias.
- Na página atual, mostra temperatura, condição, sensação térmica, máximas e mínimas do dia, probabilidade máxima de chuva, umidade e velocidade do vento.
- Na página por hora, apresenta cartões em uma faixa horizontal com horário, ícone, temperatura e probabilidade de chuva para as próximas 24 horas. É possível percorrer a faixa por gesto, barra de progresso ou setas.
- Na página semanal, mostra condição, probabilidade de chuva e temperaturas máxima e mínima de cada dia.
- Permite trocar de página pelos botões inferiores ou deslizando horizontalmente.
- Oferece atualização manual e consulta automática a cada 30 minutos.

#### Configurações utilizadas

- Usa coordenadas fixas de Valparaíso, SP (latitude -21.2267, longitude -50.8675) e fuso horário America/Sao_Paulo.
- Consulta a API Open-Meteo diretamente, sem chave de API ou proxy.
- Ajusta cartões, textos e espaçamentos para painéis estreitos e baixos, mantendo as páginas utilizáveis em diferentes proporções.
- Mantém o fundo externo transparente e usa uma superfície escura translúcida com bordas discretas, compatível com os demais widgets.

#### Tipografia

- Usa fontes sem serifa do sistema: Apple system, BlinkMacSystemFont, Segoe UI, Roboto e Helvetica/Arial.

#### Pré-requisitos no PhoneBox

- Campo de widget HTML personalizado com suporte a JavaScript e acesso à internet.
- A API Open-Meteo deve estar acessível pela conexão do dispositivo.
- Não exige credenciais, conta Spotify, proxy local ou túnel ADB.

### Sessão do GitHub

**Identificador:** `github-session`  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/github-session.html)  
**Tecnologias:** HTML5, CSS3, JavaScript, GitHub REST API via proxy local.

#### Funcionalidades

- Exibe o usuário autenticado pelo proxy, os seis repositórios mais recentemente atualizados e commits recentes dos três primeiros repositórios.
- Nos cartões de repositório, mostra visibilidade, branch padrão, linguagem principal e tempo desde a última atualização.
- Nos cartões de commit, mostra repositório, branch, hash curto, primeira linha da mensagem e tempo relativo.
- Permite abrir o repositório, seus commits, GitHub Actions, commit ou diff no computador por meio da rota `/open` do proxy.
- Permite sincronização manual tocando no cabeçalho e atualiza automaticamente a cada 15 segundos.
- Exibe estados de sincronização e offline, animação de entrada dos cartões e mensagens toast.

#### Configurações utilizadas

- O HTML consulta `http://127.0.0.1:8787/github`; ele não guarda token GitHub. A rota usa o token configurado como `$githubToken` no [cf-proxy.ps1](./scripts/powershell/cf-proxy.ps1).
- O proxy consulta `/user`, até seis repositórios ordenados por atividade recente e até dois commits de cada um dos três primeiros repositórios.
- A função de abrir páginas depende da rota local `/open` no proxy.
- Os passos para gerar o token e ativar o proxy/túnel estão em [SETTINGS.md](./SETTINGS.md).

#### Tipografia

- Pilha de fontes sem serifa do sistema: Apple system, BlinkMacSystemFont, Segoe UI, Roboto e Helvetica/Arial, conforme disponibilidade.
- Hashes de commits e alguns metadados usam fonte monoespaçada.

#### Pré-requisitos no PhoneBox

- Widget HTML personalizado com JavaScript e conexão ao proxy local.
- Windows com PowerShell executando `cf-proxy.ps1`, com Account ID Cloudflare e tokens configurados localmente.
- Token GitHub aceito pela API e com permissões para ler o perfil e os repositórios que se deseja listar.
- Para uso no celular via USB, túnel ADB reverso ativo na porta 8787.
- Os dados de perfil e repositórios dependem da API GitHub; links que abrem no PC dependem da rota `/open` e do Chrome configurado no computador.

#### Demonstração

![Demonstração do widget de sessão do GitHub](./assets/images/github-session.png)

### Sessões da Cloudflare

**Identificador:** `cloudflare-session`  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/cloudflare-session.html)  
**Proxy:** [cf-proxy.ps1](./scripts/powershell/cf-proxy.ps1)  
**Tecnologias:** HTML5, CSS3, JavaScript e Cloudflare API via proxy local.

#### Funcionalidades

- Lista projetos Cloudflare Pages com status do deployment mais recente, branch, hash e mensagem do commit e tempo relativo.
- Oferece acesso aos logs do deployment e ao site publicado.
- Aciona **Rebuild** para tentar novamente o deployment mais recente do projeto.
- Lista Workers com horário da última alteração e atalho para o painel de cada Worker.
- Abre sites, logs e painéis no computador pela rota `/open` do proxy.
- Permite sincronização manual pelo cabeçalho e atualiza automaticamente a cada 10 segundos.
- Mostra estado de sincronização, erro/offline, animação dos cartões e mensagens toast.

#### Configurações utilizadas

- O HTML consulta `http://127.0.0.1:8787/` para receber os projetos Pages, Workers e Account ID.
- O [cf-proxy.ps1](./scripts/powershell/cf-proxy.ps1) usa `$accountId` e `$apiToken` configurados localmente. A rota `/retry` executa a ação de Rebuild.
- O proxy precisa ter permissões de leitura para listar Pages e Workers. O Rebuild também exige escrita no Cloudflare Pages.
- O passo a passo para token, proxy PowerShell e túnel ADB está em [SETTINGS.md](./SETTINGS.md).

#### Tipografia

- Pilha sem serifa do sistema: Apple system, BlinkMacSystemFont, Segoe UI, Roboto e Helvetica/Arial.
- Elementos como hash, branch e metadados usam fonte monoespaçada.

#### Pré-requisitos no PhoneBox

- Widget HTML personalizado habilitado.
- Computador Windows com PowerShell executando `cf-proxy.ps1` e credenciais Cloudflare configuradas localmente.
- Túnel ADB reverso na porta 8787 para que a WebView do PhoneBox no celular acesse o serviço do computador.
- Conexão à internet no computador para consultar a API Cloudflare.
- Para abrir links no PC, o proxy usa Chrome; a ação Rebuild requer um token com permissão de escrita.
- O proxy local permite chamadas CORS de qualquer origem e contém rotas que abrem URLs e acionam rebuilds. Leia os avisos de segurança em [SETTINGS.md](./SETTINGS.md) antes de executá-lo.

#### Demonstração

![Demonstração do widget de sessões da Cloudflare](./assets/images/cloudflare-session.png)

### Playlist do Spotify

**Identificador:** `playlist-spotify-widget`  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/playlist-spotify-widget.html)  
**Tecnologias:** HTML5, CSS3, JavaScript e Spotify Web API.

#### Funcionalidades

- Exibe capa, nome e faixas quando a reprodução está dentro de uma playlist do Spotify.
- Em faixas fora de uma playlist, oculta a playlist anterior e mostra somente o logo do Spotify com animação pulse; o fundo desfocado e a cor do pulso acompanham a capa da faixa atual, como no widget de letras.
- Mostra número/estado da faixa, título, artista, duração e miniatura na visualização da playlist.
- Tocar em uma faixa inicia sua reprodução dentro da playlist.
- Consulta o estado de reprodução a cada 30 segundos e renova o access token periodicamente. Em respostas HTTP 429, respeita o tempo indicado em Retry-After; se o cabeçalho não estiver acessível, interrompe as consultas até o widget ser reaberto.

#### Configurações utilizadas

- As constantes `CLIENT_ID`, `CLIENT_SECRET` e `REFRESH_TOKEN` ficam no início do JavaScript. O Client ID atualmente preenchido no arquivo é específico do app original; configure os dados do seu próprio aplicativo Spotify conforme [SETTINGS.md](./SETTINGS.md).
- Usa os endpoints de reprodução atual, fila, playlist, álbum, iniciar reprodução e avançar faixa da Spotify Web API.
- A autorização precisa incluir leitura do estado de reprodução e da faixa atual, leitura de playlists privadas quando aplicável e controle de reprodução.
- O HTML chama Spotify diretamente; não depende do proxy PhoneBox.
- A página usa fundo transparente e uma moldura escura translúcida com desfoque e borda discreta, no mesmo estilo aplicado ao Bento Dashboard. A transparência depende de o contêiner/WebView do PhoneBox mostrar o fundo externo.

#### Tipografia

- Fontes sem serifa do sistema: Apple system, BlinkMacSystemFont, Segoe UI e Roboto.

#### Pré-requisitos no PhoneBox

- Widget HTML personalizado com JavaScript e acesso à internet.
- Aplicativo próprio no Spotify Developer Dashboard, Redirect URI configurado, conta autorizada e Client ID, Client Secret e Refresh Token corretos.
- Uma sessão Spotify ativa em um dispositivo de reprodução. Os endpoints de controle podem exigir Spotify Premium e disponibilidade de dispositivo ativo, conforme as regras atuais da API.
- As credenciais são usadas no próprio JavaScript do widget e podem ser inspecionadas por quem tem acesso ao HTML/WebView. Não compartilhe a cópia configurada; para uso compartilhado, a renovação de token deve ficar num backend seguro.

#### Demonstração

![Demonstração do widget de playlist do Spotify](./assets/images/playlist.png)

### Letras do Spotify

**Identificador:** `lyrics-spotify-widget`  
[![Ver código HTML](https://img.shields.io/badge/Ver_c%C3%B3digo_HTML-0969DA?style=for-the-badge)](./widgets/html/lyrics-spotify-widget.html)  
**Tecnologias:** HTML5, CSS3, JavaScript, Spotify Web API e LRCLIB.

#### Funcionalidades

- Consulta a faixa atualmente em reprodução no Spotify e procura letras no LRCLIB usando título, primeiro artista, álbum e duração.
- Exibe letras sincronizadas quando disponíveis; marca o trecho atual e os anteriores e rola automaticamente para acompanhar a música.
- Se houver apenas letra simples, exibe o texto sem sincronização.
- Tocar em uma linha sincronizada busca a reprodução para o tempo correspondente da música.
- Atualiza o estado de reprodução a cada 10 segundos e renova o access token periodicamente. Em respostas HTTP 429, respeita o tempo indicado em Retry-After; se o cabeçalho não estiver acessível, interrompe as consultas até o widget ser reaberto.
- Usa a arte da faixa atual como fundo desfocado e tenta extrair dela uma cor dominante para realçar a linha ativa e o indicador de carregamento. Se o navegador impedir a leitura da imagem pelo canvas, mantém o fundo baseado na capa e usa o verde Spotify como cor de destaque.

#### Configurações utilizadas

- `CLIENT_ID`, `CLIENT_SECRET` e `REFRESH_TOKEN` são constantes no JavaScript e devem corresponder ao aplicativo/conta do usuário. Consulte [SETTINGS.md](./SETTINGS.md).
- Usa o endpoint Spotify de faixa atualmente em reprodução e o endpoint de seek; consulta a API pública LRCLIB para as letras.
- Requer autorização para ler a faixa em reprodução e controlar a posição da reprodução.
- Não usa o proxy local; as chamadas são feitas diretamente do HTML para Spotify e LRCLIB.

#### Tipografia

- Fontes sem serifa do sistema: Apple system, BlinkMacSystemFont, Segoe UI, Roboto e Helvetica/Arial.

#### Pré-requisitos no PhoneBox

- Widget HTML personalizado com JavaScript e acesso à internet.
- App Spotify configurado, credenciais válidas e conta autorizada com os escopos necessários.
- Reprodução Spotify ativa para detectar faixa e sincronizar os trechos; a função de seek depende de controle de reprodução permitido pela API.
- Letras dependem de existir uma correspondência no LRCLIB; algumas faixas podem não ter letras sincronizadas ou podem não ser encontradas.
- As credenciais ficam no JavaScript do widget e podem ser inspecionadas por quem tem acesso ao HTML/WebView. Não compartilhe a cópia configurada; para uso compartilhado, mova a renovação do token para um backend seguro.

#### Demonstração

![Demonstração do widget de letras do Spotify](./assets/images/lyrics.png)

## Configuração das integrações

Consulte [SETTINGS.md](./SETTINGS.md) para configurar Spotify, GitHub e Cloudflare.
