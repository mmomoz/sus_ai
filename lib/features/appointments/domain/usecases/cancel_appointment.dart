import '../../../../shared/models/result.dart';
import '../repositories/appointment_repository.dart';

class CancelAppointmentParams {
  final String appointmentId;
  final String reason;
  const CancelAppointmentParams({required this.appointmentId, required this.reason});
}

class CancelAppointment extends UseCase<void, CancelAppointmentParams> {
  final AppointmentRepository _repository;
  CancelAppointment(this._repository);

  @override
  Future<AppResult<void>> call(CancelAppointmentParams params) =>
      _repository.cancelAppointment(
        appointmentId: params.appointmentId,
        reason: params.reason,
      );
}
