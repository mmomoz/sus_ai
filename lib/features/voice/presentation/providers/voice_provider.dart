import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../services/speech_service.dart';
import '../../services/tts_service.dart';

final speechServiceProvider = Provider<SpeechService>((ref) => sl<SpeechService>());
final ttsServiceProvider = Provider<TtsService>((ref) => sl<TtsService>());

final voiceStateProvider =
    StateNotifierProvider.autoDispose<VoiceStateNotifier, VoiceState>(
  (ref) => VoiceStateNotifier(
    ref.read(speechServiceProvider),
    ref.read(ttsServiceProvider),
  ),
);

class VoiceState {
  final bool isListening;
  final bool isSpeaking;
  final String? partialTranscript;
  final String? finalTranscript;
  final String? error;

  const VoiceState({
    this.isListening = false,
    this.isSpeaking = false,
    this.partialTranscript,
    this.finalTranscript,
    this.error,
  });

  VoiceState copyWith({
    bool? isListening,
    bool? isSpeaking,
    String? partialTranscript,
    String? finalTranscript,
    String? error,
  }) =>
      VoiceState(
        isListening: isListening ?? this.isListening,
        isSpeaking: isSpeaking ?? this.isSpeaking,
        partialTranscript: partialTranscript ?? this.partialTranscript,
        finalTranscript: finalTranscript ?? this.finalTranscript,
        error: error,
      );
}

class VoiceStateNotifier extends StateNotifier<VoiceState> {
  final SpeechService _speech;
  final TtsService _tts;

  VoiceStateNotifier(this._speech, this._tts) : super(const VoiceState());

  Future<String?> listen({String locale = 'es_BO'}) async {
    state = state.copyWith(isListening: true, partialTranscript: null, finalTranscript: null);
    final result = await _speech.listen(
      locale: locale,
      onPartial: (p) => state = state.copyWith(partialTranscript: p),
    );
    state = state.copyWith(isListening: false, finalTranscript: result);
    return result;
  }

  Future<void> speak(String text, {bool accessible = false}) async {
    state = state.copyWith(isSpeaking: true);
    if (accessible) {
      await _tts.speakAccessible(text);
    } else {
      await _tts.speak(text);
    }
    state = state.copyWith(isSpeaking: false);
  }

  Future<void> stopListening() async {
    await _speech.stop();
    state = state.copyWith(isListening: false);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    state = state.copyWith(isSpeaking: false);
  }
}
