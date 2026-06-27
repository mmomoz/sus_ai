import 'dart:math' as math;

import '../../domain/entities/gis_center_entity.dart';
import '../../domain/entities/map_filter_entity.dart';
import '../../domain/repositories/medical_map_repository.dart';
import '../datasources/medical_map_datasource.dart';
import '../models/gis_center_model.dart';

class MedicalMapRepositoryImpl implements MedicalMapRepository {
  final MedicalMapDatasource _datasource;

  MedicalMapRepositoryImpl(this._datasource);

  @override
  Future<List<GisCenterEntity>> fetchCenters({
    MapFilterEntity? filter,
    double? userLat,
    double? userLng,
  }) async {
    var models = await _datasource.fetchCenters(filter: filter);

    if (filter != null) {
      models = _applyClientFilters(models, filter);
    }

    if (userLat != null && userLng != null) {
      models = models
          .map((m) => m.withDistance(
              _haversineKm(userLat, userLng, m.latitude, m.longitude)))
          .toList();
    }

    models = _sortCenters(models, filter?.sortBy ?? MapSortBy.distance);

    if (filter?.maxDistanceKm != null && userLat != null) {
      models = models
          .where((m) =>
              m.distanceKm == null || m.distanceKm! <= filter!.maxDistanceKm!)
          .toList();
    }

    return models;
  }

  @override
  Stream<List<GisCenterEntity>> watchCenters({MapFilterEntity? filter}) {
    return _datasource.watchCenters(filter: filter).map((models) {
      var filtered = models;
      if (filter != null) {
        filtered = _applyClientFilters(filtered, filter);
        filtered = _sortCenters(filtered, filter.sortBy);
      }
      return filtered;
    });
  }

  @override
  Future<GisCenterEntity?> fetchCenter(String id) =>
      _datasource.fetchCenter(id);

  @override
  Future<List<String>> fetchDepartments() => _datasource.fetchDepartments();

  @override
  Future<List<String>> fetchMunicipalities({String? department}) =>
      _datasource.fetchMunicipalities(department: department);

  @override
  Future<List<String>> fetchHealthNetworks({String? department}) =>
      _datasource.fetchHealthNetworks(department: department);

  @override
  Future<void> saveFavorite(String userId, String centerId) =>
      _datasource.saveFavorite(userId, centerId);

  @override
  Future<void> removeFavorite(String userId, String centerId) =>
      _datasource.removeFavorite(userId, centerId);

  @override
  Stream<List<String>> watchFavorites(String userId) =>
      _datasource.watchFavorites(userId);

  @override
  Future<void> logCenterVisit({
    required String userId,
    required String centerId,
    required String centerName,
  }) =>
      _datasource.logCenterVisit(
        userId: userId,
        centerId: centerId,
        centerName: centerName,
      );

  // ── Private helpers ────────────────────────────────────────────────────────

  List<GisCenterModel> _applyClientFilters(
      List<GisCenterModel> models, MapFilterEntity filter) {
    return models.where((m) {
      if (filter.onlyOpen && !m.isOpen) return false;
      if (filter.onlyWithSlots && m.availableSlots <= 0) return false;
      if (filter.selectedLevels.length > 1 &&
          !filter.selectedLevels.contains(m.level)) {
        return false;
      }
      if (filter.selectedServices.length > 1) {
        if (!filter.selectedServices.any((s) => m.services.contains(s))) {
          return false;
        }
      }
      if (filter.searchQuery.isNotEmpty) {
        final q = filter.searchQuery.toLowerCase();
        final match = m.name.toLowerCase().contains(q) ||
            m.municipality.toLowerCase().contains(q) ||
            m.address.toLowerCase().contains(q) ||
            m.services.any((s) => s.toLowerCase().contains(q));
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  List<GisCenterModel> _sortCenters(
      List<GisCenterModel> models, MapSortBy sortBy) {
    final sorted = List<GisCenterModel>.from(models);
    switch (sortBy) {
      case MapSortBy.distance:
        sorted.sort((a, b) {
          final da = a.distanceKm ?? double.infinity;
          final db = b.distanceKm ?? double.infinity;
          return da.compareTo(db);
        });
      case MapSortBy.name:
        sorted.sort((a, b) => a.name.compareTo(b.name));
      case MapSortBy.level:
        sorted.sort((a, b) => _levelOrder(b.level) - _levelOrder(a.level));
      case MapSortBy.rating:
        sorted.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    }
    return sorted;
  }

  int _levelOrder(String level) {
    if (level.toLowerCase().contains('tercer')) return 3;
    if (level.toLowerCase().contains('segundo')) return 2;
    return 1;
  }

  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.asin(math.sqrt(a));
    return r * c;
  }

  double _toRad(double deg) => deg * math.pi / 180;
}
