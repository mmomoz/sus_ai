import '../../../../shared/models/result.dart';
import '../entities/notification_entity.dart';
import '../repositories/notifications_repository.dart';

class SendNotificationParams {
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final Map<String, String> data;

  const SendNotificationParams({
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data = const {},
  });
}

class SendNotification extends UseCase<void, SendNotificationParams> {
  final NotificationsRepository _repository;
  SendNotification(this._repository);

  @override
  Future<AppResult<void>> call(SendNotificationParams params) =>
      _repository.sendNotification(
        userId: params.userId,
        title: params.title,
        body: params.body,
        type: params.type,
        data: params.data,
      );
}
