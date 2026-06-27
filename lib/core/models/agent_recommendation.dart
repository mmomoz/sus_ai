import 'appointment.dart';
import 'health_center.dart';

class AgentRecommendation {
  final String service;
  final String reason;
  final HealthCenter center;
  final String date;
  final String time;
  final bool isEmergency;

  const AgentRecommendation({
    required this.service,
    required this.reason,
    required this.center,
    required this.date,
    required this.time,
    this.isEmergency = false,
  });

  Appointment toAppointment(String patientName) {
    return Appointment(
      code: 'SUS-${DateTime.now().millisecondsSinceEpoch % 1000000}',
      service: service,
      reason: reason,
      date: date,
      time: time,
      centerName: center.name,
      centerPhone: center.phone,
      status: AppointmentStatus.confirmed,
      patientName: patientName,
    );
  }
}
