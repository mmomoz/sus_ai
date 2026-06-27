import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/voice_request_model.dart';

abstract class VoiceDataSource {
  Future<VoiceRequestModel> saveVoiceRequest({
    required String patientId,
    required VoiceRequestModel request,
  });
  Future<List<VoiceRequestModel>> getVoiceHistory(String patientId);
}

class VoiceDataSourceImpl implements VoiceDataSource {
  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  VoiceDataSourceImpl(this._db);

  @override
  Future<VoiceRequestModel> saveVoiceRequest({
    required String patientId,
    required VoiceRequestModel request,
  }) async {
    try {
      final id = _uuid.v4();
      final data = request.toFirestore();
      data['patientId'] = patientId;
      await _db
          .collection(FirestoreConstants.voiceRequests)
          .doc(id)
          .set(data);
      final doc = await _db
          .collection(FirestoreConstants.voiceRequests)
          .doc(id)
          .get();
      return VoiceRequestModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al guardar solicitud de voz', code: e.code);
    }
  }

  @override
  Future<List<VoiceRequestModel>> getVoiceHistory(String patientId) async {
    try {
      final query = await _db
          .collection(FirestoreConstants.voiceRequests)
          .where('patientId', isEqualTo: patientId)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();
      return query.docs.map(VoiceRequestModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al obtener historial de voz', code: e.code);
    }
  }
}
