import '../../../../shared/models/result.dart';
import '../entities/ai_response_entity.dart';
import '../repositories/ai_repository.dart';

class GenerateGenUIParams {
  final int age;
  final bool hasVisionAccessibility;
  final bool hasHearingAccessibility;
  final bool hasWheelchairAccessibility;
  final bool isAdultMayor;
  final String? voiceTranscript;

  const GenerateGenUIParams({
    required this.age,
    this.hasVisionAccessibility = false,
    this.hasHearingAccessibility = false,
    this.hasWheelchairAccessibility = false,
    this.isAdultMayor = false,
    this.voiceTranscript,
  });
}

class GenerateGenUI extends UseCase<GenUIConfigEntity, GenerateGenUIParams> {
  final AiRepository _repository;
  GenerateGenUI(this._repository);

  @override
  Future<AppResult<GenUIConfigEntity>> call(GenerateGenUIParams params) =>
      _repository.generateGenUIConfig(
        age: params.age,
        hasVisionAccessibility: params.hasVisionAccessibility,
        hasHearingAccessibility: params.hasHearingAccessibility,
        hasWheelchairAccessibility: params.hasWheelchairAccessibility,
        isAdultMayor: params.isAdultMayor,
        voiceTranscript: params.voiceTranscript,
      );
}
