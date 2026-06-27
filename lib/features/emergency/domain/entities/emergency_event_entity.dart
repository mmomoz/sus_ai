import 'package:equatable/equatable.dart';

enum RiskLevel { low, medium, high, critical }

class EmergencyEventEntity extends Equatable {
  final String? id;
  final String patientId;
  final List<String> symptoms;
  final RiskLevel riskLevel;
  final String recommendedAction;
  final String? hospitalSuggested;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;
  final bool calledEmergency;
  final String? geminiAnalysis;

  const EmergencyEventEntity({
    this.id,
    required this.patientId,
    required this.symptoms,
    required this.riskLevel,
    required this.recommendedAction,
    this.hospitalSuggested,
    this.latitude,
    this.longitude,
    required this.timestamp,
    this.calledEmergency = false,
    this.geminiAnalysis,
  });

  bool get isCritical => riskLevel == RiskLevel.critical;
  bool get hasLocation => latitude != null && longitude != null;

  @override
  List<Object?> get props => [id, patientId, timestamp, riskLevel];
}
