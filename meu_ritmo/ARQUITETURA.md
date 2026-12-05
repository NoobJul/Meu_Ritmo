# Arquitetura do Meu Ritmo

Este protótipo foi organizado para que cada parte tenha uma responsabilidade
clara. Os comentários `MELHORIA FUTURA` no código indicam caminhos de evolução.

## Fluxo atual

1. `main.dart` inicializa preferências e serviços e monta as telas.
2. `models/` define o formato dos dados sem depender da interface.
3. `repositories/` lê e grava os dados locais.
4. `services/` integra voz e notificações.
5. `settings/` guarda preferências globais e avisa a interface sobre mudanças.

## Como adicionar uma funcionalidade

1. Modele os dados em `models/`, se necessário.
2. Coloque persistência em `repositories/`, não diretamente na tela.
3. Coloque integrações externas em `services/`.
4. Crie a página em um arquivo próprio quando ela crescer.
5. Adicione teste para o comportamento antes de alterar outra área.

## Próximas refatorações recomendadas

- mover cada página ainda presente em `main.dart` para `lib/pages/`;
- substituir SharedPreferences por Drift/SQLite para dados estruturados;
- criar interfaces para repositórios e serviços, facilitando testes;
- adicionar tratamento de erros e uma tela de recuperação de dados;
- permitir cancelar e editar lembretes já agendados;
- testar navegação com TalkBack e diferentes escalas de texto;
- criar testes unitários para serialização, persistência e configurações;
- transformar o protótipo de uma única tarefa em uma lista de tarefas editáveis;
- nunca salvar dados médicos sensíveis sem criptografia e consentimento.
