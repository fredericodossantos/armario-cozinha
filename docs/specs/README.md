# Especificações do apartamento 3D

Repositório `fredericodossantos/armario-cozinha`. A referência destas especificações é a versão de código `89d3786`, que abre na sala em primeira pessoa e reúne todos os cômodos na mesma cena. O projeto roda em Godot 4.7.2 com o renderizador Compatibility. O uso esperado inclui Godot no Android e a exportação web carregada pelo usuário no itch.io.

## Sessões sugeridas

| Spec | Executor sugerido | Quando abrir a sessão |
| --- | --- | --- |
| [01 — Avatar, colisão e portas](01-avatar-colisao-portas.md) | Terra | Pode começar agora. É a base para os espelhos e para testar a circulação com a decoração. |
| [02 — Espelhos com reflexo](02-espelhos.md) | Terra | Comece com a versão que contém o avatar da spec 01. |
| [03 — Modo mobiliado](03-modo-mobiliado.md) | Luna ou Terra | A decoração pode ser criada em paralelo. Integre e confira a circulação com a colisão da spec 01. |
| [04 — Paisagem exterior](04-paisagem.md) | Luna ou Terra | Pode rodar em paralelo com a spec 01. |
| [05 — Ajuda no botão ?](05-ajuda.md) | Luna | Pode preparar o painel em paralelo. Confira o texto e a posição do botão depois de integrar as specs 01 e 03. |

Para abrir uma sessão, passe o link da spec escolhida e a revisão do código em que a sessão deve trabalhar. Se duas sessões usarem a mesma revisão inicial, mantenha suas alterações em branches distintas. Integre as dependências na ordem da tabela e rode novamente os testes de navegação na versão combinada.

Cada sessão pode entregar um commit ou PR com o resumo, os testes feitos e os pontos que ainda precisam de conferência. Use medidas estimadas onde a planta ainda for provisória e preserve as medidas confirmadas da cozinha. A preparação de um novo ZIP final pode ser pedida depois da integração. O envio ao itch.io cabe ao usuário.

## Etapa futura — comandos de voz

Os interruptores físicos do apartamento usam Zigbee e já respondem à Alexa. A próxima decisão é escolher se os comandos devem atuar nas luzes da simulação, nas luzes físicas ou em ambas. Essa decisão permitirá especificar o acesso e a integração necessários. Até lá, o controle das luzes no modelo é o toque ou clique nos interruptores.
