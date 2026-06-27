import '../../../../shared/models/result.dart';
import '../entities/health_center_entity.dart';
import '../repositories/centers_repository.dart';

class SearchCentersParams {
  final String? query;
  final String? municipality;
  final String? service;
  final bool? emergencyOnly;

  const SearchCentersParams({
    this.query,
    this.municipality,
    this.service,
    this.emergencyOnly,
  });
}

class SearchCenters extends UseCase<List<HealthCenterEntity>, SearchCentersParams> {
  final CentersRepository _repository;
  SearchCenters(this._repository);

  @override
  Future<AppResult<List<HealthCenterEntity>>> call(SearchCentersParams params) =>
      _repository.searchCenters(
        query: params.query,
        municipality: params.municipality,
        service: params.service,
        emergencyOnly: params.emergencyOnly,
      );
}
