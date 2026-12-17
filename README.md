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

## Estrutura
- scripts/game.gd: a guarita
- scripts/computador.gd: desktop e abertura das janelas
- scripts/janela_app.gd: janela (mover/fechar)
- scripts/app_*.gd: conteúdo de cada app
- scripts/retrato.gd: foto desenhada por código (troque por imagens reais depois)
- scripts/game_state.gd: autoload GameState (dia, fila, e-mails lidos, placar)
- scripts/data/dados.gd: funcionários, documentos, e-mails e visitantes por dia. Edite aqui para criar casos
- scripts/text_display.gd: caixa de texto com máquina de escrever
