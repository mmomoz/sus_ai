import '../../../../shared/models/result.dart';
import '../entities/location_entity.dart';
import '../../../centers/domain/entities/health_center_entity.dart';

abstract class MapsRepository {
  Future<AppResult<LocationEntity>> getCurrentLocation();
  Future<AppResult<LocationEntity>> reverseGeocode(double lat, double lng);
  Future<AppResult<RouteEntity>> calculateRoute({
    required LocationEntity origin,
    required LocationEntity destination,
  });
  Future<AppResult<List<HealthCenterEntity>>> getNearbyCentersFromMaps({
    required LocationEntity location,
    required String service,
    double radiusMeters,
  });
}
