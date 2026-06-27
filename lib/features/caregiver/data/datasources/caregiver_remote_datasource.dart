import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/caregiver_model.dart';

abstract class CaregiverRemoteDataSource {
  Future<CaregiverModel> linkCaregiver(CaregiverModel caregiver);
  Future<CaregiverModel?> getCaregiver(String patientId);
  Future<void> notifyCaregiver({
    required String caregiverPhone,
    required String message,
    required String patientName,
  });
  Future<void> unlinkCaregiver(String patientId);
}

class CaregiverRemoteDataSourceImpl implements CaregiverRemoteDataSource {
  final FirebaseFirestore _db;
  CaregiverRemoteDataSourceImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreConstants.caregivers);

  @override
  Future<CaregiverModel> linkCaregiver(CaregiverModel caregiver) async {
    try {
      final doc = _col.doc();
      await doc.set(caregiver.toFirestore());
      final snap = await doc.get();
      return CaregiverModel.fromFirestore(snap);
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al vincular acompañante', code: e.code);
    }
  }

  @override
  Future<CaregiverModel?> getCaregiver(String patientId) async {
    try {
      final query = await _col
          .where('patientId', isEqualTo: patientId)
          .limit(1)
          .get();
      if (query.docs.isEmpty) return null;
      return CaregiverModel.fromFirestore(query.docs.first);
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al obtener acompañante', code: e.code);
    }
  }

  @override
  Future<void> notifyCaregiver({
    required String caregiverPhone,
    required String message,
    required String patientName,
  }) async {
    // Send via WhatsApp deep link — opens WhatsApp with pre-filled message
    final encoded = Uri.encodeComponent(message);
    final phone = caregiverPhone.replaceAll(RegExp(r'[^\d]'), '');
    final boliviaPhone = phone.startsWith('591') ? phone : '591$phone';
    final uri = Uri.parse('https://wa.me/$boliviaPhone?text=$encoded');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback: SMS
      final smsUri = Uri.parse('sms:$caregiverPhone?body=$encoded');
      await launchUrl(smsUri);
    }
  }

  @override
  Future<void> unlinkCaregiver(String patientId) async {
    final query = await _col
        .where('patientId', isEqualTo: patientId)
        .get();
    for (final doc in query.docs) {
      await doc.reference.delete();
    }
  }
}
