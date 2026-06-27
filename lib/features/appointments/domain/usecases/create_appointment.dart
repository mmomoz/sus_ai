import '../../../../shared/models/result.dart';
import '../entities/appointment_entity.dart';
import '../repositories/appointment_repository.dart';

class CreateAppointment extends UseCase<AppointmentEntity, AppointmentEntity> {
  final AppointmentRepository _repository;
  CreateAppointment(this._repository);

  @override
  Future<AppResult<AppointmentEntity>> call(AppointmentEntity appointment) =>
      _repository.createAppointment(appointment);
}
