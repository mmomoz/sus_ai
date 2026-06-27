import '../../../../shared/models/result.dart';
import '../../../centers/domain/entities/health_center_entity.dart';
import '../entities/location_entity.dart';
import '../repositories/maps_repository.dart';

class GetNearbyCentersMapsParams {
  final LocationEntity location;
  final String service;
  final double radiusMeters;

  const GetNearbyCentersMapsParams({
    required this.location,
    required this.service,
    this.radiusMeters = 5000,
  });
}

class GetNearbyCentersMaps
    extends UseCase<List<HealthCenterEntity>, GetNearbyCentersMapsParams> {
  final MapsRepository _repository;
  GetNearbyCentersMaps(this._repository);

  @override
  Future<AppResult<List<HealthCenterEntity>>> call(
          GetNearbyCentersMapsParams params) =>
      _repository.getNearbyCentersFromMaps(
        location: params.location,
        service: params.service,
        radiusMeters: params.radiusMeters,
      );
}
