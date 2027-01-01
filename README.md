# LIMIAR · V10 · Além das Nuvens

[Jogar no Roblox](https://www.roblox.com/games/10786556639) · [Versão anterior](https://github.com/vntz65101-bot/Roblox-Dev/tree/arquivo/limiar-r9)

Você ouve sua própria voz num sinal enviado amanhã. Investigue a queda da Íbis, construa a nave no Vale das Antenas e escolha o destino das memórias do Arquivo.

## Como ver as novidades

- Para acompanhar a subida, abra **ADM → Decolagem / Terra** enquanto estiver na Terra. A Íbis começa na plataforma. Ela atravessa bancos de nuvens, ganha velocidade horizontal e segue por inércia. Abra **••• → Modo cinema** para esconder os instrumentos do jogo. Arraste para olhar, faça pinça para aproximar e toque uma vez para voltar.
- Em **ADM → Reentrada / Terra** a Íbis começa a cerca de 599 km de altitude, caindo na direção da superfície. Deixe a nave seguir para testar o pouso ou puxe o manche durante a descida para arremeter. No solo, caminhe até a porta traseira. Ela abre por proximidade.
- Em **ADM → Europa / Vista de Júpiter**, saia da cabine para ver Júpiter sobre o gelo e os gêiseres. Em **Pelágia**, procure as raias sobre o mar.
- **Cabine** mostra as leituras de motor, temperatura, alvo e distância na ponte. O ponto âmbar indica a direção da marca. O controle de toque da câmera continua ativo.
- O som muda conforme o ambiente. Em órbita, o motor fica abafado e há intervalos sem música. A aproximação do pulsar ativa o receptor quando o feixe varre a nave.

## Primeiro voo

- Abra um servidor novo. Comece pela nave caída, colete cristais, construa o reator e o estaleiro, vença a defesa e monte a Íbis. No módulo, use **Decolar**. A subida começa na plataforma. A inserção orbital assistida leva 75 segundos. O manche assume o voo a qualquer momento.
- Arraste fora do analógico para olhar. Mover a câmera sem acelerar preserva a velocidade. Empurre o analógico para avançar na direção da mira. Puxe para aplicar ré. Mova para os lados para usar os propulsores laterais. Solte para seguir por inércia. Use **Frear** para reduzir a velocidade.
- Com dois dedos, afaste ou aproxime para zoom externo, gire para rolar, ou deslize os dois juntos na vertical para subir e descer. No teclado use WASD, espaço e Ctrl esquerdo. F dispara, Q esquiva, M abre o atlas. O menu **•••** permite ocultar os instrumentos e estabilizar uma órbita próxima.
- **Cabine** abre a vista interna. **GPS** abre o atlas. Selecione o astro e use **Marcar no GPS**. Toque no radar inferior para centralizar a câmera no alvo. Arrastar libera o olhar. O ponto dourado é o destino e o anel é a direção da velocidade. As distâncias entre astros usam unidades fictícias (u). A altura junto ao solo usa quilômetros de simulação.
- Avance diretamente contra um astro com solo. Os propulsores de aproximação entram nos últimos 4,3% do raio. A descida leva 48 segundos. Puxe o manche para arremeter antes do toque. Cada corpo tem uma zona de pouso de 1.920 × 1.920 studs. A manobra termina ali, mesmo vindo de outro lado. A viagem até o solo usa troca de escala sob uma camada de nuvens ou poeira.
- **ÍRIS** é opcional. Escolha uma viagem assistida pelo GPS ou selecione uma marca e ative ÍRIS. Os trajetos guiados duram de 3 a 20 minutos. O manche cancela a rota na posição atual. Para sair da Via Láctea manualmente, mantenha um rumo de escape com empuxo. Olhe para trás ao passar pelo halo. Não há parede nem comando de retorno na borda.
- Em **Sagittarius A***, entrar pelo atalho do ADM inicia uma trajetória de queda. Estabilizar ou aplicar empuxo altera essa trajetória. Registre três leituras na faixa de 3,1 a 4,9 Rs. Dentro de 3 Rs a assistência fica limitada. Cruzar 1 Rs inicia uma representação fictícia do interior. Use **••• → Resgate** quando quiser retomar a campanha no último solo. O resgate também serve para uma nave avariada.
- No pulsar **Coroa**, acompanhe os cones de radiação e registre três passagens pela janela de recepção. A rotação visível e o cálculo da sonda compartilham o mesmo eixo. A emissão visível, as cores e o ritmo são adaptações.
- Na estação, centralize o interceptor para disparar. A mira confirma o alinhamento. Manobras laterais e esquiva no aviso evitam dano. Em terra saia dos círculos e elimine a escolta dos chefes.

## ADM

Apenas o dono da experiência ou do grupo. Ative o laboratório e use **Decolagem / Terra**, **Pulsar / Coroa**, **Sair da Via Láctea / Borda**, **Batalha orbital / Selene**, **Buraco negro / Sagittarius A*** ou o atlas. O multiplicador de tempo do laboratório alterna ×1, ×4 e ×16. O teste usa uma cópia temporária. A campanha usa Limiar_v1 e recupera a última rota assistida salva ou o último pouso. O vetor de voo manual não é persistido.

## Simulação e visual

Há 3 galáxias, 29 sistemas, 177 destinos e 120 zonas de pouso. As posições relativas dos sistemas são fixas e as escalas de distância e tempo são comprimidas. Grande parte do catálogo é ficcional. As estrelas de fundo são decorativas. Os campos mais próximos usam integração de Verlet, empuxo, arrasto e um potencial aproximado para os buracos negros. O motor de longo alcance é fictício. O servidor mantém coordenadas em precisão dupla. A câmera usa projeção local.

As fotosferas usam um mapa procedural projetado, com iluminação artística. A Terra usa contornos públicos do [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/). A camada opaca oculta estrelas atrás do planeta. A camada de gradientes é construída em 22 quadros. Se o aparelho e as permissões do Roblox permitirem, uma imagem de 416 × 416 pixels é aplicada por cima usando EditableImage. O mapa noturno, as nuvens e a luminescência da atmosfera são procedurais. As superfícies de voo não são uma cópia em escala do terreno explorável. A trilha e os efeitos usam áudio já referenciado do Roblox e dependem das permissões do serviço.

A foto [Earth at night, da ESA](https://www.esa.int/media/earth-at-night-en-170166) inspirou os aglomerados de luz sob as nuvens e a faixa de luminescência. O contraste entre os lados do disco de acreção é uma aproximação artística. As referências visuais incluem [a descida do Stargaze](https://www.youtube.com/watch?v=0-s3yLdoc6Y), [imagens de voo dos propulsores](https://www.youtube.com/watch?v=mnIo4zuw7bo) e material da NASA sobre [pulsares](https://science.nasa.gov/mission/hubble/science/science-behind-the-discoveries/hubble-pulsars/), [buracos negros](https://science.nasa.gov/universe/black-holes/anatomy/) e [órbitas](https://science.nasa.gov/solar-system/orbits-and-keplers-laws/).

## Validação

Execute `texlua tests/campaign.lua`, `texlua tests/flight.lua`, `texlua tests/interface.lua`, `texlua tests/orbit.lua`, `python3 install_rojo.py`, `python3 build.py` e `python3 -m unittest -v test_publish.py`. Os testes em Lua usam serviços e entradas simulados. O desempenho, áudio, enquadramento e toque físico ainda precisam de verificação no Roblox. O fluxo de publicação fica restrito ao mapa de teste autorizado. Veja [configuração](CONFIGURACAO.md).
