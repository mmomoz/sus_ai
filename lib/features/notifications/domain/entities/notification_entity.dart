import 'package:equatable/equatable.dart';

enum NotificationType {
  appointmentReminder,
  emergencyAlert,
  caregiverNotification,
  appointmentUpdated,
  appointmentCancelled,
  general,
}

class NotificationEntity extends Equatable {
  final String? id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool read;
  final Map<String, String> data;
  final DateTime createdAt;

  const NotificationEntity({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.read = false,
    this.data = const {},
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, createdAt];
}
