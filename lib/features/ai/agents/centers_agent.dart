import '../../../core/utils/app_logger.dart';
import '../../centers/domain/entities/health_center_entity.dart';
import '../../centers/domain/usecases/get_nearby_centers.dart';
import '../../centers/domain/usecases/search_centers.dart';

/// CentersAgent: finds the best health center for a patient.
/// Uses Google Maps distance data and Firestore center records.
class CentersAgent {
  final GetNearbyCenters _getNearbyCenters;
  final SearchCenters _searchCenters;

  CentersAgent({
    required this._getNearbyCenters,
    required this._searchCenters,
  });

  Future<List<HealthCenterEntity>> findBestCenters({
    required double latitude,
    required double longitude,
    required String serviceRequired,
    bool emergencyOnly = false,
    double radiusKm = 5.0,
  }) async {
    AppLogger.agent('Centers', 'Finding centers for: $serviceRequired near ($latitude, $longitude)');

    final result = await _getNearbyCenters.call(
      GetNearbyCentersParams(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        serviceFilter: serviceRequired,
      ),
    );

    return result.fold(
      (failure) {
        AppLogger.e('CentersAgent failed', failure.message);
        return [];
      },
      (centers) {
        var filtered = centers.where((c) => c.offersService(serviceRequired)).toList();
        if (emergencyOnly) {
          filtered = filtered.where((c) => c.emergencyAvailable).toList();
        }
        AppLogger.agent('Centers', 'Found ${filtered.length} matching centers');
        return filtered;
      },
    );
  }

  Future<HealthCenterEntity?> findNearestEmergencyCenter({
    required double latitude,
    required double longitude,
  }) async {
    final centers = await findBestCenters(
      latitude: latitude,
      longitude: longitude,
      serviceRequired: 'Emergencia',
      emergencyOnly: true,
      radiusKm: 20.0,
    );
    return centers.isEmpty ? null : centers.first;
  }

  Future<List<HealthCenterEntity>> searchByName({
    required String query,
    String? municipality,
  }) async {
    final result = await _searchCenters.call(
      SearchCentersParams(query: query, municipality: municipality),
    );
    return result.fold((_) => [], (centers) => centers);
  }
}
