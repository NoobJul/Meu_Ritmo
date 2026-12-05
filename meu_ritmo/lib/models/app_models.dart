/// Modelo imutável de uma atividade da rotina.
/// MELHORIA FUTURA: trocar `time` por um tipo próprio que também represente
/// dias da semana, recorrência e fuso horário.
class RoutineItem {
  const RoutineItem({
    required this.id,
    required this.title,
    required this.time,
    this.completed = false,
  });

  final String id;
  final String title;
  final String time;
  final bool completed;

  RoutineItem copyWith({String? title, String? time, bool? completed}) {
    return RoutineItem(
      id: id,
      title: title ?? this.title,
      time: time ?? this.time,
      completed: completed ?? this.completed,
    );
  }

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'time': time,
        'completed': completed,
      };

  factory RoutineItem.fromJson(Map<String, dynamic> json) => RoutineItem(
        id: json['id'] as String,
        title: json['title'] as String,
        time: json['time'] as String,
        completed: json['completed'] as bool? ?? false,
      );
}

/// Dados de um cartão de comunicação. Guardamos o índice do ícone em vez de
/// `IconData` para que o JSON continue simples e independente da interface.
class CommunicationCardData {
  const CommunicationCardData({
    required this.id,
    required this.text,
    required this.iconIndex,
  });

  final String id;
  final String text;
  final int iconIndex;

  Map<String, Object> toJson() => {
        'id': id,
        'text': text,
        'iconIndex': iconIndex,
      };

  factory CommunicationCardData.fromJson(Map<String, dynamic> json) =>
      CommunicationCardData(
        id: json['id'] as String,
        text: json['text'] as String,
        iconIndex: json['iconIndex'] as int? ?? 0,
      );
}

/// Uma etapa pequena de uma tarefa maior.
///
/// O identificador é estável para que marcar uma etapa não dependa do texto.
/// MELHORIA FUTURA: adicionar ordem, observações e vínculo com uma atividade.
class TaskStep {
  const TaskStep({
    required this.id,
    required this.title,
    this.completed = false,
  });

  final String id;
  final String title;
  final bool completed;

  TaskStep copyWith({String? title, bool? completed}) => TaskStep(
        id: id,
        title: title ?? this.title,
        completed: completed ?? this.completed,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'completed': completed,
      };

  factory TaskStep.fromJson(Map<String, dynamic> json) => TaskStep(
        id: json['id'] as String,
        title: json['title'] as String,
        completed: json['completed'] as bool? ?? false,
      );
}
