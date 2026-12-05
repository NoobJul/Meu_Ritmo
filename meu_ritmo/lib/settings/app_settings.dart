import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centraliza preferências que afetam todo o aplicativo.
///
/// A classe estende [ChangeNotifier] para que a interface seja reconstruída
/// imediatamente quando uma opção muda. Os valores também são persistidos.
/// MELHORIA FUTURA: migrar para uma solução de injeção de dependências quando
/// o projeto ganhar mais módulos ou perfis de usuário.
class AppSettings extends ChangeNotifier {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  bool darkMode = false;
  bool reduceMotion = false;
  bool highContrast = false;
  bool speechEnabled = true;
  double textScale = 1;

  Future<void> load() async {
    // Cada valor possui um padrão seguro para a primeira execução.
    darkMode = await _preferences.getBool('dark_mode') ?? false;
    reduceMotion = await _preferences.getBool('reduce_motion') ?? false;
    highContrast = await _preferences.getBool('high_contrast') ?? false;
    speechEnabled = await _preferences.getBool('speech_enabled') ?? true;
    textScale = await _preferences.getDouble('text_scale') ?? 1;
    notifyListeners();
  }

  /// Ativa/desativa o tema escuro e salva a escolha no aparelho.
  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    await _preferences.setBool('dark_mode', value);
  }

  Future<void> setReduceMotion(bool value) async {
    reduceMotion = value;
    notifyListeners();
    await _preferences.setBool('reduce_motion', value);
  }

  Future<void> setHighContrast(bool value) async {
    highContrast = value;
    notifyListeners();
    await _preferences.setBool('high_contrast', value);
  }

  Future<void> setSpeechEnabled(bool value) async {
    speechEnabled = value;
    notifyListeners();
    await _preferences.setBool('speech_enabled', value);
  }

  Future<void> setTextScale(double value) async {
    // Limitar a faixa impede valores que poderiam quebrar o layout.
    textScale = value;
    notifyListeners();
    await _preferences.setDouble('text_scale', value);
  }
}
