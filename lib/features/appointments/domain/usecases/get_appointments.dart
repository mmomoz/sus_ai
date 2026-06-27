import '../../../../shared/models/result.dart';
import '../entities/appointment_entity.dart';
import '../repositories/appointment_repository.dart';

class GetAppointments extends UseCase<List<AppointmentEntity>, String> {
  final AppointmentRepository _repository;
  GetAppointments(this._repository);

  @override
  Future<AppResult<List<AppointmentEntity>>> call(String patientId) =>
      _repository.getAppointments(patientId);
}
