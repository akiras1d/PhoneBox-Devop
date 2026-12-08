# PhoneBox-Devop

Repositório para registrar alterações de código dos arquivos HTML personalizados do agente PhoneBox e documentar os widgets utilizados em seus painéis.

## Widgets

### Relógio & Bento Dashboard

**Identificador:** `card-time`  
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

| Elemento | Descrição |
| --- | --- |
| Grade e superfície | Layout bento sobre fundo escuro, com cartões de borda sutil e cantos arredondados responsivos definidos com `clamp()`. |
| Horas e minutos | Matriz vetorial customizada de 5 × 7 pontos circulares por dígito, com separador de dois-pontos. |
| Segundos | Tipografia JetBrains Mono com `tabular-nums` e orientação vertical por meio de `writing-mode: vertical-rl`. |
| Renderização | O SVG `#dot-clock` é redesenhado apenas quando a string do horário ou o estado de visibilidade dos dois-pontos (`colonVisible`) muda, evitando redesenhos desnecessários a cada quadro. |
| Progresso diário | Barra na base do relógio, dividida em três segmentos de oito horas, com preenchimento verde e indicador acumulado de 0% a 100%. |

#### Paleta de cores

| Aplicação | Cor |
| --- | --- |
| Fundo | `#0d0d0d` |
| Superfície dos cartões | `#161616` |
| Bordas | `#262626` |
| Progresso e estado online | `#1ed760` |
| Destaques na demonstração | `#f38020` |
