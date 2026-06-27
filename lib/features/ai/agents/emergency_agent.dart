import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';
import '../domain/usecases/detect_emergency_ai.dart';

/// EmergencyAgent: detects life-threatening situations and produces
/// a calm, actionable response. Never diagnoses — only routes to 168
/// or the nearest emergency center.
class EmergencyAgent {
  final DetectEmergencyAI _detectEmergency;

  EmergencyAgent(this._detectEmergency);

  Future<EmergencyAgentResult> evaluate(String transcript) async {
    AppLogger.agent('Emergency', 'Evaluating transcript for emergency signals');

    final result = await _detectEmergency.call(transcript);

    return result.fold(
      (failure) {
        AppLogger.e('EmergencyAgent failed', failure.message);
        // On AI failure, default to safe: recommend calling 168
        return EmergencyAgentResult(
          isEmergency: false,
          riskLevel: 'unknown',
          immediateAction: 'Si siente que es una emergencia, llame al ${AppConstants.emergencyNumber}',
          calmerMessage: 'Por favor comuníquese con el centro de salud más cercano.',
        );
      },
      (analysis) {
        AppLogger.agent(
          'Emergency',
          'isEmergency=${analysis.isEmergency} risk=${analysis.riskLevel}',
        );
        return EmergencyAgentResult(
          isEmergency: analysis.isEmergency,
          riskLevel: analysis.riskLevel,
          immediateAction: analysis.immediateAction ??
              'Llame al ${AppConstants.emergencyNumber}',
          recommendedHospital: analysis.recommendedHospital,
          calmerMessage: analysis.calmerMessage ??
              'Estamos aquí para ayudarle. Por favor mantenga la calma.',
        );
      },
    );
  }

  /// Generates a WhatsApp-ready emergency message for the caregiver.
  String buildCaregiverMessage({
    required String patientName,
    required String symptoms,
    String? location,
  }) =>
      '🚨 ALERTA SUS Bolivia\n'
      'El/La paciente $patientName necesita atención médica urgente.\n'
      'Síntomas: $symptoms\n'
      '${location != null ? "Ubicación: $location\n" : ""}'
      'Emergencias Bolivia: ${AppConstants.emergencyNumber}';
}

class EmergencyAgentResult {
  final bool isEmergency;
  final String riskLevel;
  final String immediateAction;
  final String? recommendedHospital;
  final String calmerMessage;

  const EmergencyAgentResult({
    required this.isEmergency,
    required this.riskLevel,
    required this.immediateAction,
    this.recommendedHospital,
    required this.calmerMessage,
  });
}
