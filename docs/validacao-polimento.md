# Validação do polimento no computador

A planta da suíte é estimada: o guarda-roupa planejado de 2,10 × 2,40 × 0,54 m foi colocado provisoriamente na parede do fundo, com as portas voltadas para o quarto. No modo mobiliado, a cama foi deslocada para liberar sua frente. As medidas são apenas de visualização, não de fabricação. A cama do quarto do fundo está com a cabeceira sob o peitoril; a posição exata depende de confirmação por fotografia. A passagem junto à cama da suíte é estreita e deve ser conferida com as medidas reais.

Em Linux, Godot 4.7.2, Compatibility/OpenGL via Mesa llvmpipe: inspeção das vistas de sala, cozinha, varanda, quarto do fundo, suíte e banheiro social. Os testes `teste_mobiliado.gd`, `teste_teto_avatar.gd` e `teste_guarda_suite.gd` passaram; o último projeta o toque nas duas folhas, abrindo e fechando cada uma. O modo mobiliado foi testado quanto a colisões, interruptor e porta. Na revisão integrada, a ajuda abriu, os três espelhos renderizaram a cena no Godot e a passagem até o armário da suíte ficou livre nos dois modos. As capturas finais mostram o estado correto do botão de mobília. A conferência no aparelho Android e o percurso manual completo permanecem pendentes.

As formas arredondadas de estofados usam até 192 triângulos por peça, contra 12 em uma caixa; malhas de mesmo tamanho e materiais de mesma cor são compartilhados. Isso aumenta a geometria da decoração apenas quando visível. Não foi feita medição de quadros ou memória em aparelho Android. O cenário e o avatar continuam estilizados e ainda admitem refinamento.

O panorama e as duas texturas fotográficas somam cerca de 0,5 MB de arquivos de origem. As texturas de madeira e tecido são compartilhadas entre peças e os três espelhos continuam sendo atualizados só quando visíveis.
