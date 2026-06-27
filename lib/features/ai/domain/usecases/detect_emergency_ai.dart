import '../../../../shared/models/result.dart';
import '../entities/ai_response_entity.dart';
import '../repositories/ai_repository.dart';

class DetectEmergencyAI extends UseCase<EmergencyAnalysisEntity, String> {
  final AiRepository _repository;
  DetectEmergencyAI(this._repository);

  @override
  Future<AppResult<EmergencyAnalysisEntity>> call(String transcript) =>
      _repository.detectEmergency(transcript);
}
