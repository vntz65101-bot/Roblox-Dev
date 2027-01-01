# Roblox Dev

O mapa de teste tem uma base quadriculada branca e um botão **FARMAR AURA**. Cada jogador controla a própria sequência de 19 segundos. O avatar que aparece durante a cena é uma cópia local. Toque em **Pular** para voltar ao mapa. No teclado, use Q. No controle, use Y.

A cena usa os efeitos e as texturas integradas do Roblox. A câmera e a iluminação voltam ao estado anterior ao concluir, pular ou renascer. A atualização do mapa pelo GitHub dispensa o Studio no celular.

## Configuração única

1. Use um jogo privado de teste seu, nunca um jogo que tenha conteúdo importante.
2. Abra https://create.roblox.com/dashboard/credentials e crie uma chave com acesso restrito ao jogo de teste.
3. Para salvar uma revisão sem publicar, habilite `universe-places:write`. Para atualizar a versão jogável do mapa privado, habilite `universe:publish` se a conta tiver permissão.
4. No GitHub, vá em Settings > Secrets and variables > Actions > Secrets > New repository secret. Salve a chave como `ROBLOX_API_KEY`. Não ponha o valor em código, commit, print, comentário ou chat.
5. Em Variables, crie a variável de repositório `ROBLOX_PLACE_ID` com o número do Place ID do teste.

## Teste

Na aba Actions, selecione **Roblox - mapa de teste** e Run workflow. Escolha:

- `validar` (padrão): gera o XML e executa testes automatizados, sem enviar para Roblox.
- `save`: salva revisão não publicada. Não altera a versão jogável.
- `publish`: atualiza a versão jogável do Place ID configurado, sem alterar a audiência do jogo.

O modo publish substitui o mapa alvo pela cena gerada. Confirme o ID e que o jogo permanece privado antes de executar. Siga os requisitos de publicação do Roblox. A ação usa apenas os minutos incluídos no seu plano quando há saldo disponível; não configure cobrança adicional.

## Arquivos

- `install_rojo.py`: instala a versão fixada do Rojo e valida seu checksum.
- `build.py` gera o piso, o ponto de início e a estrutura de scripts com Rojo.
- `src/Eclipse.client.lua` controla o botão, o som, a câmera e a restauração.
- `src/Aura.lua` monta o avatar local, a pose e os arcos de energia.
- `src/Orbit.lua` descreve as curvas da galáxia e do buraco negro.
- `src/Stardust.lua` distribui as estrelas e controla a rotação e a inclinação dos braços.
- `texlua tests/orbit.lua` verifica a projeção e as transições da cena em uma simulação local.
- `src/Theatre.lua` desenha as curvas, o céu, as rochas e as fissuras.
- `src/Glass.lua` divide o céu em fragmentos de vidro.
- `src/ReturnToGrid.server.lua` traz de volta quem sai da base.
- `publish.py`: envia apenas o mapa gerado ao endpoint oficial e confirma a revisão.
- `test_publish.py`: valida a estrutura XML gerada pelo Rojo, o cabeçalho binário e simula as respostas da API. Confere também se o mapa inclui todos os scripts e os blocos do piso. O teste de desempenho deve ser feito no aplicativo do Roblox.
- `.github/workflows/roblox.yml`: validação em push e execução manual com opções de rascunho e publicação.
- `.github/workflows/save-test.yml`: modifica apenas a versão não publicada quando o arquivo de solicitação `.roblox/save-request.txt` é alterado. Não altera a audiência ou versão publicada.
- `.github/workflows/publish-approved.yml`: atualiza a versão jogável apenas quando a solicitação `.roblox/publish-request.txt` é alterada. Faça isso somente com aprovação explícita da publicação e depois de confirmar o mapa de teste. Não altera a audiência.

Documentação oficial: https://create.roblox.com/docs/cloud/guides/usage-place-publishing
