import '../../services/gemini_service.dart';
import '../../domain/entities/ai_response_entity.dart';
import '../../../../core/exceptions/app_exception.dart';

abstract class GeminiDataSource {
  Future<SymptomAnalysisEntity> interpretSymptoms(String transcript, {String language});
  Future<EmergencyAnalysisEntity> detectEmergency(String transcript);
  Future<Map<String, dynamic>> recommendService({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices,
  });
  Future<GenUIConfigEntity> generateGenUIConfig({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  });
  Future<String> simplifyText(String medicalText);
  Future<Map<String, dynamic>> summarizeAppointment({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  });
  Future<String> explainTerm(String term);
}

class GeminiDataSourceImpl implements GeminiDataSource {
  final GeminiService _gemini;
  GeminiDataSourceImpl(this._gemini);

  @override
  Future<SymptomAnalysisEntity> interpretSymptoms(
    String transcript, {
    String language = 'es',
  }) async {
    try {
      final json = await _gemini.interpretSymptoms(transcript, language: language);
      return SymptomAnalysisEntity.fromJson(json);
    } on GeminiException {
      rethrow;
    }
  }

  @override
  Future<EmergencyAnalysisEntity> detectEmergency(String transcript) async {
    try {
      final json = await _gemini.detectEmergency(transcript);
      return EmergencyAnalysisEntity.fromJson(json);
    } on GeminiException {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> recommendService({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices = const [],
  }) =>
      _gemini.recommendMedicalService(
        symptoms: symptoms,
        municipality: municipality,
        isAdultMayor: isAdultMayor,
        availableServices: availableServices,
      );

  @override
  Future<GenUIConfigEntity> generateGenUIConfig({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  }) async {
    final json = await _gemini.detectPreferredInterface(
      age: age,
      hasVisionAccessibility: hasVisionAccessibility,
      hasHearingAccessibility: hasHearingAccessibility,
      hasWheelchairAccessibility: hasWheelchairAccessibility,
      isAdultMayor: isAdultMayor,
      voiceTranscript: voiceTranscript,
    );
    return GenUIConfigEntity.fromJson(json);
  }

  @override
  Future<String> simplifyText(String medicalText) =>
      _gemini.simplifyMedicalLanguage(medicalText);

  @override
  Future<Map<String, dynamic>> summarizeAppointment({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  }) =>
      _gemini.summarizeAppointment(
        centerName: centerName,
        service: service,
        date: date,
        time: time,
        address: address,
        patientName: patientName,
      );

  @override
  Future<String> explainTerm(String term) => _gemini.explainMedicalTerms(term);
}
