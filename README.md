# Jogo de Terror (Godot 4)
1. Instale o Godot 4.3+ (https://godotengine.org).
2. No Project Manager, clique em Importar e escolha o project.godot.
3. Aperte F5 para rodar.

## Menu e configurações
O jogo abre num menu (Novo jogo, Configurações, Sair), com mouse ou teclado (setas/W/S, Enter, ESC volta).
Em Configurações: **Tela cheia** (também F11 a qualquer momento), **Janela** (tamanho como múltiplo exato de 480x270:
2x, 3x, 4x... só aparecem os que cabem no seu monitor; em janela isso elimina as bordas) e **Escala**:
- *Pixel perfeito*: cada pixel do jogo vira um quadrado exato (pode sobrar borda preta). É o padrão.
- *Preencher a tela*: ocupa o máximo da tela, mas alguns pixels ficam maiores que outros.
Embaixo dos botões aparece a escala e a borda resultantes. As escolhas são salvas em `user://config.cfg` (autoload `Opcoes`, em `scripts/opcoes.gd`).

## Pausa
**ESC** na guarita abre o menu de pausa (Continuar, Configurações, Sair para o menu) e congela a partida.
ESC de novo continua. Dentro do computador, o ESC só fecha o PC. O progresso ainda não é salvo.

## Dias e visitantes
O jogo tem **3 dias**. Todo dia aparecem os **3 regulares** (Marta, Renato e Carlos) mais 2 a 4 pessoas sorteadas do cadastro.
No começo de cada dia, o jogo já define a fila inteira: quem vem, quem **deve entrar** (50% de chance cada) e,
para quem não deve, 1 ou 2 **falhas** no documento: ID incorreto, data de nascimento impossível, cargo incorreto ou foto diferente.
Todo dia tem pelo menos uma pessoa que entra e uma que não. Em modo debug, a fila do dia aparece no Output.
Os IDs seguem o formato letra + 3 números + 2 letras (ex.: K482QX) e são sorteados a cada jogo novo.
Tudo é configurável no topo de `scripts/data/dados.gd` (dias, chances, tipos de falha) e a lógica fica em `scripts/gerador.gd`.

## Como funciona
Você é o segurança da guarita no turno da noite. Um visitante chega na janela (esquerda) e deixa o crachá na bancada.
Clique no **monitor** (ou no crachá) para abrir o computador e **valide a identidade** com os dados dele:
foto, ID, cargo e data de nascimento. Depois clique em **LIBERAR** ou **NEGAR**.
Um ponto vermelho no monitor indica e-mail novo. Ao fim do turno, clique para começar o próximo dia.

## Computador
Área de trabalho com ícones. Cada app abre uma janela que só pode ser **movida** (arraste a barra de título)
e **fechada** (x). Janelas se sobrepõem; clicar em uma a traz para a frente. ESC ou "Sair" volta à guarita.
- **Funcionários**: ID, nome, cargo e nascimento (com filtro)
- **Documentos**: textos e fotos cadastrais (arquivos F-xxxx.png)
- **E-mail**: caixa de entrada que ganha mensagens novas a cada dia
- **Identidade**: o crachá apresentado pelo visitante atual

## Resolução
O jogo roda em **480x270** (escala inteira: 3x numa janela 1440x810, 4x em tela cheia 1080p).
Fica tudo em `scripts/tela.gd`; para trocar, altere lá e em Project Settings > Display > Window.
A cena da guarita foi desenhada em 320x180 e fica centralizada (`ORIGEM` em `game.gd`), sobrando espaço em volta.

## Arte
- `res://art/wallpaper.png`: papel de parede do computador, do tamanho da tela (480x270; os 16 px de baixo ficam sob a barra de tarefas). Se tiver outro tamanho, é esticado.
- Ícones dos apps: o caminho de cada um fica no campo `icone` de `scripts/apps/registro.gd`
  (hoje `res://art/app_employee.png`, `app_documents.png`, `app_email.png`, `app_id_card.png`).
  Se o campo `icone` for omitido, o padrão é `res://art/icons/<id>.png`. Sem PNG, aparece um quadrado colorido.
  Qualquer tamanho serve (hoje 20x14); o nome do app aparece embaixo, com sombra para ler em qualquer fundo.
- Nas importações de PNG, use o preset **2D Pixel**. Os arquivos `.pixil` são os originais do Pixilart.

## Como adicionar um app novo
1. Copie `scripts/apps/app_modelo.gd` para `scripts/apps/app_<nome>.gd` e escreva o conteúdo em `construir(tam)`.
   (`atualizar()` é opcional e roda toda vez que o computador abre.)
2. Em `scripts/apps/registro.gd`, adicione uma entrada na lista `APPS` (id, icone, nome, tam, cor, script).
3. Coloque o ícone em `res://art/` e informe o caminho no campo `icone` da entrada (ou use `res://art/icons/<id>.png`).
Pronto: o ícone aparece sozinho e a janela já pode ser movida, sobreposta e fechada.

## Estrutura
- scripts/menu.gd + menu.tscn: menu inicial (cena de abertura do projeto)
- scripts/menu_pausa.gd: menu de pausa (ESC)
- scripts/painel_opcoes.gd: painel de configurações, usado no menu inicial e na pausa
- scripts/nav_botoes.gd, scripts/ui_pixel.gd: navegação por teclado e funções para montar menus
- scripts/opcoes.gd: autoload Opcoes (tela cheia, tamanho da janela e escala)
- scripts/botao_pixel.gd: botão reutilizável
- scripts/game.gd: a guarita
- scripts/computador.gd: desktop (ícones, janelas, barra de tarefas)
- scripts/janela_app.gd: janela (mover/fechar)
- scripts/apps/registro.gd: lista de apps do computador
- scripts/apps/app_*.gd: conteúdo de cada app; app_modelo.gd é o modelo para novos
- scripts/retrato.gd: foto desenhada por código (troque por imagens reais depois)
- scripts/game_state.gd: autoload GameState (dia, fila, e-mails lidos, placar)
- scripts/gerador.gd: sorteia IDs, falhas e a fila de cada dia (com semente)
- scripts/data/dados.gd: configuração dos dias, cadastro base, documentos, e-mails e textos
- scripts/text_display.gd: caixa de texto com máquina de escrever
