import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/map_filter_entity.dart';
import '../models/gis_center_model.dart';

class MedicalMapDatasource {
  final FirebaseFirestore _db;

  MedicalMapDatasource({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  Future<List<GisCenterModel>> fetchCenters({
    MapFilterEntity? filter,
    int limit = 200,
  }) async {
    Query<Map<String, dynamic>> q =
        _db.collection('health_centers').where('active', isEqualTo: true);

    if (filter != null) {
      if (filter.onlyEmergency) {
        q = q.where('emergencyAvailable', isEqualTo: true);
      }
      if (filter.selectedDepartment != null) {
        q = q.where('department', isEqualTo: filter.selectedDepartment);
      }
      if (filter.selectedMunicipality != null) {
        q = q.where('municipality', isEqualTo: filter.selectedMunicipality);
      }
      if (filter.selectedHealthNetwork != null) {
        q = q.where('healthNetwork', isEqualTo: filter.selectedHealthNetwork);
      }
      if (filter.onlyWheelchair) {
        q = q.where('wheelchairAccessible', isEqualTo: true);
      }
      if (filter.selectedServices.length == 1) {
        q = q.where('services', arrayContains: filter.selectedServices.first);
      }
      if (filter.selectedLevels.length == 1) {
        q = q.where('level', isEqualTo: filter.selectedLevels.first);
      }
    }

    final snap = await q.limit(limit).get();
    return snap.docs.map(GisCenterModel.fromFirestore).toList();
  }

  Stream<List<GisCenterModel>> watchCenters({MapFilterEntity? filter}) {
    Query<Map<String, dynamic>> q =
        _db.collection('health_centers').where('active', isEqualTo: true);

    if (filter != null) {
      if (filter.onlyEmergency) {
        q = q.where('emergencyAvailable', isEqualTo: true);
      }
      if (filter.selectedDepartment != null) {
        q = q.where('department', isEqualTo: filter.selectedDepartment);
      }
      if (filter.selectedMunicipality != null) {
        q = q.where('municipality', isEqualTo: filter.selectedMunicipality);
      }
      if (filter.onlyWheelchair) {
        q = q.where('wheelchairAccessible', isEqualTo: true);
      }
      if (filter.selectedServices.length == 1) {
        q = q.where('services', arrayContains: filter.selectedServices.first);
      }
    }

    return q.limit(200).snapshots().map(
          (snap) => snap.docs.map(GisCenterModel.fromFirestore).toList(),
        );
  }

  Future<GisCenterModel?> fetchCenter(String id) async {
    final doc = await _db.collection('health_centers').doc(id).get();
    if (!doc.exists) return null;
    return GisCenterModel.fromFirestore(doc);
  }

  Future<List<String>> fetchDepartments() async {
    final snap = await _db.collection('health_centers').get();
    final deps = snap.docs
        .map((d) => d.data()['department'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return deps;
  }

  Future<List<String>> fetchMunicipalities({String? department}) async {
    Query<Map<String, dynamic>> q = _db.collection('health_centers');
    if (department != null) {
      q = q.where('department', isEqualTo: department);
    }
    final snap = await q.get();
    final munis = snap.docs
        .map((d) => d.data()['municipality'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return munis;
  }

  Future<List<String>> fetchHealthNetworks({String? department}) async {
    Query<Map<String, dynamic>> q = _db.collection('health_centers');
    if (department != null) {
      q = q.where('department', isEqualTo: department);
    }
    final snap = await q.get();
    final nets = snap.docs
        .map((d) => d.data()['healthNetwork'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return nets;
  }

  Future<void> saveFavorite(String userId, String centerId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(centerId)
        .set({'centerId': centerId, 'savedAt': FieldValue.serverTimestamp()});
  }

  Future<void> removeFavorite(String userId, String centerId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(centerId)
        .delete();
  }

  Stream<List<String>> watchFavorites(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toList());
  }

  Future<void> logCenterVisit({
    required String userId,
    required String centerId,
    required String centerName,
  }) async {
    await _db.collection('users').doc(userId).collection('map_history').add({
      'centerId': centerId,
      'centerName': centerName,
      'visitedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logAnalyticsEvent({
    required String userId,
    required String event,
    Map<String, dynamic> params = const {},
  }) async {
    await _db.collection('analytics_events').add({
      'userId': userId,
      'event': event,
      'params': params,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
