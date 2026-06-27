import 'dart:async';

enum VoiceListeningState { idle, listening, processing, done, error }

class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  static const _phrases = [
    'Quiero control de presión',
    'Me duele la cabeza',
    'Necesito control de diabetes',
    'Me duele una muela',
    'Necesito una cita médica',
  ];

  final _stateController = StreamController<VoiceListeningState>.broadcast();
  Stream<VoiceListeningState> get stateStream => _stateController.stream;

  VoiceListeningState _state = VoiceListeningState.idle;
  VoiceListeningState get state => _state;

  Future<String?> startListening() async {
    _emit(VoiceListeningState.listening);
    await Future.delayed(const Duration(seconds: 2));
    _emit(VoiceListeningState.processing);
    await Future.delayed(const Duration(milliseconds: 800));
    _emit(VoiceListeningState.done);
    return _phrases.first;
  }

  Future<void> stop() async => _emit(VoiceListeningState.idle);

  void _emit(VoiceListeningState s) {
    _state = s;
    _stateController.add(s);
  }

  void dispose() => _stateController.close();
}
