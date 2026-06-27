import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/emergency_event_entity.dart';

class EmergencyEventModel extends EmergencyEventEntity {
  const EmergencyEventModel({
    super.id,
    required super.patientId,
    required super.symptoms,
    required super.riskLevel,
    required super.recommendedAction,
    super.hospitalSuggested,
    super.latitude,
    super.longitude,
    required super.timestamp,
    super.calledEmergency,
    super.geminiAnalysis,
  });

  factory EmergencyEventModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return EmergencyEventModel(
      id: doc.id,
      patientId: d['patientId'] as String? ?? '',
      symptoms: List<String>.from(d['symptoms'] ?? []),
      riskLevel: _parseRisk(d['riskLevel'] as String?),
      recommendedAction: d['recommendedAction'] as String? ?? '',
      hospitalSuggested: d['hospitalSuggested'] as String?,
      latitude: (d['latitude'] as num?)?.toDouble(),
      longitude: (d['longitude'] as num?)?.toDouble(),
      timestamp: (d['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      calledEmergency: d['calledEmergency'] as bool? ?? false,
      geminiAnalysis: d['geminiAnalysis'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'patientId': patientId,
        'symptoms': symptoms,
        'riskLevel': riskLevel.name,
        'recommendedAction': recommendedAction,
        'hospitalSuggested': hospitalSuggested,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': FieldValue.serverTimestamp(),
        'calledEmergency': calledEmergency,
        'geminiAnalysis': geminiAnalysis,
      };

  static RiskLevel _parseRisk(String? s) => switch (s) {
        'medium' => RiskLevel.medium,
        'high' => RiskLevel.high,
        'critical' => RiskLevel.critical,
        _ => RiskLevel.low,
      };
}
