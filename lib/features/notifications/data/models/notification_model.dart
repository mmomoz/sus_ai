import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    super.id,
    required super.userId,
    required super.title,
    required super.body,
    required super.type,
    super.read,
    super.data,
    required super.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      title: d['title'] as String? ?? '',
      body: d['body'] as String? ?? '',
      type: _parseType(d['type'] as String?),
      read: d['read'] as bool? ?? false,
      data: Map<String, String>.from(d['data'] ?? {}),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'title': title,
        'body': body,
        'type': type.name,
        'read': read,
        'data': data,
        'createdAt': FieldValue.serverTimestamp(),
      };

  static NotificationType _parseType(String? s) => switch (s) {
        'appointmentReminder' => NotificationType.appointmentReminder,
        'emergencyAlert' => NotificationType.emergencyAlert,
        'caregiverNotification' => NotificationType.caregiverNotification,
        'appointmentUpdated' => NotificationType.appointmentUpdated,
        'appointmentCancelled' => NotificationType.appointmentCancelled,
        _ => NotificationType.general,
      };
}
