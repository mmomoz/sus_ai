import 'package:speech_to_text/speech_to_text.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _speech.initialize(
      onError: (e) => AppLogger.e('STT error: ${e.errorMsg}'),
      onStatus: (s) => AppLogger.d('STT status: $s'),
    );
    return _initialized;
  }

  Future<String?> listen({
    String locale = 'es_BO',
    Duration timeout = const Duration(seconds: 30),
    void Function(String partial)? onPartial,
  }) async {
    if (!_initialized && !await initialize()) return null;

    String? result;
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: locale,
        listenFor: timeout,
        pauseFor: const Duration(seconds: 4),
      ),
      onResult: (r) {
        if (r.hasConfidenceRating &&
            r.confidence >= AppConstants.voiceConfidenceThreshold) {
          result = r.recognizedWords;
        }
        if (onPartial != null && !r.finalResult) {
          onPartial(r.recognizedWords);
        }
      },
    );
    await _speech.stop();
    return result;
  }

  Future<void> stop() => _speech.stop();
  Future<void> cancel() => _speech.cancel();

  bool get isListening => _speech.isListening;
  bool get isAvailable => _initialized;

  Future<List<LocaleName>> get availableLocales async {
    if (!_initialized) await initialize();
    return _speech.locales();
  }
}
