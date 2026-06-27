import '../../../../shared/models/result.dart';
import '../entities/appointment_entity.dart';
import '../repositories/appointment_repository.dart';

class RescheduleAppointmentParams {
  final String appointmentId;
  final DateTime newDate;
  final String newTime;
  const RescheduleAppointmentParams({
    required this.appointmentId,
    required this.newDate,
    required this.newTime,
  });
}

class RescheduleAppointment
    extends UseCase<AppointmentEntity, RescheduleAppointmentParams> {
  final AppointmentRepository _repository;
  RescheduleAppointment(this._repository);

  @override
  Future<AppResult<AppointmentEntity>> call(RescheduleAppointmentParams params) =>
      _repository.rescheduleAppointment(
        appointmentId: params.appointmentId,
        newDate: params.newDate,
        newTime: params.newTime,
      );
}
