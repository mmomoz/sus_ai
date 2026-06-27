import '../../../../shared/models/result.dart';
import '../entities/voice_request_entity.dart';

abstract class VoiceRepository {
  Future<AppResult<VoiceRequestEntity>> saveVoiceRequest({
    required String patientId,
    required VoiceRequestEntity request,
  });

  Future<AppResult<List<VoiceRequestEntity>>> getVoiceHistory(String patientId);
}
