import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/utils/app_logger.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    await _tts.setLanguage('es-BO');
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _tts.setErrorHandler((msg) => AppLogger.e('TTS error: $msg'));
    _initialized = true;
  }

  Future<void> speak(String text) async {
    if (!_initialized) await initialize();
    await _tts.stop();
    await _tts.speak(text);
  }

  // Slower, louder speech for accessible mode
  Future<void> speakAccessible(String text) async {
    if (!_initialized) await initialize();
    await _tts.setSpeechRate(0.35);
    await _tts.setVolume(1.0);
    await _tts.stop();
    await _tts.speak(text);
    await _tts.setSpeechRate(0.45);
  }

  Future<void> stop() => _tts.stop();
  Future<void> pause() => _tts.pause();

  Future<bool> get isSpeaking async {
    final state = await _tts.isLanguageAvailable('es-BO');
    return state == true;
  }

  Future<void> setLanguage(String languageCode) async {
    final lang = switch (languageCode) {
      'ay' => 'es-BO',  // Aymara falls back to Spanish (no TTS engine available)
      'qu' => 'es-BO',  // Quechua falls back to Spanish
      _ => 'es-BO',
    };
    await _tts.setLanguage(lang);
  }
}
