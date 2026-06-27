import '../../../core/utils/app_logger.dart';
import '../domain/entities/ai_response_entity.dart';
import '../domain/usecases/detect_emergency_ai.dart';
import '../domain/usecases/generate_genui.dart';
import '../domain/usecases/interpret_symptoms.dart';
import '../domain/usecases/recommend_service.dart';

/// OrchestratorAgent: entry point for all AI interactions.
/// Receives the user's request, decides which agents to invoke,
/// and returns a unified AgentResponse.
///
/// Architecture ready for Google ADK / Vertex AI Agent Engine.
/// TODO: when migrating to ADK, replace direct usecase calls with
/// agent tool registrations via AgentTool.fromFunction().
class OrchestratorAgent {
  final InterpretSymptoms _triageUseCase;
  final DetectEmergencyAI _emergencyUseCase;
  final RecommendService _recommendUseCase;
  final GenerateGenUI _genUIUseCase;

  OrchestratorAgent({
    required InterpretSymptoms triageUseCase,
    required DetectEmergencyAI emergencyUseCase,
    required RecommendService recommendUseCase,
    required GenerateGenUI genUIUseCase,
  })  : _triageUseCase = triageUseCase,
        _emergencyUseCase = emergencyUseCase,
        _recommendUseCase = recommendUseCase,
        _genUIUseCase = genUIUseCase;

  /// Called by AccessibilityAgent to adapt the UI after triage.
  Future<GenUIConfigEntity?> computeGenUI(GenerateGenUIParams params) async {
    final result = await _genUIUseCase.call(params);
    return result.fold((_) => null, (config) => config);
  }

  /// Main orchestration pipeline:
  /// 1. Fast emergency check (keyword-based)
  /// 2. If emergency detected → activate EmergencyAgent
  /// 3. Otherwise → TriageAgent → AppointmentAgent
  Future<AgentResponse> process(AgentRequest request) async {
    AppLogger.agent('Orchestrator', 'Processing: "${request.transcript.substring(0, request.transcript.length.clamp(0, 60))}..."');

    // Step 1: Emergency detection (always first)
    final emergencyResult = await _emergencyUseCase.call(request.transcript);
    final emergency = emergencyResult.fold((_) => null, (e) => e);

    if (emergency?.isEmergency == true) {
      AppLogger.agent('Orchestrator', 'EMERGENCY detected → routing to EmergencyAgent');
      return AgentResponse(
        type: AgentResponseType.emergency,
        emergency: emergency,
        transcript: request.transcript,
      );
    }

    // Step 2: Symptom triage
    final triageResult = await _triageUseCase.call(
      InterpretSymptomsParams(
        transcript: request.transcript,
        language: request.language,
      ),
    );
    final triage = triageResult.fold((_) => null, (t) => t);

    if (triage?.priority == 'emergency') {
      AppLogger.agent('Orchestrator', 'High-priority triage → escalating to EmergencyAgent');
      return AgentResponse(
        type: AgentResponseType.emergency,
        triage: triage,
        transcript: request.transcript,
      );
    }

    // Step 3: Service recommendation
    final recommendResult = await _recommendUseCase.call(
      RecommendServiceParams(
        symptoms: request.transcript,
        municipality: request.municipality ?? 'La Paz',
        isAdultMayor: request.isAdultMayor,
        availableServices: request.availableServices,
      ),
    );
    final recommendation = recommendResult.fold((_) => null, (r) => r);

    AppLogger.agent('Orchestrator', 'Routing to AppointmentAgent with service: ${triage?.serviceDetected}');

    return AgentResponse(
      type: AgentResponseType.appointment,
      triage: triage,
      recommendation: recommendation,
      transcript: request.transcript,
    );
  }
}

enum AgentResponseType { emergency, appointment, information, accessibility }

class AgentRequest {
  final String transcript;
  final String language;
  final String? municipality;
  final bool isAdultMayor;
  final List<String> availableServices;
  final Map<String, dynamic> userProfile;

  const AgentRequest({
    required this.transcript,
    this.language = 'es',
    this.municipality,
    this.isAdultMayor = false,
    this.availableServices = const [],
    this.userProfile = const {},
  });
}

class AgentResponse {
  final AgentResponseType type;
  final SymptomAnalysisEntity? triage;
  final EmergencyAnalysisEntity? emergency;
  final Map<String, dynamic>? recommendation;
  final String transcript;

  const AgentResponse({
    required this.type,
    this.triage,
    this.emergency,
    this.recommendation,
    required this.transcript,
  });

  bool get isEmergency => type == AgentResponseType.emergency;
}
