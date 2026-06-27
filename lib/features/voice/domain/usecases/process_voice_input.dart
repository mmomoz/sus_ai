import '../../../../shared/models/result.dart';
import '../entities/voice_request_entity.dart';
import '../repositories/voice_repository.dart';

class ProcessVoiceInputParams {
  final String patientId;
  final String transcript;
  final String language;

  const ProcessVoiceInputParams({
    required this.patientId,
    required this.transcript,
    this.language = 'es',
  });
}

class ProcessVoiceInput extends UseCase<VoiceRequestEntity, ProcessVoiceInputParams> {
  final VoiceRepository _repository;
  ProcessVoiceInput(this._repository);

  @override
  Future<AppResult<VoiceRequestEntity>> call(ProcessVoiceInputParams params) {
    // Build a minimal request; Gemini analysis is applied by the AI agent
    final request = VoiceRequestEntity(
      originalTranscript: params.transcript,
      cleanTranscript: params.transcript.trim(),
      language: params.language,
      createdAt: DateTime.now(),
    );
    return _repository.saveVoiceRequest(
      patientId: params.patientId,
      request: request,
    );
  }
}
