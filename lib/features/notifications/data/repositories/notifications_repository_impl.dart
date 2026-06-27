import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_datasource.dart';
import '../models/notification_model.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsDataSource _dataSource;
  NotificationsRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<void>> sendNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    Map<String, String> data = const {},
  }) async {
    try {
      final model = NotificationModel(
        userId: userId,
        title: title,
        body: body,
        type: type,
        data: data,
        createdAt: DateTime.now(),
      );
      await _dataSource.saveNotification(model);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al enviar notificación'));
    }
  }

  @override
  Future<AppResult<List<NotificationEntity>>> getNotifications(String userId) async {
    try {
      final models = await _dataSource.getNotifications(userId);
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener notificaciones'));
    }
  }

  @override
  Future<AppResult<void>> markAsRead(String notificationId) async {
    try {
      await _dataSource.markAsRead(notificationId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al marcar como leída'));
    }
  }

  @override
  Stream<List<NotificationEntity>> watchUnreadNotifications(String userId) =>
      _dataSource.watchUnreadNotifications(userId);
}
