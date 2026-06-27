import 'package:equatable/equatable.dart';

class VoiceRequestEntity extends Equatable {
  final String? id;
  final String originalTranscript;
  final String cleanTranscript;
  final String? geminiInterpretation;
  final String? serviceDetected;
  final double? confidence;
  final String? priority;
  final String language;
  final String? audioUrl;
  final DateTime createdAt;

  const VoiceRequestEntity({
    this.id,
    required this.originalTranscript,
    required this.cleanTranscript,
    this.geminiInterpretation,
    this.serviceDetected,
    this.confidence,
    this.priority,
    this.language = 'es',
    this.audioUrl,
    required this.createdAt,
  });

  bool get isEmergency => priority == 'emergency';
  bool get hasServiceDetected => serviceDetected != null;
  bool get isHighConfidence => (confidence ?? 0) >= 0.7;

  @override
  List<Object?> get props => [id, originalTranscript, createdAt];
}
