import 'package:equatable/equatable.dart';

class CaregiverEntity extends Equatable {
  final String? id;
  final String patientId;
  final String name;
  final String phone;
  final String relationship;
  final bool canReceiveNotifications;
  final bool canViewAppointments;
  final String preferredLanguage;
  final String? email;
  final DateTime? linkedAt;

  const CaregiverEntity({
    this.id,
    required this.patientId,
    required this.name,
    required this.phone,
    required this.relationship,
    this.canReceiveNotifications = true,
    this.canViewAppointments = true,
    this.preferredLanguage = 'es',
    this.email,
    this.linkedAt,
  });

  @override
  List<Object?> get props => [id, patientId, phone];
}
