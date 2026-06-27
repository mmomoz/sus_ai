import '../entities/gis_center_entity.dart';
import '../entities/map_filter_entity.dart';

abstract class MedicalMapRepository {
  Future<List<GisCenterEntity>> fetchCenters({
    MapFilterEntity? filter,
    double? userLat,
    double? userLng,
  });

  Stream<List<GisCenterEntity>> watchCenters({MapFilterEntity? filter});

  Future<GisCenterEntity?> fetchCenter(String id);

  Future<List<String>> fetchDepartments();

  Future<List<String>> fetchMunicipalities({String? department});

  Future<List<String>> fetchHealthNetworks({String? department});

  Future<void> saveFavorite(String userId, String centerId);

  Future<void> removeFavorite(String userId, String centerId);

  Stream<List<String>> watchFavorites(String userId);

  Future<void> logCenterVisit({
    required String userId,
    required String centerId,
    required String centerName,
  });
}
