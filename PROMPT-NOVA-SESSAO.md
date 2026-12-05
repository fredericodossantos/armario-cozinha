# Prompt para iniciar uma nova sessão

Copie o texto abaixo para a nova sessão depois de abrir este repositório no Codex:

---

Quero continuar o projeto **Armário da Cozinha** deste repositório. Leia primeiro o `README.md`, `dados/cozinha.json` e a cena/script em `scenes/` e `scripts/`.

## Objetivo

Criar uma ferramenta interativa em Godot para visualizar e planejar os armários da minha cozinha em 3D, usando medidas reais que eu fornecer. Quero executar o projeto localmente no Godot; não quero publicar páginas web nem configurar Cloudflare/Pages.

## Estado atual

- Projeto standalone em Godot 4.7.2.
- A cena principal monta uma cozinha e módulos de armário a partir de `dados/cozinha.json`.
- A geometria atual e as dimensões são apenas demonstração. Não representam a cozinha real e não devem ser usadas para fabricação.
- O painel permite escolher um módulo e abrir/fechar as portas; arrastar gira a vista e a roda do mouse controla o zoom.

## Como trabalhar

1. Mantenha este projeto separado do repositório Astro Gêmeo.
2. Faça mudanças incrementais e explique o que foi alterado.
3. Preserve o formato JSON e valide dimensões, posições e limites da cozinha ao adicionar recursos.
4. Antes de tratar o modelo como um plano real, peça as medidas que faltam: largura, profundidade e altura; posição e dimensões de portas/janelas; tomadas e pontos de água/esgoto; eletrodomésticos; rodapés e obstáculos. Nunca invente medidas reais.
5. Não publique, não crie Cloudflare Pages/Workers e não configure segredos de Cloudflare para este fluxo. Não peça nem grave tokens ou credenciais no repositório.
6. Rode localmente no Godot. Se for necessário verificar o projeto, use Godot 4.7.2 e descreva o resultado.

Comece me mostrando o estado atual da cena e proponha o próximo passo para substituir as dimensões de demonstração pelas medidas da cozinha. Faça perguntas curtas para obter as medidas e fotos necessárias, sem presumir detalhes.

---

