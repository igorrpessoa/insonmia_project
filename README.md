# Jogo de Terror (Godot 4)
1. Instale o Godot 4.3+ (https://godotengine.org).
2. No Project Manager, clique em Importar e escolha o project.godot.
3. Aperte F5 para rodar.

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

## Arte
- `res://art/wallpaper.png`: papel de parede do computador, 320x180 (os 16 px de baixo ficam sob a barra de tarefas).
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
- scripts/game.gd: a guarita
- scripts/computador.gd: desktop (ícones, janelas, barra de tarefas)
- scripts/janela_app.gd: janela (mover/fechar)
- scripts/apps/registro.gd: lista de apps do computador
- scripts/apps/app_*.gd: conteúdo de cada app; app_modelo.gd é o modelo para novos
- scripts/retrato.gd: foto desenhada por código (troque por imagens reais depois)
- scripts/game_state.gd: autoload GameState (dia, fila, e-mails lidos, placar)
- scripts/data/dados.gd: funcionários, documentos, e-mails e visitantes por dia
- scripts/text_display.gd: caixa de texto com máquina de escrever
