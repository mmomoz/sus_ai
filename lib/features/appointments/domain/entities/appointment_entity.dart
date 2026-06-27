import 'package:equatable/equatable.dart';

enum AppointmentStatusEntity {
  pending,
  confirmed,
  cancelled,
  rescheduled,
  completed,
}

class AppointmentEntity extends Equatable {
  final String appointmentId;
  final String patientId;
  final String healthCenterId;
  final String serviceId;
  final String? doctorId;
  final DateTime date;
  final String time;
  final AppointmentStatusEntity status;
  final String priority;
  final String? symptomSummary;
  final bool generatedByAI;
  final String? qrCode;
  final String? patientName;
  final String? centerName;
  final String? serviceName;
  final String? centerPhone;
  final String? address;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppointmentEntity({
    required this.appointmentId,
    required this.patientId,
    required this.healthCenterId,
    required this.serviceId,
    this.doctorId,
    required this.date,
    required this.time,
    required this.status,
    required this.priority,
    this.symptomSummary,
    this.generatedByAI = false,
    this.qrCode,
    this.patientName,
    this.centerName,
    this.serviceName,
    this.centerPhone,
    this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isUpcoming =>
      status == AppointmentStatusEntity.confirmed ||
      status == AppointmentStatusEntity.pending;

  bool get canCancel =>
      status == AppointmentStatusEntity.confirmed ||
      status == AppointmentStatusEntity.pending;

  bool get canReschedule =>
      status == AppointmentStatusEntity.confirmed ||
      status == AppointmentStatusEntity.pending;

  @override
  List<Object?> get props => [appointmentId, patientId, status, date];
}
