# 01 — Avatar, colisão e portas

A pessoa navega pelo apartamento integrado usando os controles atuais. O deslocamento deve respeitar a geometria e as portas devem abrir vãos reais para a passagem.

## Escopo

- Substitua o deslocamento livre da câmera por um avatar controlável com corpo de proporções humanas. Posicione a câmera na altura dos olhos e faça com que ela acompanhe o avatar. Uma cápsula ou forma equivalente pode ser usada para a colisão, enquanto a malha que aparecerá nos espelhos deve ter forma humana. Use uma escala aproximada de adulto, ajustada aos vãos do modelo.
- Preserve o início na sala e os comandos de andar, arrastar para olhar e aproximar por pinça, além dos equivalentes de teclado e mouse já existentes. Qualquer ajuste vertical disponível na navegação deve respeitar as paredes, o piso e o teto.
- A colisão deve bloquear paredes, pisos, limites externos e obstáculos sólidos no percurso, inclusive a frente física dos móveis. Use as aberturas já modeladas para conectar sala, hall, cozinha, varanda e corredor. Mantenha a mesma cena e a interação com portas e gavetas da cozinha, guarda-roupa e interruptores.
- Faça as portas de madeira dos dois quartos à esquerda e da suíte girarem nas dobradiças ao toque ou clique. Preserve o lado de abertura indicado nas fotos e a posição inicial usada na versão de referência quando fizer sentido para o percurso.
- Faça as portas de correr dos boxes do banheiro social e da suíte abrirem e fecharem ao toque ou clique. A folha móvel desliza no trilho; o painel fixo continua na posição. Inclua o puxador na área de interação. O vão deve ser efetivamente transitável quando aberto.
- Faça a colisão acompanhar a folha, inclusive durante a animação. Se o avatar ocupar o espaço que a folha precisa atravessar, interrompa o fechamento com a passagem livre ou reabra a folha. Mantenha um resultado previsível em toques repetidos.
- Deixe o corpo do avatar acessível à renderização dos espelhos da spec 02. A câmera principal deve continuar com uma visão desobstruída em primeira pessoa.

## Referências do código

Em `scripts/main.gd`, veja `_process`, `criar_camera`, `_criar_porta_interna` e `_interagir_na_cena`. As portas, paredes e os dois boxes estão em `dados/apartamento.json`. A cozinha usa `dados/cozinha.json`. A interação por toque e a animação das frentes em `scripts/mobiliario.gd` são referências para o gesto e o comportamento em toques repetidos.

## Critérios de aceite

- Partindo da sala, o usuário chega ao hall, à cozinha, à varanda pelos dois acessos e ao corredor pelos vãos existentes. A câmera não reinicia ou troca de cena nessas passagens.
- Segurar um botão de movimento contra uma parede, um canto, o guarda-corpo ou uma porta fechada não faz o avatar aparecer do outro lado. A mesma verificação vale na diagonal e enquanto olha para cima ou para baixo.
- Nos dois quartos à esquerda e na suíte, pode-se tocar na folha fechada para abrir o vão e tocar de novo para fechar e bloquear a passagem. O avatar consegue sair pelo mesmo percurso.
- Em cada box, só a folha móvel desliza. É possível entrar pelo vão aberto, sair e fechar. Pedir o fechamento com o avatar no vão não o prende nem o lança pelo ambiente.
- Arrastar para olhar, usar a pinça, tocar um interruptor e abrir uma frente da cozinha e uma do guarda-roupa continuam funcionando. Confira o fluxo no Godot e faça um teste de toque na versão web, com o projeto em Compatibility.
