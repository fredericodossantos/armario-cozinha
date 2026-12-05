# 04 — Paisagem visível para fora

Mostre uma paisagem provisória onde o apartamento tem vista externa, incluindo as janelas e a varanda. O usuário enviará depois uma foto real para orientar a adaptação da vista.

## Escopo

- Faça a paisagem ter continuidade entre os cômodos. Use uma referência exterior comum para os ângulos da varanda, sala, cozinha, quartos e suíte. Ao olhar na mesma direção por aberturas vizinhas, a paisagem deve combinar.
- Preserve esquadrias, redes e guarda-corpo. Onde houver vidro fosco, conserve o efeito de privacidade e deixe passar a claridade ou as formas difusas compatíveis com esse vidro.
- Organize a paisagem e sua orientação de modo que seja possível trocar a referência por uma adaptação da foto real sem remodelar janelas, paredes ou a planta. Use uma referência provisória original ou com licença de distribuição.
- Mantenha a exportação web em Compatibility. Comece pelos limites da geometria em `dados/cozinha.json` e `dados/apartamento.json` e pelo ambiente e materiais em `scripts/main.gd`.

## Critérios de aceite

- Da varanda e de cada janela com vidro transparente, o visitante vê uma paisagem no exterior. Ao se mover e olhar obliquamente, os caixilhos e as redes continuam na frente da vista.
- A paisagem é coerente em aberturas que dão para o mesmo lado. Nas janelas foscas do banheiro, a vista mantém a opacidade prevista.
- É possível substituir a paisagem por outra referência e repetir a inspeção sem editar a geometria do apartamento. A versão provisória carrega no navegador.
