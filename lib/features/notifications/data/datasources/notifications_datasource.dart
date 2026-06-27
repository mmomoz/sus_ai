import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../models/notification_model.dart';

abstract class NotificationsDataSource {
  Future<void> saveNotification(NotificationModel notification);
  Future<List<NotificationModel>> getNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Stream<List<NotificationModel>> watchUnreadNotifications(String userId);
}

class NotificationsDataSourceImpl implements NotificationsDataSource {
  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  NotificationsDataSourceImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreConstants.notifications);

  @override
  Future<void> saveNotification(NotificationModel notification) async {
    try {
      final id = _uuid.v4();
      await _col.doc(id).set(notification.toFirestore());
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al guardar notificación', code: e.code);
    }
  }

  @override
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final query = await _col
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      return query.docs.map(NotificationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DatabaseException(
          message: e.message ?? 'Error al obtener notificaciones', code: e.code);
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _col.doc(notificationId).update({'read': true});
  }

  @override
  Stream<List<NotificationModel>> watchUnreadNotifications(String userId) {
    return _col
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(NotificationModel.fromFirestore).toList());
  }
}
