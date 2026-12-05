# 03 — Botão de apartamento mobiliado

Inclua um botão que alterna entre o apartamento como está hoje e uma versão completa, com decoração elegante, arte e abajures. A referência já inclui a cozinha equipada e a cama e o guarda-roupa no quarto do fundo. Esse é o estado inicial e o estado a restaurar ao desligar o modo mobiliado.

## Escopo

- Distribua os móveis e a decoração pela sala, varanda, quartos e suíte. Use os banheiros, corredor e cozinha para complementos que façam sentido e preservem as passagens, os interruptores e o projeto da cozinha. Para a primeira proposta, sugere-se uma paleta neutra e quente, com madeira, tecidos, arte nas paredes e pontos de luz decorativos.
- Inclua pelo menos uma composição de estar e jantar, mobiliário de quarto, quadros ou outra arte e abajures. Use arte e ativos originais ou com licença compatível com a distribuição web.
- Organize os móveis extras como parte do modo mobiliado, de modo que seja possível alterar a decoração sem editar a arquitetura. Use um botão com estado claro, acessível na interface de toque.
- Ao alternar, preserve a posição e o olhar do avatar, o estado das luzes existentes e o das portas já abertas. Ative e desative também a colisão dos móveis extras. Trate a situação em que o usuário liga o modo ocupando o espaço de um móvel e garanta que ele consiga voltar a circular.
- A decoração pode ser desenvolvida antes da [spec 01](01-avatar-colisao-portas.md). Valide a versão final com o avatar e a colisão integrados.

## Critérios de aceite

- A cena começa com a cozinha e o quarto do fundo no estado atual. Um toque mostra a decoração completa; outro restaura a cena inicial.
- Os quadros e abajures são visíveis na versão mobiliada. É possível caminhar até os ambientes, usar os interruptores e abrir as portas sem que a decoração bloqueie os vãos ou a área de toque.
- Alternar três vezes no mesmo lugar não duplica móveis e não muda a posição, o olhar ou os interruptores. No modo inicial, é possível passar pelo espaço anteriormente ocupado por um móvel extra.
- A decoração e os dois estados funcionam no Godot e aparecem na exportação web.
