import '../../../../shared/models/result.dart';
import '../entities/ai_response_entity.dart';
import '../repositories/ai_repository.dart';

class InterpretSymptomsParams {
  final String transcript;
  final String language;
  const InterpretSymptomsParams({required this.transcript, this.language = 'es'});
}

class InterpretSymptoms extends UseCase<SymptomAnalysisEntity, InterpretSymptomsParams> {
  final AiRepository _repository;
  InterpretSymptoms(this._repository);

  @override
  Future<AppResult<SymptomAnalysisEntity>> call(InterpretSymptomsParams params) =>
      _repository.interpretSymptoms(params.transcript, language: params.language);
}
