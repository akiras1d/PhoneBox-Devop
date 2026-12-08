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

#### Credenciais e autenticação

- **Token de acesso:** necessário para autenticar requisições à API do GitHub. Podem ser usados fine-grained personal access tokens ou Classic PAT com os escopos mínimos de leitura necessários para perfil, repositórios ou workflows. A autenticação também ajuda a evitar os limites mais restritos de requisições anônimas e permite acesso a recursos privados conforme as permissões concedidas.
- **Identificador da conta (Account ID):** vincula a consulta ou o contexto da sessão ao usuário ou à organização corretos. A integração pode esperar o ID numérico ou o slug da conta/organização.
- **Segredos de aplicação:** necessários quando as consultas passam por um backend, proxy ou fluxo OAuth/webhook. Segredos de cliente, signing secrets e variáveis de ambiente protegem o token e evitam expor credenciais no HTML ou JavaScript enviado ao navegador ou WebView.
- **Gestão segura:** tokens, identificadores de conta e segredos não devem ser fixados no código-fonte público ou compartilhado. Armazene-os em variáveis de ambiente, cofres locais ou na camada de servidor/túnel que fornece os dados ao widget.

### Sessões da Cloudflare

**Identificador:** `cloudflare-session`  
**Código:** [cloudflare-session.html](./cloudflare-session.html)  
**Tecnologias:** HTML5, CSS3 e JavaScript, com integração à API da Cloudflare.

O widget centraliza no painel embutido o acompanhamento de sessões, acessos, rotas ou métricas operacionais da conta Cloudflare. A apresentação mantém a estética escura de alto contraste, com bordas discretas e informações organizadas em blocos compactos para facilitar a leitura.

#### Demonstração

![Demonstração do widget de sessões da Cloudflare](./cloudflare-session.png)

#### Credenciais e autenticação

- **Token de API:** autentica as requisições à API da Cloudflare. Recomenda-se um API Token com permissões granulares e limitadas às operações de leitura exigidas pelo widget, como dados de conta, zonas, acessos ou sessões, evitando chaves globais com permissões amplas.
- **Identificador da conta (Account ID):** direciona as consultas à conta ou organização monitorada, especialmente nos endpoints de conta, e distingue essa conta de outras vinculadas ao mesmo usuário.
- **Segredos de integração:** necessários quando a comunicação passa por um backend, Worker, proxy local ou fluxo de autenticação e assinatura. Client Secrets, Signing Secrets e variáveis de ambiente ajudam a proteger as chaves e a evitar sua exposição no HTML ou JavaScript executado no navegador ou WebView.
- **Isolamento e boas práticas:** tokens, identificadores de conta e segredos não devem ser embutidos nos arquivos front-end compartilhados. Armazene as credenciais em variáveis de ambiente, cofres locais ou na camada intermediária que fornece os dados ao widget.
