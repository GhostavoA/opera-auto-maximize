# opera-auto-maximize

Script [AutoHotkey v2](https://www.autohotkey.com/) para Windows que maximiza automaticamente a janela do Opera quando uma aba é arrastada para outro monitor.

Feito para o **Opera GX**, mas em princípio funciona também no Opera comum, já que as duas versões rodam com o mesmo processo (`opera.exe`).

## O problema

Ao arrastar uma aba de uma janela maximizada do Opera para outro monitor, a janela nova herda o tamanho da janela de origem: fica do tamanho da tela (ou quase), mas **não maximizada**. Consequências:

- é preciso maximizar manualmente toda vez;
- a janela pode cobrir a barra de tarefas, inclusive quando ela está configurada para ocultar automaticamente;
- os botões de minimizar, maximizar e fechar ficam fora da posição habitual.

O Opera não oferece configuração para mudar esse comportamento.

## O que o script faz

Roda em segundo plano e, sempre que uma janela do Opera **aparece** ou **muda de monitor**, verifica se ela ocupa pelo menos 90% da área útil do monitor sem estar maximizada. Se ocupar, maximiza.

- Age só depois que o botão do mouse é solto, então não interfere no arraste.
- Não mexe em tela cheia (F11 ou vídeo em tela cheia).
- Restaurar ou redimensionar uma janela manualmente no mesmo monitor não é desfeito.
- Janelas menores que o limiar são ignoradas.

## Requisitos

- Windows 10 (versão 1703 ou superior) ou Windows 11
- AutoHotkey v2.0 ou superior
- Opera GX ou Opera

## Instalação

1. Instale o [AutoHotkey v2](https://www.autohotkey.com/).
2. Baixe o arquivo `opera-maximizar.ahk`.
3. Dê dois cliques no arquivo. Um ícone "H" aparece na bandeja do sistema enquanto o script está ativo.

**Iniciar com o Windows:** `Win + R` → digite `shell:startup` → coloque um atalho para `opera-maximizar.ahk` na pasta que abrir.

**Pausar ou encerrar:** clique com o botão direito no ícone da bandeja → *Pause Script* ou *Exit*.

## Configuração

Variáveis no início do arquivo:

| Variável | Padrão | Função |
|---|---|---|
| `PROCESSOS` | `opera.exe` | Executáveis monitorados, em minúsculas. Exemplo com dois: `Map("opera.exe", true, "chrome.exe", true)` |
| `LIMIAR` | `0.90` | Fração mínima da área útil do monitor (largura e altura) para a janela ser maximizada. Diminua (ex.: `0.5`) se costuma arrastar abas de um monitor menor para um maior. |
| `INTERVALO` | `200` | Intervalo entre verificações, em milissegundos. |

Em princípio funciona com outros navegadores baseados em Chromium (Chrome, Edge, Brave) adicionando o executável em `PROCESSOS`, mas isso não foi testado.

## Como funciona

1. A cada `INTERVALO` ms, o script pega a janela ativa e ignora se ela não pertencer a um processo de `PROCESSOS`.
2. Ignora a janela se estiver minimizada, em tela cheia (sem o estilo `WS_THICKFRAME`) ou se o botão esquerdo do mouse estiver pressionado.
3. Identifica o monitor pelo centro da janela. Se for a primeira vez que a janela é vista, ou se ela mudou de monitor desde a última verificação, avalia: estado normal e tamanho maior ou igual a `LIMIAR` da área útil → `WinMaximize`.
4. Guarda o monitor de cada janela para não reavaliá-la sem necessidade; a cada minuto descarta registros de janelas já fechadas.
5. O script se declara *per-monitor DPI aware* (`SetThreadDpiAwarenessContext`) para comparar tamanhos corretamente quando os monitores têm escalas diferentes.

Ser avaliado por mudança de monitor cobre também o caso em que a aba arrastada é a única da janela: nesse caso o Opera move a própria janela (já restaurada) em vez de criar uma nova.

## Limitações

- A detecção de tela cheia assume o comportamento do Chromium, que retira a borda redimensionável da janela nesse modo. Se uma versão futura do Opera mudar isso, um vídeo em tela cheia pode ser maximizado e sair da tela cheia.
- Uma janela que você deixe intencionalmente com 90% ou mais da tela e mova para outro monitor também será maximizada.
- Só a janela ativa é verificada (a janela recém-arrastada sempre fica ativa).

## Licença

[MIT](LICENSE)
