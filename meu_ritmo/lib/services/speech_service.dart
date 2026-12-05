import 'package:flutter_tts/flutter_tts.dart';

/// Encapsula o mecanismo de texto para voz.
/// MELHORIA FUTURA: expor escolha de voz, velocidade e botão de interrupção.
class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> speak(String text) async {
    // A configuração é tardia para não atrasar a abertura do aplicativo.
    if (!_configured) {
      await _tts.setLanguage('pt-BR');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1);
      await _tts.setVolume(1);
      _configured = true;
    }
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
