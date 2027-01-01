# LIMIAR

Uma expedição original para Roblox. Você ouve uma gravação de amanhã com a sua própria voz. Comece no Vale das Antenas, investigue a queda da Íbis e escolha o destino das memórias do Arquivo.

## Entrar pelo celular

1. Abra o [mapa de teste](https://www.roblox.com/games/10786556639) em um servidor novo. A abertura animada acompanha a conexão, a leitura do perfil e o carregamento da superfície.
2. Escolha **Explorador**, **Veterano** ou **Abismo**. A dificuldade altera dano, consumo de ar e sequências do decodificador. Verifique se a linha de salvamento está ativa.
3. Siga a marca dourada até os destroços e recupere o diário. Colete cristais. Em **Base**, monte o reator, depois o estaleiro e a nave conforme cumprir as missões. A estrutura surge à sua frente.
4. Segure **Pulso** perto dos drones e saia dos círculos vermelhos. Se o chefe chamar reforços, destrua a escolta primeiro.
5. Volte ao módulo de pouso. Depois de decolar, abra **Atlas** e toque na missão destacada ou escolha outra rota disponível. Na viagem, atravesse os anéis para coletar células.
6. Em órbita, **Aproximar** acelera na direção do astro. Soltar o botão mantém a inércia. Toque em **Estabilizar** ao entrar na faixa da sonda. As setas laterais alteram a velocidade tangencial. Em Sagittarius A*, procure a faixa entre 3,1 e 4,9 Rs. Abaixo de 3 Rs o estabilizador fica indisponível.
7. **Diário** permite marcar recursos, caixas-pretas e o local de pouso. **•••** abre o guia, o resgate e a volta ao menu. Continue do último pouso registrado. A campanha tem 15 capítulos, três opções de desfecho e exploração livre após a história.

## Laboratório do criador

**ADM** abre uma cópia temporária do perfil. O servidor valida o UserId do proprietário da experiência ou do dono do grupo. Escolha gravidade, dificuldade, equipamentos, corrida rápida, invulnerabilidade, viagem direta, supernova, buraco negro ou chefe. Testes em solo usam uma zona separada. O dano comum pode ser desligado. Atravessar o horizonte ainda resulta na perda da nave.

**Sair do ADM** restaura a campanha. A opção de reiniciar afeta apenas a simulação. O progresso normal usa o DataStore Limiar_v1. Se a conexão com o armazenamento falhar no início, o menu avisa que a partida será temporária.

## Modelo do universo

O atlas tem 3 galáxias, 25 sistemas, 169 destinos, 119 regiões de pouso e 3 buracos negros. As regiões usam sementes e famílias de biomas, construções e objetivos reutilizáveis. Os sistemas combinam objetos reais e fictícios. Cada pouso abre uma zona de 1920 por 1920 studs com limite de resgate. As rotas interestelares e intergalácticas são transições pilotáveis com duração comprimida.

A gravidade de superfície usa proporções em relação à Terra e força por personagem. O simulador de órbitas conserva momento angular sem empuxo num campo central simplificado. Perto dos buracos negros, o potencial de Paczyński–Wiita aproxima a órbita estável mínima. A distorção de luz é artística. Escala, temperaturas, tempo, pulsares e supernovas foram adaptados ao jogo. A perda de uma nave gera uma réplica para continuar a missão.

Leituras usadas no projeto incluem [órbitas](https://science.nasa.gov/solar-system/orbits-and-keplers-laws/), [estrutura dos buracos negros](https://science.nasa.gov/universe/black-holes/anatomy/) e [estrelas](https://science.nasa.gov/universe/stars/). A trilha e os efeitos referenciam IDs do Creator Store no módulo Music e dependem da disponibilidade no Roblox.

## Testes e versão

Execute `texlua tests/campaign.lua`, `texlua tests/interface.lua` e `texlua tests/orbit.lua` na raiz. Esses testes usam serviços simulados e não medem desempenho gráfico ou áudio no aparelho. O build com Rojo e os testes Python verificam a estrutura e o conteúdo da experiência empacotada antes do envio. Veja [configuração](CONFIGURACAO.md).

O protótipo anterior está preservado em [arquivo/farmar-aura-r6](https://github.com/vntz65101-bot/Roblox-Dev/tree/arquivo/farmar-aura-r6).
