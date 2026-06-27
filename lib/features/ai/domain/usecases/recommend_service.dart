import '../../../../shared/models/result.dart';
import '../repositories/ai_repository.dart';

class RecommendServiceParams {
  final String symptoms;
  final String municipality;
  final bool isAdultMayor;
  final List<String> availableServices;

  const RecommendServiceParams({
    required this.symptoms,
    required this.municipality,
    this.isAdultMayor = false,
    this.availableServices = const [],
  });
}

class RecommendService extends UseCase<Map<String, dynamic>, RecommendServiceParams> {
  final AiRepository _repository;
  RecommendService(this._repository);

  @override
  Future<AppResult<Map<String, dynamic>>> call(RecommendServiceParams params) =>
      _repository.recommendService(
        symptoms: params.symptoms,
        municipality: params.municipality,
        isAdultMayor: params.isAdultMayor,
        availableServices: params.availableServices,
      );
}
