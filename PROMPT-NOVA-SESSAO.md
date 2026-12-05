# Prompt para iniciar uma nova sessão

Copie o trecho abaixo para o novo agente.

---

Quero continuar o projeto **Armário da Cozinha** em [fredericodossantos/armario-cozinha](https://github.com/fredericodossantos/armario-cozinha), branch `main`. Leia este resumo e confira o `README.md` e os arquivos da área que eu pedir para mudar. Use o GitHub como fonte do estado atual.

## Como eu uso

- Uso **Godot 4.7.2 no Android**, com o projeto local em `/storage/emulated/0/Godot/armario_cozinha`. Atualizo pelo Termux com `cd /storage/emulated/0/Godot/armario_cozinha && git pull --ff-only` e executo de novo pelo Godot.
- Faça mudanças incrementais, teste no Godot e envie cada etapa concluída à `main` para eu baixar. Diga o que mudou e informe o commit. O fluxo atual é local. Houve uma exportação web anterior para teste, mas não publique no itch.io nem altere a exportação sem eu pedir.
- Mantenha o projeto neste repositório. O Grafo foi consultado como possível referência de planta, e o Astro Gêmeo é outro projeto. Não dependa do histórico longo do chat para retomar.

## Estado do projeto

- `scenes/main.tscn` abre o apartamento integrado. `scripts/main.gd` monta a cena, controla a câmera, a interface, a iluminação e os toques. `scripts/pia.gd` modela a bancada e a cuba. `scripts/mobiliario.gd` monta os móveis e anima portas e gavetas.
- `dados/cozinha.json` guarda a geometria e os módulos em milímetros. A cozinha usa fotos e medidas de trena. As referências principais são **178 cm** de largura livre, **403 cm** da face da parede da janela até a linha da ponta livre do granito do passa-pratos e **357 cm** de altura. Há **56 cm** entre a ponta da bancada da pia e o ressalto. A parede do tanque avança **9 cm** a partir de um ponto a **122 cm** da parede da janela. O vão da geladeira entre a bancada e a divisória mede **75 cm**. Rebaixos do teto, medidas da cuba e outros detalhes ainda são aproximados. Consulte o JSON e os desenhos em `docs/` ao alterar a geometria.
- A cozinha tem cuba de inox arredondada, torneira curva, sifão e geladeira no vão da divisória. Sob a pia ficam **duas portas iguais à direita**, sem gaveta abaixo delas, e **o gaveteiro à esquerda**. Os aéreos têm portas e prateleiras. O acabamento é MDF branco, com perfis de alumínio nas gavetas. Cooktop e nichos de forno e micro-ondas foram retirados. Toque nas portas e gavetas para abrir e fechar.
- As três lâmpadas da cozinha e do hall começam acesas, com a intensidade reduzida pela metade. O interruptor junto à entrada liga a luz do hall, o da geladeira liga a luz do meio e o da porta de alumínio liga a luz perto da janela. As posições dos pontos de luz ainda são estimadas.
- O projeto abre **na sala, em primeira pessoa, na altura dos olhos**. Quero andar pela sala, cozinha, varanda e demais cômodos na mesma cena. Os botões fixos **Frente**, **Trás**, **Esquerda** e **Direita** deslocam a câmera. Arrastar muda o olhar e a pinça dá zoom.

## Apartamento e próximos pedidos

`dados/apartamento.json` contém o traçado proporcional feito a partir da imagem que mandei. Ela pode ser de uma unidade espelhada. A orientação do modelo foi escolhida para alinhar a cozinha medida à planta. As fotos já orientaram as aberturas da sala, a varanda, o corredor, o banheiro social, a suíte e os dois quartos à esquerda do corredor. O primeiro fica em frente à suíte e o segundo junto ao banheiro social. No quarto da suíte, a porta do banheiro fica ao lado da janela com rede. A varanda se liga à sala e à cozinha. A sala tem dois pontos de luz e a varanda tem um ponto com interruptor na parede do fundo. As dimensões da sala, da varanda, dos quartos, dos banheiros e de seus vãos ainda precisam ser conferidas comigo. O quarto do fundo tem cama de casal. O guarda-roupa planejado com portas de correr fica na suíte. O restante do mobiliário fica na cozinha. A vista em primeira pessoa não exibe nomes de ambientes flutuando.

Comece pela próxima mudança que eu pedir. Preserve a distinção entre medida confirmada e estimativa, e pergunte só pelas medidas ou fotos necessárias para aquela etapa. Os modelos provisórios servem para visualização e planejamento. Antes de fabricar, confira as medidas no imóvel.

---
