import '../../../../shared/models/result.dart';
import '../entities/health_center_entity.dart';

abstract class CentersRepository {
  Future<AppResult<List<HealthCenterEntity>>> getNearbyCenters({
    required double latitude,
    required double longitude,
    double radiusKm,
    String? serviceFilter,
  });

  Future<AppResult<List<HealthCenterEntity>>> searchCenters({
    String? query,
    String? municipality,
    String? service,
    bool? emergencyOnly,
  });

  Future<AppResult<HealthCenterEntity>> getCenterById(String id);

  Future<AppResult<List<String>>> getAvailableServices();
}
