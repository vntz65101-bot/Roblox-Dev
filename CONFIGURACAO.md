# Roblox Dev

Integração experimental para gerar um mapa Roblox XML e testar a API oficial de publicação de lugares sem Studio no iPhone.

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

- `build.py`: gera a cena experimental com plataformas, spawn e luz controlada por um script.
- `publish.py`: envia apenas o mapa gerado ao endpoint oficial e confirma a revisão.
- `test_publish.py`: valida a estrutura XML e simula as respostas da API. Esses testes não comprovam que o Roblox aceita o mapa ou executa o script.
- `.github/workflows/roblox.yml`: execução manual, com opção de validação sem acesso à API.

Documentação oficial: https://create.roblox.com/docs/cloud/guides/usage-place-publishing
