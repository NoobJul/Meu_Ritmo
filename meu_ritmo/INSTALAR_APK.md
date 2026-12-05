# Instalação do APK de teste

## Qual arquivo escolher

- `MeuRitmo-arm64-v8a-release.apk`: maioria dos celulares Android atuais.
- `MeuRitmo-armeabi-v7a-release.apk`: aparelhos Android antigos de 32 bits.
- `MeuRitmo-x86_64-release.apk`: emuladores; normalmente não serve em celular.

## Instalar

1. Copie o APK adequado para o celular.
2. Abra o arquivo no gerenciador de arquivos.
3. Se o Android solicitar, permita instalação desta fonte somente para o
   aplicativo usado para abrir o arquivo.
4. Toque em **Instalar**.
5. Depois do teste, você pode revogar essa permissão nas configurações.

O APK está assinado com chave de desenvolvimento e serve somente para testes.
Uma publicação na Play Store exige chave de produção privada e configuração
própria de assinatura.

## Testar a correção das tarefas

1. Abra **Tarefas** pelo menu inicial.
2. Marque todas as etapas.
3. Confirme a mensagem de conclusão e a barra em 100%.
4. Vá para outra tela e volte: as etapas devem continuar marcadas.
5. Feche e abra o aplicativo: as marcações devem continuar salvas.
6. Toque no ícone de reinício e confirme: todas devem ficar desmarcadas.
