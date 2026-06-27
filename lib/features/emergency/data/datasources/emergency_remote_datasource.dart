import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/emergency_event_model.dart';

abstract class EmergencyRemoteDataSource {
  Future<EmergencyEventModel> createEmergencyEvent(EmergencyEventModel event);
  Future<List<EmergencyEventModel>> getEmergencyHistory(String patientId);
}

class EmergencyRemoteDataSourceImpl implements EmergencyRemoteDataSource {
  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  EmergencyRemoteDataSourceImpl(this._db);

  @override
  Future<EmergencyEventModel> createEmergencyEvent(EmergencyEventModel event) async {
    try {
      final id = _uuid.v4();
      await _db
          .collection(FirestoreConstants.emergencyEvents)
          .doc(id)
          .set(event.toFirestore());
      final doc = await _db
          .collection(FirestoreConstants.emergencyEvents)
          .doc(id)
          .get();
      return EmergencyEventModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al registrar emergencia', code: e.code);
    }
  }

  @override
  Future<List<EmergencyEventModel>> getEmergencyHistory(String patientId) async {
    try {
      final query = await _db
          .collection(FirestoreConstants.emergencyEvents)
          .where('patientId', isEqualTo: patientId)
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();
      return query.docs.map(EmergencyEventModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al obtener historial de emergencias',
          code: e.code);
    }
  }
}
