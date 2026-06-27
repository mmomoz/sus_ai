import '../../../../shared/models/result.dart';
import '../entities/emergency_event_entity.dart';

abstract class EmergencyRepository {
  Future<AppResult<EmergencyEventEntity>> createEmergencyEvent(EmergencyEventEntity event);
  Future<AppResult<List<EmergencyEventEntity>>> getEmergencyHistory(String patientId);
}
