import '../../../../shared/models/result.dart';
import '../entities/ai_response_entity.dart';

abstract class AiRepository {
  Future<AppResult<SymptomAnalysisEntity>> interpretSymptoms(
    String transcript, {
    String language,
  });

  Future<AppResult<EmergencyAnalysisEntity>> detectEmergency(String transcript);

  Future<AppResult<Map<String, dynamic>>> recommendService({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices,
  });

  Future<AppResult<GenUIConfigEntity>> generateGenUIConfig({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  });

  Future<AppResult<String>> simplifyText(String medicalText);

  Future<AppResult<Map<String, dynamic>>> summarizeAppointment({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  });

  Future<AppResult<String>> explainTerm(String term);
}
