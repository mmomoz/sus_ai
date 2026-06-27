import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/health_center_model.dart';

abstract class CentersRemoteDataSource {
  Future<List<HealthCenterModel>> getNearbyCenters({
    required double latitude,
    required double longitude,
    double radiusKm,
    String? serviceFilter,
  });
  Future<List<HealthCenterModel>> searchCenters({
    String? query,
    String? municipality,
    String? service,
    bool? emergencyOnly,
  });
  Future<HealthCenterModel> getCenterById(String id);
  Future<List<String>> getAvailableServices();
}

class CentersRemoteDataSourceImpl implements CentersRemoteDataSource {
  final FirebaseFirestore _db;
  CentersRemoteDataSourceImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreConstants.healthCenters);

  @override
  Future<List<HealthCenterModel>> getNearbyCenters({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    String? serviceFilter,
  }) async {
    try {
      // Firestore doesn't support native geoqueries — use GeoFirestore or
      // bounding-box approximation. For production, use GeoFlutterFire or
      // a Cloud Function with Google Maps Distance Matrix.
      final latDelta = radiusKm / 111.0;
      final lngDelta = radiusKm / (111.0 * cos(latitude * pi / 180));

      var query = _col
          .where('latitude', isGreaterThan: latitude - latDelta)
          .where('latitude', isLessThan: latitude + latDelta);

      if (serviceFilter != null) {
        query = query.where('services', arrayContains: serviceFilter);
      }

      final snapshot = await query.get();
      final centers = snapshot.docs
          .map(HealthCenterModel.fromFirestore)
          .where((c) => (c.longitude - longitude).abs() < lngDelta)
          .map((c) => c.withDistance(_haversineKm(latitude, longitude, c.latitude, c.longitude)))
          .toList()
        ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));

      return centers.take(10).toList();
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al buscar centros', code: e.code);
    }
  }

  @override
  Future<List<HealthCenterModel>> searchCenters({
    String? query,
    String? municipality,
    String? service,
    bool? emergencyOnly,
  }) async {
    try {
      var q = _col.limit(50);
      if (municipality != null) q = q.where('municipality', isEqualTo: municipality) as dynamic;
      if (service != null) q = q.where('services', arrayContains: service) as dynamic;
      if (emergencyOnly == true) q = q.where('emergencyAvailable', isEqualTo: true) as dynamic;

      final snapshot = await (_col
          .where('municipality', isEqualTo: municipality ?? '')
          .limit(50))
          .get();

      var results = snapshot.docs.map(HealthCenterModel.fromFirestore).toList();

      if (query != null && query.isNotEmpty) {
        final lower = query.toLowerCase();
        results = results
            .where((c) =>
                c.name.toLowerCase().contains(lower) ||
                c.zone.toLowerCase().contains(lower) ||
                c.services.any((s) => s.toLowerCase().contains(lower)))
            .toList();
      }

      if (emergencyOnly == true) {
        results = results.where((c) => c.emergencyAvailable).toList();
      }

      if (service != null) {
        results = results.where((c) => c.offersService(service)).toList();
      }

      return results;
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error en búsqueda', code: e.code);
    }
  }

  @override
  Future<HealthCenterModel> getCenterById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) {
      throw const NotFoundException(message: 'Centro de salud no encontrado');
    }
    return HealthCenterModel.fromFirestore(doc);
  }

  @override
  Future<List<String>> getAvailableServices() async {
    final doc = await _db.collection(FirestoreConstants.medicalServices).get();
    return doc.docs.map((d) => d['name'] as String).toList();
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }
}
