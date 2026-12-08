# PhoneBox-Devop

Repositório para registrar alterações de código dos arquivos HTML personalizados do agente PhoneBox e documentar os widgets utilizados em seus painéis.

## Widgets

### Relógio & Bento Dashboard

**Identificador:** `card-time`  
**Código:** [card-time.html](./card-time.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript puro.

O widget combina um relógio em matriz de pontos, inspirado na identidade visual Ndot da Nothing OS, com indicadores complementares de calendário, clima e telemetria local. O conjunto utiliza um layout em grade do tipo **bento**, pensado para execução em painéis embutidos, como o PhoneBox.

#### Demonstração

![Demonstração do Relógio & Bento Dashboard com relógio em matriz de pontos, calendário, clima e estado de conectividade](./clock-demo.png)

#### O que o painel apresenta

- **Relógio:** horas e minutos em pontos circulares, acompanhados de segundos na vertical.
- **Calendário:** mês, dia e dia da semana.
- **Clima:** temperatura, sensação térmica, máxima, mínima e ícone da condição climática.
- **Telemetria local:** identificação do computador e indicação de conectividade.
- **Progresso diário:** barra segmentada e percentual acumulado do dia.

#### Arquitetura e apresentação

- **Grade e superfície:** Layout bento sobre fundo escuro, com cartões de borda sutil e cantos arredondados responsivos definidos com `clamp()`.
- **Horas e minutos:** Matriz vetorial customizada de 5 × 7 pontos circulares por dígito, com separador de dois-pontos.
- **Segundos:** Tipografia JetBrains Mono com `tabular-nums` e orientação vertical por meio de `writing-mode: vertical-rl`.
- **Renderização:** O SVG `#dot-clock` é redesenhado apenas quando a string do horário ou o estado de visibilidade dos dois-pontos (`colonVisible`) muda, evitando redesenhos desnecessários a cada quadro.
- **Progresso diário:** Barra na base do relógio, dividida em três segmentos de oito horas, com preenchimento verde e indicador acumulado de 0% a 100%.

#### Paleta de cores

- **Fundo:** `#0d0d0d`
- **Superfície dos cartões:** `#161616`
- **Bordas:** `#262626`
- **Progresso e estado online:** `#1ed760`
- **Destaques na demonstração:** `#f38020`

### Sessão do GitHub

**Identificador:** `github-session`  
**Código:** [github-session.html](./github-session.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript, com integração à API do GitHub.

O widget exibe no painel embutido informações da conta GitHub, repositórios, eventos recentes ou atividade de desenvolvimento. Mantém a identidade visual escura do painel, com cartões de bordas sutis e tipografia monoespaçada.

#### Demonstração

![Demonstração do widget de sessão do GitHub](./github-session.png)

#### Configuração da integração

Consulte o [documento de configuração das integrações de API](./SETTINGS.md) para configurar GitHub, Cloudflare e Spotify.


### Playlist do Spotify

**Identificador:** `playlist-spotify-widget`  
**Código:** [playlist-spotify-widget.html](./playlist-spotify-widget.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript, com integração à API do Spotify.

O widget exibe e controla uma playlist ou álbum, incluindo faixas e controles de reprodução do Spotify.

#### Configuração da integração

Consulte o [guia de configurações dos widgets](./SETTINGS.md) para configurar as credenciais e a autorização do Spotify.

### Letras do Spotify

**Identificador:** `lyrics-spotify-widget`  
**Código:** [lyrics-spotify-widget.html](./lyrics-spotify-widget.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript, com integração à API do Spotify e ao serviço LRCLIB para letras sincronizadas.

O widget acompanha a faixa em reprodução e apresenta letras sincronizadas, quando disponíveis, com navegação entre trechos da música.

#### Configuração da integração

Consulte o [guia de configurações dos widgets](./SETTINGS.md) para configurar as credenciais e a autorização do Spotify.

### Sessões da Cloudflare

**Identificador:** `cloudflare-session`  
**Código:** [cloudflare-session.html](./cloudflare-session.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript, com integração à API da Cloudflare.

O widget centraliza no painel embutido o acompanhamento de sessões, acessos, rotas ou métricas operacionais da conta Cloudflare. A apresentação mantém a estética escura de alto contraste, com bordas discretas e informações organizadas em blocos compactos para facilitar a leitura.

#### Demonstração

![Demonstração do widget de sessões da Cloudflare](./cloudflare-session.png)

#### Configuração da integração

Consulte o [documento de configuração das integrações de API](./SETTINGS.md) para configurar GitHub, Cloudflare e Spotify.