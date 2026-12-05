# Armário da Cozinha

Projeto inicial em Godot 4.7.2 para montar e inspecionar armários dentro de uma cozinha 3D. Ele segue a ideia do ASTRO Gêmeo: medidas explícitas, geometria parametrizada e interação visível no ambiente.

## Abrir

Abra `project.godot` no Godot 4.7.2 e execute a cena principal.

No Android, se abrir com a barra de ferramentas do editor, use o ícone de expandir na janela de execução.

## Modelo inicial a partir das fotos

A cena representa a cozinha em corredor, com pia e tanque na parede azulejada, passa-pratos em frente à pia, janela ao fundo e porta lateral de alumínio. As bancadas, aberturas e instalações estão em `dados/cozinha.json`.

- A cena abre na vista de dentro. Arraste para olhar ao redor e use a pinça ou a roda do mouse para aproximar.
- Toque em **Armário da Cozinha** para abrir ou recolher os avisos e controles. No painel, escolha **Vista geral**, **De dentro da cozinha** ou **Da sala para a cozinha**. Use **+ Aproximar** e **− Afastar** para ajustar o zoom.
- Segure **Frente** ou **Trás** no canto inferior direito para caminhar a partir da vista atual. Arraste a cena para olhar ao redor. Os botões **Subir** e **Descer** ficam no painel **Armário da Cozinha**. No teclado, use W/A/S/D para andar e E/Q para subir ou descer. A câmera livre pode atravessar a geometria.
- Escolha uma parede na lista e toque em **Ocultar parede selecionada**. Use o mesmo botão para mostrá-la novamente.

A passagem ao lado do balcão leva ao hall com a porta de madeira. A divisória junto à pia pode ser ocultada pelo seletor de paredes.

O [guia de medidas](docs/guia-de-medidas.png) mostra os pontos de referência para usar a trena. Comece pela largura (A), pelo comprimento (B) e pela altura (C).

O JSON está em milímetros. As medidas de trena aplicadas incluem a largura livre da cozinha (178 cm), a altura até o teto (357 cm) e o comprimento entre a parede da janela e a ponta do balcão (403 cm). O ressalto avança 9 cm e começa a 122 cm da parede da janela. O portal de madeira tem 2,5 cm de folga à direita, visto do hall. As dimensões dos rebaixos, a posição longitudinal da divisória e a largura da folha da porta de madeira ainda são aproximadas. Cada caixa em `elementos` usa dois pontos `[x, y, z]`: o menor e o maior limite de cada eixo. O eixo X vai da pia ao passa-pratos, o eixo Z vai da janela à entrada e Y é a altura a partir do piso. O modelo ainda precisa de medidas reais para planejar a fabricação.

## Proposta de mobiliário

- Balcão de MDF branco com duas portas para acesso ao sifão, gaveta baixa sob a cuba, gaveteiro para utensílios e um compartimento de panelas com prateleira. As gavetas usam perfil superior de alumínio.
- Do lado direito da pia, olhando de frente para ela, há uma proposta de cooktop metálico de duas bocas. O trecho existente do granito nesse lado mede cerca de 34 cm.
- Na parede da pia, o armário aéreo tem duas portas de abrir e uma prateleira. Ao lado ficam os nichos aéreos, com forno compacto embaixo e micro-ondas em cima. Os aéreos terminam antes da geladeira, no vão de 75 cm entre a ponta da pia e a divisória.
- Toque ou clique diretamente numa porta ou na frente da gaveta para abrir. Toque na própria peça aberta para fechar.

Confira as dimensões dos eletrodomésticos escolhidos, os afastamentos exigidos pelo fabricante, a ventilação, a altura de uso, a fixação dos aéreos e o acesso ao registro antes de definir os recortes e fabricar o mobiliário.

## Próximas informações para o projeto real

Precisaremos medir largura, profundidade e altura da cozinha; posição de portas e janelas; rodapés; tomadas; água/esgoto; fogão, pia e geladeira; e as dimensões desejadas dos armários.
