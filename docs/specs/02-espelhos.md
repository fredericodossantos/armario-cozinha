# 02 — Espelhos com reflexo em tempo real

Comece com a versão que inclui o avatar controlável da [spec 01](01-avatar-colisao-portas.md).

O espelho da sala e os espelhos sobre as bancadas do banheiro social e da suíte devem mostrar o reflexo do avatar e do ambiente da perspectiva de quem olha. Mantenha a câmera principal em primeira pessoa.

## Escopo

- Adicione o espelho retangular horizontal da sala na parede imediatamente à direita da entrada do corredor, vista de quem está na sala. Use proporções e altura aproximadas conforme a foto de referência. Preserve as posições dos espelhos já modelados nos dois banheiros.
- Renderize cada reflexo com o ponto de vista correspondente ao plano do espelho. O reflexo deve acompanhar o deslocamento e o olhar do avatar, assim como portas, móveis e iluminação dentro do campo refletido.
- Inclua o corpo do avatar na renderização do espelho sem que cabeça ou corpo encubram a visão direta. Respeite a orientação e as bordas do espelho. Evite que a renderização de um espelho capture recursivamente a própria superfície.
- Use uma abordagem compatível com Godot 4.7.2, Compatibility, Android e web. É aceitável reduzir a resolução do reflexo ou limitar a atualização dos espelhos fora de vista, desde que o espelho visível acompanhe a interação.
- Em `scripts/main.gd`, comece por `_criar_loucas_banheiro`, que hoje cria as duas superfícies de espelho.

## Critérios de aceite

- Nos três espelhos, o avatar aparece com tamanho coerente. Ao andar para o lado, aproximar-se ou olhar de outro ângulo, a posição aparente do reflexo muda como num espelho plano.
- Uma folha visível no espelho muda de posição no reflexo durante a abertura ou o fechamento. Uma luz que ilumina a parte refletida altera o reflexo quando é ligada ou apagada.
- De perto e de ângulo oblíquo, o reflexo permanece dentro das bordas. Na visão direta, os controles e a interação em primeira pessoa continuam utilizáveis.
- Confira os três espelhos no Godot e registre o comportamento no Android se houver um aparelho de teste. A validação da exportação web fica para depois da integração das tarefas.
