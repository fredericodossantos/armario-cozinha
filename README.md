# Armário da Cozinha

Projeto inicial em Godot 4.7.2 para montar e inspecionar armários dentro de uma cozinha 3D. Ele segue a ideia do ASTRO Gêmeo: medidas explícitas, geometria parametrizada e interação visível no ambiente.

## Abrir

Abra `project.godot` no Godot 4.7.2 e execute a cena principal.

No Android, se abrir com a barra de ferramentas do editor, use o ícone de expandir na janela de execução.

## Modelo inicial a partir das fotos

A cena representa a cozinha em corredor, com pia e tanque na parede azulejada, passa-pratos em frente à pia, janela ao fundo e porta lateral de alumínio. As bancadas, aberturas e instalações estão em `dados/cozinha.json`.

- A cena abre na sala, em primeira pessoa. Arraste para olhar ao redor e use a pinça ou a roda do mouse para aproximar.
- Toque em **Armário da Cozinha** para abrir ou recolher os avisos e controles. Use **+ Aproximar** e **− Afastar** para ajustar o zoom.
- Segure **Frente** ou **Trás** para caminhar a partir da vista atual. Use **Esquerda** e **Direita** nos cantos inferiores para andar de lado. Arraste a cena para olhar ao redor. Os botões **Subir** e **Descer** ficam no painel **Armário da Cozinha**. No teclado, use W/A/S/D para andar e E/Q para subir ou descer. A câmera livre pode atravessar a geometria.
- Escolha uma parede na lista e toque em **Ocultar parede selecionada**. Use o mesmo botão para mostrá-la novamente.

A passagem ao lado do balcão leva ao hall com a porta de madeira. A divisória junto à pia pode ser ocultada pelo seletor de paredes.

O [guia de medidas](docs/guia-de-medidas.png) mostra os pontos de referência para usar a trena. Comece pela largura (A), pelo comprimento (B) e pela altura (C).

O JSON está em milímetros. As medidas de trena aplicadas incluem a largura livre da cozinha (178 cm), a altura até o teto (357 cm) e o comprimento entre a parede da janela e a ponta do balcão (403 cm). O ressalto avança 9 cm e começa a 122 cm da parede da janela. O portal de madeira tem 2,5 cm de folga à direita, visto do hall. As dimensões dos rebaixos, a posição longitudinal da divisória e a largura da folha da porta de madeira ainda são aproximadas. Cada caixa em `elementos` usa dois pontos `[x, y, z]`: o menor e o maior limite de cada eixo. O eixo X vai da pia ao passa-pratos, o eixo Z vai da janela à entrada e Y é a altura a partir do piso. O modelo ainda precisa de medidas reais para planejar a fabricação.

## Iluminação

As três lâmpadas começam acesas. Toque nos interruptores da cena para desligar ou ligar a lâmpada correspondente.

- Porta de entrada → lâmpada do hall.
- Geladeira → lâmpada do meio.
- Porta de alumínio → lâmpada perto da janela.

O apartamento tem duas lâmpadas na sala, uma no corredor, uma em cada banheiro, uma na varanda e uma em cada um dos dois quartos à esquerda do corredor. Os interruptores ao lado das portas dos dois quartos controlam as respectivas lâmpadas. Toque no interruptor da parede do fundo da varanda para controlar sua lâmpada. As posições dos pontos de luz foram estimadas pelas fotos e podem ser ajustadas em `luminarias` nos arquivos JSON.

## Proposta de mobiliário

- Balcão de MDF branco com duas portas iguais à direita para acessar o sifão e a prateleira de panelas. À esquerda, o gaveteiro para utensílios usa perfil superior de alumínio.
- A bancada tem uma cuba de inox com cantos arredondados e torneira curva, modeladas a partir das fotos. As dimensões da cuba são aproximadas. A ponta do granito fica a 56 cm do ressalto da parede do tanque.
- Na parede da pia, os dois armários aéreos de MDF branco têm portas de abrir e prateleiras internas. Eles terminam antes da geladeira, no vão de 75 cm entre a ponta da pia e a divisória.
- Toque ou clique diretamente numa porta ou na frente da gaveta para abrir. Toque na própria peça aberta para fechar.

Confira as dimensões dos eletrodomésticos escolhidos, as folgas da geladeira, a fixação dos aéreos e o acesso ao registro antes de definir os recortes e fabricar o mobiliário.

## Próximas informações para o projeto real

Precisaremos medir largura, profundidade e altura da cozinha; posição de portas e janelas; rodapés; tomadas; água/esgoto; fogão, pia e geladeira; e as dimensões desejadas dos armários.


## Vista do apartamento

Use **Frente**, **Trás**, **Esquerda** e **Direita** para percorrer o apartamento integrado. Passe pelo hall para entrar na cozinha. A varanda se liga à sala pela esquadria de correr e à cozinha pela porta de alumínio. O banheiro social fica no fim do corredor dos quartos. Vindo da sala, o primeiro quarto à esquerda fica em frente à suíte. O segundo fica junto ao banheiro social. A porta do banheiro da suíte fica ao lado da janela do quarto.

Toque em **?** para consultar os controles. Toque nas portas dos quartos e dos boxes para abrir ou fechar a passagem. O avatar aparece refletido no espelho da sala e nos dois dos banheiros. O apartamento abre mobiliado. Use **Mobiliado** para alternar a decoração durante a caminhada. Os planejados da cozinha e o guarda-roupa da suíte ficam visíveis nos dois modos.

A vista usa 178 cm de largura livre e 403 cm de comprimento da cozinha como referências de escala, com orientação espelhada para alinhar a parede da pia. As fotos orientaram as aberturas da sala e os detalhes da varanda, do corredor, do banheiro social, da suíte e dos dois quartos à esquerda do corredor. As dimensões dessas áreas e dos demais cômodos são estimadas. O quarto do fundo tem uma cama de casal com a cabeceira junto à parede da janela. A suíte tem um guarda-roupa planejado com portas de correr. Toque na frente do guarda-roupa para abrir ou fechar.

## Paisagem exterior

As fotos fornecidas pelo proprietário estão alinhadas por fachada. A varanda e os dois quartos comuns compartilham `assets/vista-campos.jpg`. A suíte usa `assets/vista-piscina.jpg`. Os recortes evitam o concreto junto às janelas. Os vidros dos banheiros mantêm a privacidade.

O panorama [Suburban Garden](https://polyhaven.com/a/suburban_garden), de Dimitrios Savva e Jarod Guest, sob licença [CC0](https://polyhaven.com/license), preenche as direções sem foto. O enquadramento das duas vistas pode ser ajustado em `scripts/paisagem.gdshader`.

Os acabamentos também usam [Oak Veneer 01](https://polyhaven.com/a/oak_veneer_01) e [Fabric Pattern 05](https://polyhaven.com/a/fabric_pattern_05), da Poly Haven, sob licença [CC0](https://polyhaven.com/license). As texturas foram reduzidas para o projeto móvel.
A sala de jantar usa os modelos [Round Wooden Table 02](https://polyhaven.com/a/round_wooden_table_02), de Ulan Cabanilla, e [Dining Chair 02](https://polyhaven.com/a/dining_chair_02), de James Ray Cock, da Poly Haven, sob [CC0](https://polyhaven.com/license). A cadeira usa malha simplificada e os dois modelos usam texturas de 512 px.

Use **Exterior** para alternar entre dia e noite. A noite escurece as vistas e reduz a luz ambiente para destacar a iluminação dos cômodos. A escolha preserva a posição do avatar e os interruptores internos. [Pesquisa do entorno](docs/referencia-exterior-yes-buriti.md)

## Comando de voz

Toque em **Comando de voz** e diga, por exemplo, “Alexa, acenda a luz da sala” ou “Alexa, apague a luz do corredor”. Na versão Android, toque no campo e use o microfone do teclado do celular, depois toque em **Enviar**. No navegador com reconhecimento de fala, o botão **Ouvir** aplica o comando assim que a frase for reconhecida. Também é possível digitar a frase. O assistente controla as luzes simuladas da sala, cozinha, entrada, varanda, corredor e quartos, incluindo a suíte. Os banheiros ficam fora da simulação por voz.
