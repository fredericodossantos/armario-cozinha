# Armário da Cozinha

Projeto inicial em Godot 4.7.2 para montar e inspecionar armários dentro de uma cozinha 3D. Ele segue a ideia do ASTRO Gêmeo: medidas explícitas, geometria parametrizada e interação visível no ambiente.

## Abrir

Abra `project.godot` no Godot 4.7.2 e execute a cena principal.

No Android, se abrir com a barra de ferramentas do editor, use o ícone de expandir na janela de execução.

## Modelo inicial a partir das fotos

A cena representa a cozinha em corredor, com pia e tanque na parede azulejada, passa-pratos em frente à pia, janela ao fundo e porta lateral de alumínio. As bancadas, aberturas e instalações estão em `dados/cozinha.json`.

- A cena abre na vista de dentro. Arraste para olhar ao redor e use a pinça ou a roda do mouse para aproximar.
- Toque em **Armário da Cozinha** para abrir ou recolher os avisos e controles. No painel, use **Geral / De dentro** para trocar de vista ou **+ Aproximar** e **− Afastar** para ajustar o zoom.
- Escolha uma parede na lista e toque em **Ocultar parede selecionada**. Use o mesmo botão para mostrá-la novamente.

O [guia de medidas](docs/guia-de-medidas.png) mostra os pontos de referência para usar a trena. Comece pela largura (A), pelo comprimento (B) e pela altura (C).

Todas as dimensões são estimativas provisórias em milímetros. Cada caixa em `elementos` usa dois pontos `[x, y, z]`: o menor e o maior limite de cada eixo. O eixo X vai da pia ao passa-pratos, o eixo Z vai da janela à entrada e Y é a altura a partir do piso. O modelo ainda precisa de medidas reais para planejar a fabricação.

## Próximas informações para o projeto real

Precisaremos medir largura, profundidade e altura da cozinha; posição de portas e janelas; rodapés; tomadas; água/esgoto; fogão, pia e geladeira; e as dimensões desejadas dos armários.
