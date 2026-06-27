import 'package:equatable/equatable.dart';

class SymptomAnalysisEntity extends Equatable {
  final String serviceDetected;
  final String priority;
  final double confidence;
  final bool isEmergency;
  final String reasoning;
  final String? suggestedQuestion;
  final List<String> keywords;

  const SymptomAnalysisEntity({
    required this.serviceDetected,
    required this.priority,
    required this.confidence,
    required this.isEmergency,
    required this.reasoning,
    this.suggestedQuestion,
    this.keywords = const [],
  });

  factory SymptomAnalysisEntity.fromJson(Map<String, dynamic> json) =>
      SymptomAnalysisEntity(
        serviceDetected: json['serviceDetected'] as String? ?? 'Medicina General',
        priority: json['priority'] as String? ?? 'medium',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.5,
        isEmergency: json['isEmergency'] as bool? ?? false,
        reasoning: json['reasoning'] as String? ?? '',
        suggestedQuestion: json['suggestedQuestion'] as String?,
        keywords: List<String>.from(json['keywords'] ?? []),
      );

  @override
  List<Object?> get props => [serviceDetected, priority, confidence, isEmergency];
}

class EmergencyAnalysisEntity extends Equatable {
  final bool isEmergency;
  final String riskLevel;
  final String? immediateAction;
  final String? recommendedHospital;
  final String? calmerMessage;

  const EmergencyAnalysisEntity({
    required this.isEmergency,
    required this.riskLevel,
    this.immediateAction,
    this.recommendedHospital,
    this.calmerMessage,
  });

  factory EmergencyAnalysisEntity.fromJson(Map<String, dynamic> json) =>
      EmergencyAnalysisEntity(
        isEmergency: json['isEmergency'] as bool? ?? false,
        riskLevel: json['riskLevel'] as String? ?? 'low',
        immediateAction: json['immediateAction'] as String?,
        recommendedHospital: json['recommendedHospital'] as String?,
        calmerMessage: json['calmerMessage'] as String?,
      );

  @override
  List<Object?> get props => [isEmergency, riskLevel];
}

class GenUIConfigEntity extends Equatable {
  final String interfaceMode;
  final double textScale;
  final bool enableVoice;
  final bool enableHighContrast;
  final String primaryButtonSize;
  final bool animationsReduced;
  final bool speakOnLoad;
  final String? speakOnLoadText;

  const GenUIConfigEntity({
    required this.interfaceMode,
    required this.textScale,
    required this.enableVoice,
    required this.enableHighContrast,
    required this.primaryButtonSize,
    required this.animationsReduced,
    required this.speakOnLoad,
    this.speakOnLoadText,
  });

  bool get isAccessibleMode => interfaceMode == 'accessible';

  factory GenUIConfigEntity.fromJson(Map<String, dynamic> json) =>
      GenUIConfigEntity(
        interfaceMode: json['interfaceMode'] as String? ?? 'general',
        textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
        enableVoice: json['enableVoice'] as bool? ?? false,
        enableHighContrast: json['enableHighContrast'] as bool? ?? false,
        primaryButtonSize: json['primaryButtonSize'] as String? ?? 'standard',
        animationsReduced: json['animationsReduced'] as bool? ?? false,
        speakOnLoad: json['speakOnLoad'] as bool? ?? false,
        speakOnLoadText: json['speakOnLoadText'] as String?,
      );

  factory GenUIConfigEntity.defaults() => const GenUIConfigEntity(
        interfaceMode: 'general',
        textScale: 1.0,
        enableVoice: false,
        enableHighContrast: false,
        primaryButtonSize: 'standard',
        animationsReduced: false,
        speakOnLoad: false,
      );

  @override
  List<Object?> get props => [interfaceMode, textScale, enableVoice];
}
