import '../../../../shared/models/result.dart';
import '../entities/appointment_entity.dart';

abstract class AppointmentRepository {
  Future<AppResult<AppointmentEntity>> createAppointment(AppointmentEntity appointment);
  Future<AppResult<List<AppointmentEntity>>> getAppointments(String patientId);
  Future<AppResult<AppointmentEntity>> getAppointment(String appointmentId);
  Future<AppResult<void>> cancelAppointment({required String appointmentId, required String reason});
  Future<AppResult<AppointmentEntity>> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  });
  Stream<List<AppointmentEntity>> watchPatientAppointments(String patientId);
  Future<AppResult<List<String>>> getAvailableTimeSlots({
    required String healthCenterId,
    required String serviceId,
    required DateTime date,
  });
}
