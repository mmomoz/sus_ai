import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';
import '../domain/entities/ai_response_entity.dart';
import '../domain/usecases/interpret_symptoms.dart';

/// TriageAgent: interprets free-text symptoms via Gemini and returns
/// a classified priority and recommended service. Never diagnoses.
///
/// TODO (ADK migration): register interpretSymptoms as an AgentTool
/// and connect to Vertex AI Agent Engine for multi-turn conversations.
class TriageAgent {
  final InterpretSymptoms _interpretSymptoms;

  TriageAgent(this._interpretSymptoms);

  Future<TriageResult> analyze({
    required String transcript,
    String language = 'es',
  }) async {
    AppLogger.agent('Triage', 'Analyzing: "${transcript.substring(0, transcript.length.clamp(0, 60))}..."');

    final result = await _interpretSymptoms.call(
      InterpretSymptomsParams(transcript: transcript, language: language),
    );

    return result.fold(
      (failure) {
        AppLogger.e('TriageAgent failed', failure.message);
        return TriageResult.fallback(transcript);
      },
      (analysis) {
        AppLogger.agent('Triage', 'Service: ${analysis.serviceDetected} | Priority: ${analysis.priority}');
        return TriageResult(
          analysis: analysis,
          shouldEscalateToEmergency:
              analysis.isEmergency ||
              analysis.priority == AppConstants.priorityEmergency,
        );
      },
    );
  }
}

class TriageResult {
  final SymptomAnalysisEntity analysis;
  final bool shouldEscalateToEmergency;

  const TriageResult({
    required this.analysis,
    required this.shouldEscalateToEmergency,
  });

  factory TriageResult.fallback(String transcript) => TriageResult(
        analysis: SymptomAnalysisEntity(
          serviceDetected: 'Medicina General',
          priority: AppConstants.priorityMedium,
          confidence: 0.0,
          isEmergency: false,
          reasoning: 'No se pudo interpretar la solicitud',
          keywords: [],
        ),
        shouldEscalateToEmergency: false,
      );
}
