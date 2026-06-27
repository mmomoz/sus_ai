import '../../../core/utils/app_logger.dart';
import '../domain/entities/ai_response_entity.dart';
import '../domain/usecases/generate_genui.dart';

/// AccessibilityAgent: adapts the UI configuration to the user's
/// physical and cognitive profile using Gemini GenUI.
class AccessibilityAgent {
  final GenerateGenUI _generateGenUI;

  AccessibilityAgent(this._generateGenUI);

  Future<GenUIConfigEntity> adaptInterface({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    String? voiceTranscript,
  }) async {
    AppLogger.agent('Accessibility', 'Adapting UI for age=$age');

    final isAdultMayor = age >= 60;
    final result = await _generateGenUI.call(
      GenerateGenUIParams(
        age: age,
        hasVisionAccessibility: hasVisionAccessibility,
        hasHearingAccessibility: hasHearingAccessibility,
        hasWheelchairAccessibility: hasWheelchairAccessibility,
        isAdultMayor: isAdultMayor,
        voiceTranscript: voiceTranscript,
      ),
    );

    return result.fold(
      (_) {
        AppLogger.w('AccessibilityAgent failed, using defaults');
        return isAdultMayor
            ? const GenUIConfigEntity(
                interfaceMode: 'accessible',
                textScale: 1.5,
                enableVoice: true,
                enableHighContrast: false,
                primaryButtonSize: 'large',
                animationsReduced: true,
                speakOnLoad: true,
                speakOnLoadText: 'Bienvenido. Toque el botón para comenzar.',
              )
            : GenUIConfigEntity.defaults();
      },
      (config) {
        AppLogger.agent('Accessibility', 'Mode: ${config.interfaceMode} scale: ${config.textScale}');
        return config;
      },
    );
  }
}
