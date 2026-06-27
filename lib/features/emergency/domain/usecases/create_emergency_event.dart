import '../../../../shared/models/result.dart';
import '../entities/emergency_event_entity.dart';
import '../repositories/emergency_repository.dart';

class CreateEmergencyEvent extends UseCase<EmergencyEventEntity, EmergencyEventEntity> {
  final EmergencyRepository _repository;
  CreateEmergencyEvent(this._repository);

  @override
  Future<AppResult<EmergencyEventEntity>> call(EmergencyEventEntity event) =>
      _repository.createEmergencyEvent(event);
}
