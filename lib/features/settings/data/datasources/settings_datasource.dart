import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../domain/entities/settings_entity.dart';

abstract class SettingsDataSource {
  Future<SettingsEntity> getSettings(String userId);
  Future<SettingsEntity> updateSettings(SettingsEntity settings);
  Stream<SettingsEntity> watchSettings(String userId);
}

class SettingsDataSourceImpl implements SettingsDataSource {
  final FirebaseFirestore _db;
  SettingsDataSourceImpl(this._db);

  DocumentReference<Map<String, dynamic>> _doc(String userId) =>
      _db.collection(FirestoreConstants.settings).doc(userId);

  @override
  Future<SettingsEntity> getSettings(String userId) async {
    try {
      final doc = await _doc(userId).get();
      if (!doc.exists) return SettingsEntity(userId: userId);
      return _fromDoc(userId, doc.data()!);
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al obtener configuración', code: e.code);
    }
  }

  @override
  Future<SettingsEntity> updateSettings(SettingsEntity settings) async {
    try {
      await _doc(settings.userId).set(_toMap(settings), SetOptions(merge: true));
      return settings;
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al guardar configuración', code: e.code);
    }
  }

  @override
  Stream<SettingsEntity> watchSettings(String userId) {
    return _doc(userId).snapshots().map((doc) =>
        doc.exists ? _fromDoc(userId, doc.data()!) : SettingsEntity(userId: userId));
  }

  SettingsEntity _fromDoc(String userId, Map<String, dynamic> d) => SettingsEntity(
        userId: userId,
        textScale: (d['textScale'] as num?)?.toDouble() ?? 1.0,
        voiceEnabled: d['voiceEnabled'] as bool? ?? false,
        highContrastEnabled: d['highContrastEnabled'] as bool? ?? false,
        notificationsEnabled: d['notificationsEnabled'] as bool? ?? true,
        caregiverNotificationsEnabled: d['caregiverNotificationsEnabled'] as bool? ?? true,
        preferredLanguage: d['preferredLanguage'] as String? ?? 'es',
        interfaceMode: d['interfaceMode'] as String? ?? 'general',
        reducedAnimations: d['reducedAnimations'] as bool? ?? false,
        reminderHoursBefore: d['reminderHoursBefore'] as int? ?? 24,
      );

  Map<String, dynamic> _toMap(SettingsEntity s) => {
        'textScale': s.textScale,
        'voiceEnabled': s.voiceEnabled,
        'highContrastEnabled': s.highContrastEnabled,
        'notificationsEnabled': s.notificationsEnabled,
        'caregiverNotificationsEnabled': s.caregiverNotificationsEnabled,
        'preferredLanguage': s.preferredLanguage,
        'interfaceMode': s.interfaceMode,
        'reducedAnimations': s.reducedAnimations,
        'reminderHoursBefore': s.reminderHoursBefore,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
