# Armário da Cozinha

Projeto inicial em Godot 4.7.2 para montar e inspecionar armários dentro de uma cozinha 3D. Ele segue a ideia do ASTRO Gêmeo: medidas explícitas, geometria parametrizada e interação visível no ambiente.

## Abrir

Abra `project.godot` no Godot 4.7.2 e execute a cena principal.

## Protótipo atual

- Ambiente 3D de demonstração com piso e duas paredes.
- Módulos baixos e aéreos definidos em `dados/cozinha.json`.
- Arrastar para orbitar a câmera; roda do mouse para aproximar/afastar.
- No celular, arrastar com um dedo gira a vista.
- Selecione um módulo no painel e use **Abrir/fechar portas** para ver a folga das portas.

**As dimensões atuais são apenas placeholders de demonstração. Não representam a cozinha real nem devem ser usadas para fabricar móveis.**

## Próximas informações para o projeto real

Precisaremos medir largura, profundidade e altura da cozinha; posição de portas e janelas; rodapés; tomadas; água/esgoto; fogão, pia e geladeira; e as dimensões desejadas dos armários.

## Publicação e segredos

Se depois publicarmos uma versão web no Cloudflare Pages, o repositório novo precisará de seus próprios segredos `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID`. Eles não são copiados do repositório ASTRO Gêmeo. Configure os valores no gerenciador de segredos; não os grave neste repositório nem envie pelo chat.
