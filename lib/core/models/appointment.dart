enum AppointmentStatus { confirmed, pending, cancelled, rescheduled }

class Appointment {
  final String id;
  final String code;
  final String patientName;
  final String patientCi;
  final String service;
  final String reason;
  final String date;
  final String time;
  final String centerName;
  final String centerPhone;
  final String address;
  final AppointmentStatus status;

  const Appointment({
    this.id = '',
    required this.code,
    required this.patientName,
    this.patientCi = '',
    required this.service,
    this.reason = '',
    required this.date,
    required this.time,
    required this.centerName,
    required this.centerPhone,
    this.address = '',
    required this.status,
  });

  Appointment copyWith({
    String? id,
    String? code,
    String? patientName,
    String? patientCi,
    String? service,
    String? reason,
    String? date,
    String? time,
    String? centerName,
    String? centerPhone,
    String? address,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id ?? this.id,
      code: code ?? this.code,
      patientName: patientName ?? this.patientName,
      patientCi: patientCi ?? this.patientCi,
      service: service ?? this.service,
      reason: reason ?? this.reason,
      date: date ?? this.date,
      time: time ?? this.time,
      centerName: centerName ?? this.centerName,
      centerPhone: centerPhone ?? this.centerPhone,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }
}
