# LIMIAR no Roblox

O fluxo gera a experiência descrita no [guia](README.md). A atualização pelo GitHub permite jogar no celular sem instalar o Studio.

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

- `build.py` monta o projeto do Rojo e inclui os scripts de LIMIAR.
- `cosmos/Entrada.client.lua` exibe a abertura pelo ReplicatedFirst.
- `cosmos/Flight.client.lua` gerencia os controles, a câmera e as transições.
- `cosmos/HUD.lua` contém o menu, o atlas, o laboratório e as ações de toque.
- `cosmos/Expedition.server.lua` controla as permissões, a persistência e a progressão.
- `src/Orbit.lua` e `src/Stardust.lua` fornecem os efeitos de projeção. Os demais arquivos do protótipo não entram no mapa.
- `publish.py` atualiza exclusivamente o destino configurado e aguarda a confirmação do Roblox.
- `test_publish.py` valida a estrutura XML gerada pelo Rojo, o cabeçalho binário e simula as respostas da API. Confere os scripts incluídos no projeto. O teste de desempenho deve ser feito no aplicativo do Roblox.
- `.github/workflows/roblox.yml` valida o envio de alterações e permite a execução manual com opções de rascunho e publicação.
- `.github/workflows/save-test.yml` modifica apenas a versão não publicada quando o arquivo de solicitação `.roblox/save-request.txt` é alterado. Não altera a audiência ou versão publicada.
- `.github/workflows/publish-approved.yml` atualiza a versão jogável apenas quando a solicitação `.roblox/publish-request.txt` é alterada. Faça isso somente com aprovação explícita da publicação e depois de confirmar o mapa de teste. Não altera a audiência.

[Documentação oficial do Roblox](https://create.roblox.com/docs/cloud/guides/usage-place-publishing)
