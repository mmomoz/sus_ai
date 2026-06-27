import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/appointment.dart';
import '../../domain/entities/appointment_entity.dart';

class AppointmentModel extends AppointmentEntity {
  const AppointmentModel({
    required super.appointmentId,
    required super.patientId,
    required super.healthCenterId,
    required super.serviceId,
    super.doctorId,
    required super.date,
    required super.time,
    required super.status,
    required super.priority,
    super.symptomSummary,
    super.generatedByAI,
    super.qrCode,
    super.patientName,
    super.centerName,
    super.serviceName,
    super.centerPhone,
    super.address,
    required super.createdAt,
    required super.updatedAt,
  });

  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AppointmentModel(
      appointmentId: doc.id,
      patientId: d['patientId'] as String? ?? '',
      healthCenterId: d['healthCenterId'] as String? ?? '',
      serviceId: d['serviceId'] as String? ?? '',
      doctorId: d['doctorId'] as String?,
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      time: d['time'] as String? ?? '',
      status: _parseStatus(d['status'] as String?),
      priority: d['priority'] as String? ?? 'medium',
      symptomSummary: d['symptomSummary'] as String?,
      generatedByAI: d['generatedByAI'] as bool? ?? false,
      qrCode: d['qrCode'] as String?,
      patientName: d['patientName'] as String?,
      centerName: d['centerName'] as String?,
      serviceName: d['serviceName'] as String?,
      centerPhone: d['centerPhone'] as String?,
      address: d['address'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'patientId': patientId,
        'healthCenterId': healthCenterId,
        'serviceId': serviceId,
        'doctorId': doctorId,
        'date': Timestamp.fromDate(date),
        'time': time,
        'status': status.name,
        'priority': priority,
        'symptomSummary': symptomSummary,
        'generatedByAI': generatedByAI,
        'qrCode': qrCode,
        'patientName': patientName,
        'centerName': centerName,
        'serviceName': serviceName,
        'centerPhone': centerPhone,
        'address': address,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  Appointment toAppointment() {
    final fmt = DateFormat("EEEE d 'de' MMMM", 'es');
    return Appointment(
      id: appointmentId,
      code: 'SUS-${appointmentId.substring(0, 8).toUpperCase()}',
      patientName: patientName ?? '',
      patientCi: patientId,
      service: serviceName ?? serviceId,
      reason: symptomSummary ?? '',
      date: fmt.format(date),
      time: time,
      centerName: centerName ?? healthCenterId,
      centerPhone: centerPhone ?? '',
      address: address ?? '',
      status: _toCoreStatus(status),
    );
  }

  static AppointmentStatus _toCoreStatus(AppointmentStatusEntity s) =>
      switch (s) {
        AppointmentStatusEntity.confirmed => AppointmentStatus.confirmed,
        AppointmentStatusEntity.cancelled => AppointmentStatus.cancelled,
        AppointmentStatusEntity.rescheduled => AppointmentStatus.rescheduled,
        _ => AppointmentStatus.pending,
      };

  static AppointmentStatusEntity _parseStatus(String? s) => switch (s) {
        'confirmed' => AppointmentStatusEntity.confirmed,
        'cancelled' => AppointmentStatusEntity.cancelled,
        'rescheduled' => AppointmentStatusEntity.rescheduled,
        'completed' => AppointmentStatusEntity.completed,
        _ => AppointmentStatusEntity.pending,
      };
}
