import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../core/config/env_config.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/security/security_service.dart';
import '../../../core/utils/app_logger.dart';
import '../prompts/accessible_summary_prompt.dart';
import '../prompts/appointment_summary_prompt.dart';
import '../prompts/emergency_prompt.dart';
import '../prompts/genui_prompt.dart';
import '../prompts/medical_terms_prompt.dart';
import '../prompts/service_recommendation_prompt.dart';
import '../prompts/symptoms_prompt.dart';

class GeminiService {
  final Dio _dio;

  GeminiService(this._dio);

  // ── Core generation ────────────────────────────────────────────────────────

  Future<String> _generate(String prompt, {double temperature = 0.2}) async {
    try {
      final model = EnvConfig.geminiModel;
      final response = await _dio.post(
        '/models/$model:generateContent',
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': temperature,
            'maxOutputTokens': 1024,
            'topP': 0.8,
          },
          'safetySettings': [
            {'category': 'HARM_CATEGORY_MEDICAL', 'threshold': 'BLOCK_NONE'},
            {'category': 'HARM_CATEGORY_DANGEROUS_CONTENT', 'threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
          ],
        },
      );

      final text = response.data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      if (text == null) throw const GeminiException(message: 'Respuesta vacía de Gemini');
      AppLogger.gemini('Response received: ${text.toString().substring(0, text.toString().length.clamp(0, 80))}...');
      return text as String;
    } on DioException catch (e) {
      final msg = e.response?.data?['error']?['message'] ?? e.message ?? 'Error de red';
      throw GeminiException(message: msg, code: e.response?.statusCode?.toString(), originalError: e);
    }
  }

  Future<Map<String, dynamic>> _generateJson(String prompt) async {
    final raw = await _generate(prompt);
    final cleaned = raw
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    try {
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw GeminiException(
        message: 'Respuesta de Gemini no es JSON válido',
        originalError: e,
      );
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> interpretSymptoms(
    String transcript, {
    String language = 'es',
  }) async {
    final safe = SecurityService.sanitizeInput(transcript);
    AppLogger.gemini('interpretSymptoms: "${safe.substring(0, safe.length.clamp(0, 50))}..."');
    final prompt = SymptomsPrompt.build(safe, language: language);
    return _generateJson(prompt);
  }

  Future<Map<String, dynamic>> detectEmergency(String transcript) async {
    final safe = SecurityService.sanitizeInput(transcript);
    AppLogger.gemini('detectEmergency');
    final prompt = EmergencyPrompt.build(safe);
    return _generateJson(prompt);
  }

  Future<Map<String, dynamic>> recommendMedicalService({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices = const [],
  }) async {
    AppLogger.gemini('recommendMedicalService: $municipality');
    final prompt = ServiceRecommendationPrompt.build(
      symptoms: SecurityService.sanitizeInput(symptoms),
      municipality: municipality,
      isAdultMayor: isAdultMayor,
      availableServices: availableServices,
    );
    return _generateJson(prompt);
  }

  Future<String> simplifyMedicalLanguage(String medicalText) async {
    final prompt = AccessibleSummaryPrompt.build(
      SecurityService.sanitizeInput(medicalText),
    );
    return _generate(prompt, temperature: 0.3);
  }

  Future<String> generateAccessibleSummary(String text) =>
      simplifyMedicalLanguage(text);

  Future<Map<String, dynamic>> detectPreferredInterface({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  }) async {
    AppLogger.gemini('detectPreferredInterface age=$age');
    final prompt = GenUIPrompt.build(
      age: age,
      hasVisionAccessibility: hasVisionAccessibility,
      hasHearingAccessibility: hasHearingAccessibility,
      hasWheelchairAccessibility: hasWheelchairAccessibility,
      isAdultMayor: isAdultMayor,
      voiceTranscript: voiceTranscript,
    );
    return _generateJson(prompt);
  }

  Future<Map<String, dynamic>> generateGenUIConfiguration({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
  }) =>
      detectPreferredInterface(
        age: age,
        hasVisionAccessibility: hasVisionAccessibility,
        hasHearingAccessibility: hasHearingAccessibility,
        hasWheelchairAccessibility: hasWheelchairAccessibility,
        isAdultMayor: isAdultMayor,
      );

  Future<Map<String, dynamic>> summarizeAppointment({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  }) async {
    AppLogger.gemini('summarizeAppointment');
    final prompt = AppointmentSummaryPrompt.build(
      centerName: centerName,
      service: service,
      date: date,
      time: time,
      address: address,
      patientName: patientName,
    );
    return _generateJson(prompt);
  }

  Future<String> explainMedicalTerms(String term) async {
    final prompt = MedicalTermsPrompt.build(
      SecurityService.sanitizeInput(term),
    );
    return _generate(prompt, temperature: 0.3);
  }
}
