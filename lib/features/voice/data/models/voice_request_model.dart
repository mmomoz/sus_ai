import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/voice_request_entity.dart';

class VoiceRequestModel extends VoiceRequestEntity {
  const VoiceRequestModel({
    super.id,
    required super.originalTranscript,
    required super.cleanTranscript,
    super.geminiInterpretation,
    super.serviceDetected,
    super.confidence,
    super.priority,
    super.language,
    super.audioUrl,
    required super.createdAt,
  });

  factory VoiceRequestModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return VoiceRequestModel(
      id: doc.id,
      originalTranscript: d['originalTranscript'] as String? ?? '',
      cleanTranscript: d['cleanTranscript'] as String? ?? '',
      geminiInterpretation: d['geminiInterpretation'] as String?,
      serviceDetected: d['serviceDetected'] as String?,
      confidence: (d['confidence'] as num?)?.toDouble(),
      priority: d['priority'] as String?,
      language: d['language'] as String? ?? 'es',
      audioUrl: d['audioUrl'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'originalTranscript': originalTranscript,
        'cleanTranscript': cleanTranscript,
        'geminiInterpretation': geminiInterpretation,
        'serviceDetected': serviceDetected,
        'confidence': confidence,
        'priority': priority,
        'language': language,
        'audioUrl': audioUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
