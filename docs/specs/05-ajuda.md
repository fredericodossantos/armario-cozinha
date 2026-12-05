# 05 — Tutorial no botão ?

Coloque um botão **?** num canto da tela para ajudar quem entra no apartamento pela primeira vez. O tutorial acompanha os controles que estiverem disponíveis na versão integrada.

## Escopo

- O botão deve estar visível ao abrir o apartamento e ser fácil de tocar no Android e no navegador. Escolha um canto que não se sobreponha ao painel existente ou aos botões de caminhada e dê ao controle um nome acessível, como “Ajuda”.
- Ao tocar ou clicar, abra uma ajuda breve em português. Explique como andar, olhar ao redor, aproximar, usar os interruptores, abrir portas e interagir com o botão de mobília. Mostre os atalhos de teclado e mouse que estiverem implementados.
- A ajuda tem um botão de fechar. Os gestos e cliques feitos dentro da ajuda são consumidos pela interface, sem acionar controles ou peças da cena por baixo.
- O painel pode ser criado em paralelo. Antes de terminar, confira seus textos e sua posição junto à versão que contém a [spec 01](01-avatar-colisao-portas.md) e a [spec 03](03-modo-mobiliado.md).

## Critérios de aceite

- Da tela inicial, o usuário abre a ajuda pelo **?**, entende os comandos e fecha a ajuda no mesmo ponto em que estava. O estado das portas e luzes é preservado.
- Tocar, clicar ou deslizar dentro do painel não anda pela cena, não gira a câmera e não aciona uma porta ou um interruptor atrás do painel.
- Em tela pequena, o texto cabe ou pode rolar e o fechamento permanece alcançável. Teste o toque no navegador e confira o comando de fechar com teclado na versão desktop.
