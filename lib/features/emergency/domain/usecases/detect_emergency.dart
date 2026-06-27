import '../../../../shared/models/result.dart';
import '../repositories/emergency_repository.dart';

// This usecase wraps the keyword-based pre-check before sending to Gemini.
// Gemini's detection is in features/ai/domain/usecases/detect_emergency_ai.dart.
class DetectEmergencyParams {
  final List<String> keywords;
  const DetectEmergencyParams(this.keywords);
}

class DetectEmergency extends UseCase<bool, DetectEmergencyParams> {
  // ignore: unused_field — kept for future integration with EmergencyRepository
  final EmergencyRepository _repository;
  DetectEmergency(this._repository);

  static const _emergencyKeywords = [
    'no respira', 'no responde', 'desmayo', 'desmayó', 'convulsión',
    'convulsiones', 'sangra', 'sangrado', 'hemorragia', 'paro',
    'infarto', 'accidente cerebrovascular', 'ictus', 'derrame',
    'inconsciente', 'no puedo respirar', 'se ahoga', 'quemadura grave',
    'fractura', 'envenenamiento', 'sobredosis', 'intoxicación',
  ];

  @override
  Future<AppResult<bool>> call(DetectEmergencyParams params) async {
    final lower = params.keywords.map((k) => k.toLowerCase()).join(' ');
    final isEmergency = _emergencyKeywords.any((kw) => lower.contains(kw));
    return success(isEmergency);
  }
}
