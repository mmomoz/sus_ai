import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/caregiver_entity.dart';

class CaregiverModel extends CaregiverEntity {
  const CaregiverModel({
    super.id,
    required super.patientId,
    required super.name,
    required super.phone,
    required super.relationship,
    super.canReceiveNotifications,
    super.canViewAppointments,
    super.preferredLanguage,
    super.email,
    super.linkedAt,
  });

  factory CaregiverModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CaregiverModel(
      id: doc.id,
      patientId: d['patientId'] as String? ?? '',
      name: d['name'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      relationship: d['relationship'] as String? ?? '',
      canReceiveNotifications: d['canReceiveNotifications'] as bool? ?? true,
      canViewAppointments: d['canViewAppointments'] as bool? ?? true,
      preferredLanguage: d['preferredLanguage'] as String? ?? 'es',
      email: d['email'] as String?,
      linkedAt: (d['linkedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'patientId': patientId,
        'name': name,
        'phone': phone,
        'relationship': relationship,
        'canReceiveNotifications': canReceiveNotifications,
        'canViewAppointments': canViewAppointments,
        'preferredLanguage': preferredLanguage,
        'email': email,
        'linkedAt': FieldValue.serverTimestamp(),
      };
}
