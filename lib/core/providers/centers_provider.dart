import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/centers/data/models/health_center_model.dart';
import '../models/health_center.dart';

Future<List<HealthCenter>> _fetchCenters({bool emergencyOnly = false}) async {
  final db = FirebaseFirestore.instance;
  Query<Map<String, dynamic>> q = db.collection('health_centers');
  if (emergencyOnly) {
    q = q.where('emergencyAvailable', isEqualTo: true);
  }
  final snap = await q.limit(30).get();
  return snap.docs
      .map((d) => HealthCenterModel.fromFirestore(d).toHealthCenter())
      .toList();
}

final allCentersProvider = FutureProvider<List<HealthCenter>>(
  (_) => _fetchCenters(),
);

final emergencyCentersProvider = FutureProvider<List<HealthCenter>>(
  (_) => _fetchCenters(emergencyOnly: true),
);
