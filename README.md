# LIMIAR

Uma expedição original para Roblox. Você ouve uma gravação de amanhã com a sua própria voz. Comece no Vale das Antenas, investigue a queda da Íbis e escolha o destino das memórias do Arquivo.

## Entrar pelo celular

1. Abra o [mapa de teste](https://www.roblox.com/games/10786556639) em um servidor novo. A abertura animada acompanha a conexão, a leitura do perfil e o carregamento da superfície.
2. Escolha **Explorador**, **Veterano** ou **Abismo**. A dificuldade altera dano, consumo de ar e sequências do decodificador. Verifique se a linha de salvamento está ativa.
3. Siga a marca dourada até os destroços e recupere o diário. Colete cristais. Em **Base**, monte o reator, depois o estaleiro e a nave conforme cumprir as missões. A estrutura surge à sua frente.
4. Segure **Pulso** perto dos drones e saia dos círculos vermelhos. Se o chefe chamar reforços, destrua a escolta primeiro.
5. Volte ao módulo de pouso. Depois de decolar, abra **Atlas** e toque na missão destacada ou escolha outra rota disponível. Na viagem, atravesse os anéis para coletar células.
6. Em órbita, arraste para olhar em volta e faça pinça para aproximar. O manche dá empuxo na direção da câmera e para os lados. Solte para seguir por inércia. **Mirar** acompanha o astro e **Livre** solta a câmera. **Frear** reduz a velocidade e **Estabilizar** tenta circularizar a órbita usando propulsores. Se começar a cair, use empuxo para se afastar. Para ler Sagittarius A*, procure a faixa de 3,1 a 4,9 Rs.
7. **Pousar** inicia uma descida assistida, cancelável pelo manche. Para pousar manualmente, aproxime-se a menos de 0,12 R/s junto à superfície. Atravessar o horizonte ou colidir em alta velocidade custa uma nave.
8. **Cabine** muda a visão. Espere 5 s sem tocar para ocultar os instrumentos durante o voo tranquilo. Toque para reexibir. Há períodos longos de silêncio entre as entradas da trilha.
9. **Diário** permite marcar recursos, caixas-pretas e o local de pouso. **•••** abre o guia e a volta ao menu. Ao entrar novamente, o perfil recupera a rota em andamento no último salvamento ou o último pouso. A trajetória local em órbita não é salva.

## Piloto automático ÍRIS

Em órbita, abra o Atlas, escolha o destino e toque em **ÍRIS / Piloto automático**. Você também pode tocar em **Piloto** durante a viagem. ÍRIS centraliza a trajetória, passa pelos anéis e prepara a chegada. Em destinos com solo ela pousa. Nos demais, busca uma órbita de observação. A decolagem termina em órbita para você escolher a rota. Coletas, batalhas e decisões continuam manuais. Mover o manche ou tocar novamente em Piloto interrompe a assistência. Uma trajetória rápida demais perto do horizonte pode impedir a recuperação.

Na câmera externa, afaste a vista com uma pinça até a nave virar um ponto. A escala visual da nave é independente dos raios físicos. O jogo preserva a direção do movimento mesmo quando você olha para trás.

## Duração das rotas

A decolagem leva 75 s. O cruzeiro do Atlas usa tempos fictícios, com deslocamento lateral pilotável e navegação assistida entre setores.

| Percurso | Duração |
| --- | --- |
| Terra e Lua | 3 min |
| Outros destinos no sistema | 6 min |
| Entre sistemas | 10 min |
| Entre galáxias | 20 min |

Apenas o ADM permite saltar para destinos ou alternar entre ×1, ×4 e ×16 ao testar uma viagem completa.

## Laboratório do criador

**ADM** abre uma cópia temporária do perfil. O servidor valida o UserId do proprietário da experiência ou do dono do grupo. Escolha gravidade, dificuldade, equipamentos, corrida rápida, invulnerabilidade, viagem direta, supernova, buraco negro ou chefe. Testes em solo usam uma zona separada. O dano comum pode ser desligado. Atravessar o horizonte ainda resulta na perda da nave.

**Sair do ADM** restaura a campanha. A opção de reiniciar afeta apenas a simulação. O progresso normal usa o DataStore Limiar_v1. Se a conexão com o armazenamento falhar no início, o menu avisa que a partida será temporária.

## Modelo do universo

O atlas tem 3 galáxias, 25 sistemas, 169 destinos, 119 regiões de pouso e 3 buracos negros. As regiões usam sementes e famílias de biomas, construções e objetivos reutilizáveis. Os sistemas combinam objetos reais e fictícios. Cada pouso abre uma zona de 1920 por 1920 studs com limite de resgate. As rotas interestelares e intergalácticas são transições pilotáveis com duração comprimida.

A gravidade de superfície usa proporções em relação à Terra e força por personagem. O voo local integra posição e velocidade em três eixos com velocity Verlet em um campo central. Sem empuxo e fora da atmosfera há conservação aproximada de energia e momento angular. O arrasto varia com a densidade e o quadrado da velocidade. As distâncias de renderização são comprimidas para preservar a proporção aparente dos astros. Perto dos buracos negros, o potencial de Paczyński–Wiita aproxima a órbita estável mínima. A distorção de luz é artística. Escala, temperaturas, tempo, pulsares e supernovas foram adaptados ao jogo. A perda de uma nave gera uma réplica para continuar a missão.

Referências incluem [inércia](https://science.nasa.gov/learn/basics-of-space-flight/chapter3-2/), [arrasto](https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/drag-equation/), [órbitas](https://science.nasa.gov/solar-system/orbits-and-keplers-laws/), [estrutura dos buracos negros](https://science.nasa.gov/universe/black-holes/anatomy/) e [estrelas](https://science.nasa.gov/universe/stars/). A trilha e os efeitos referenciam IDs do Creator Store no módulo Music e dependem da disponibilidade no Roblox.

## Testes e versão

Execute `texlua tests/campaign.lua`, `texlua tests/interface.lua` e `texlua tests/orbit.lua` na raiz. Esses testes usam serviços simulados e não medem desempenho gráfico ou áudio no aparelho. O build com Rojo e os testes Python verificam a estrutura e o conteúdo da experiência empacotada antes do envio. Veja [configuração](CONFIGURACAO.md).

O protótipo anterior está preservado em [arquivo/farmar-aura-r6](https://github.com/vntz65101-bot/Roblox-Dev/tree/arquivo/farmar-aura-r6).

A versão anterior da campanha está preservada em [arquivo/limiar-r7](https://github.com/vntz65101-bot/Roblox-Dev/tree/arquivo/limiar-r7).
