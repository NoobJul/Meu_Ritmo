# Meu Ritmo

Protótipo Flutter de um assistente pessoal acessível para pessoas autistas.

## Recursos demonstrados

- agenda visual persistente com cadastro, edição, conclusão e exclusão;
- tarefa dividida em etapas e progresso;
- conclusão de etapas persistente, aviso de 100% e reinício com confirmação;
- cartões de comunicação que podem ser criados, editados e falados;
- escala de sobrecarga e plano pessoal de pausa;
- lembretes diários de atividades no Android;
- preferências persistentes de contraste, texto, voz e animações;
- menu inicial com atalhos para as quatro áreas;
- tema claro ou escuro salvo automaticamente;
- navegação previsível, alvos de toque grandes e semântica para leitores de tela;
- funcionamento sem backend; após a instalação, os dados ficam no aparelho.

## Executar no Windows

Com o Google Chrome instalado, dê dois cliques em `executar_web.bat`.

Também é possível executar pelo PowerShell, a partir desta pasta:

```powershell
.\executar_web.bat
```

O SDK Flutter local fica na pasta irmã `..\flutter-sdk`. Para validar
manualmente, use esse executável com as variáveis de cache configuradas pelo
arquivo de inicialização.

## Versão compilada

Os arquivos Web prontos estão em `build\web`. Eles devem ser servidos por um
servidor HTTP; abrir `index.html` diretamente pode não funcionar corretamente.

Os APKs de teste otimizados ficam em `releases\android`. Para a maioria dos
celulares atuais, use `MeuRitmo-arm64-v8a-release.apk`. Consulte
`INSTALAR_APK.md` antes de instalar.

## Validação realizada

- `flutter analyze`: nenhuma ocorrência encontrada;
- `flutter test`: todos os testes passaram;
- `flutter build web`: compilação concluída.

## Como usar os novos recursos

- Em **Rotina**, use `Nova atividade`; toque numa atividade para editar.
- Marque a caixa para concluir ou use a lixeira para excluir.
- No formulário da atividade, `Ativar lembrete diário` configura a notificação.
- Em **Comunicar**, toque num cartão para ouvi-lo e segure para editar.
- O botão `+` cria um novo cartão de comunicação.
- A engrenagem abre contraste, tamanho do texto, voz e redução de animações.
- Em **Configurações**, `Tela escura` alterna o tema de todo o aplicativo.

## Estrutura para evolução

Leia `ARQUITETURA.md` antes de ampliar o projeto. Os arquivos também possuem
comentários `MELHORIA FUTURA` indicando pontos adequados de extensão.

Notificações agendadas devem ser verificadas em um aparelho Android. Navegadores
controlam notificações por permissões próprias e podem limitar agendamentos.

Este continua sendo um protótipo. Não armazene informações médicas sensíveis:
as preferências locais não são um cofre criptografado.
