import '../../../../shared/models/result.dart';
import '../entities/health_center_entity.dart';
import '../repositories/centers_repository.dart';

class GetNearbyCentersParams {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final String? serviceFilter;

  const GetNearbyCentersParams({
    required this.latitude,
    required this.longitude,
    this.radiusKm = 5.0,
    this.serviceFilter,
  });
}

class GetNearbyCenters extends UseCase<List<HealthCenterEntity>, GetNearbyCentersParams> {
  final CentersRepository _repository;
  GetNearbyCenters(this._repository);

  @override
  Future<AppResult<List<HealthCenterEntity>>> call(GetNearbyCentersParams params) =>
      _repository.getNearbyCenters(
        latitude: params.latitude,
        longitude: params.longitude,
        radiusKm: params.radiusKm,
        serviceFilter: params.serviceFilter,
      );
}
