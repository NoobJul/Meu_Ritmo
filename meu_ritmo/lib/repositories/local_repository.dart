import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

/// Camada responsável por esconder como os dados são gravados.
///
/// As telas usam este repositório sem conhecer SharedPreferences ou JSON.
/// MELHORIA FUTURA: substituir a implementação por SQLite/Drift sem alterar
/// as páginas e adicionar tratamento para JSON corrompido e migrações.
class LocalRepository {
  static const _routineKey = 'routine_items_v1';
  static const _cardsKey = 'communication_cards_v1';
  static const _taskStepsKey = 'task_steps_v1';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<List<RoutineItem>> loadRoutine() async {
    // Ausência da chave significa primeira execução, então usamos exemplos.
    final content = await _preferences.getString(_routineKey);
    // List.of cria uma cópia modificável; listas const não aceitam edição.
    if (content == null) return List<RoutineItem>.of(_defaultRoutine);
    return (jsonDecode(content) as List<dynamic>)
        .map((item) =>
            RoutineItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> saveRoutine(List<RoutineItem> items) => _preferences.setString(
        _routineKey,
        jsonEncode(items.map((item) => item.toJson()).toList()),
      );

  Future<List<CommunicationCardData>> loadCards() async {
    final content = await _preferences.getString(_cardsKey);
    if (content == null) {
      return List<CommunicationCardData>.of(_defaultCards);
    }
    return (jsonDecode(content) as List<dynamic>)
        .map((item) => CommunicationCardData.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  Future<void> saveCards(List<CommunicationCardData> cards) =>
      _preferences.setString(
        _cardsKey,
        jsonEncode(cards.map((card) => card.toJson()).toList()),
      );

  /// Carrega as etapas e recupera os valores padrão apenas na primeira vez.
  Future<List<TaskStep>> loadTaskSteps() async {
    final content = await _preferences.getString(_taskStepsKey);
    if (content == null) return List<TaskStep>.of(_defaultTaskSteps);
    return (jsonDecode(content) as List<dynamic>)
        .map(
            (item) => TaskStep.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> saveTaskSteps(List<TaskStep> steps) => _preferences.setString(
        _taskStepsKey,
        jsonEncode(steps.map((step) => step.toJson()).toList()),
      );

  static const _defaultRoutine = [
    RoutineItem(id: 'breakfast', title: 'Café da manhã', time: '08:00'),
    RoutineItem(id: 'study', title: 'Estudar', time: '09:00'),
    RoutineItem(id: 'lunch', title: 'Almoçar', time: '12:00'),
    RoutineItem(id: 'appointment', title: 'Consulta', time: '14:00'),
  ];

  static const _defaultCards = [
    CommunicationCardData(
        id: 'pause', text: 'Preciso de uma pausa', iconIndex: 0),
    CommunicationCardData(id: 'help', text: 'Não entendi', iconIndex: 1),
    CommunicationCardData(
        id: 'noise', text: 'Está muito barulhento', iconIndex: 2),
    CommunicationCardData(id: 'pain', text: 'Estou com dor', iconIndex: 3),
    CommunicationCardData(id: 'yes', text: 'Sim', iconIndex: 4),
    CommunicationCardData(id: 'no', text: 'Não', iconIndex: 5),
  ];

  static const _defaultTaskSteps = [
    TaskStep(
        id: 'documents', title: 'Separar documento e cartão', completed: true),
    TaskStep(id: 'headphones', title: 'Colocar os fones na mochila'),
    TaskStep(id: 'address', title: 'Conferir o endereço'),
    TaskStep(id: 'leave', title: 'Sair às 13:20'),
  ];
}
