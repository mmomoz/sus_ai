import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String ci;
  final String fullName;
  final DateTime birthDate;
  final String phone;
  final String gender;
  final String role;
  final String municipality;
  final String? zone;
  final String? preferredCenter;
  final String? preferredLanguage;
  final bool visionAccessibility;
  final bool hearingAccessibility;
  final bool wheelchairAccessibility;
  final List<String> chronicDiseases;
  final String? emergencyContact;
  final String? caregiverId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLogin;

  const UserEntity({
    required this.uid,
    required this.ci,
    required this.fullName,
    required this.birthDate,
    required this.phone,
    required this.gender,
    required this.role,
    required this.municipality,
    this.zone,
    this.preferredCenter,
    this.preferredLanguage,
    this.visionAccessibility = false,
    this.hearingAccessibility = false,
    this.wheelchairAccessibility = false,
    this.chronicDiseases = const [],
    this.emergencyContact,
    this.caregiverId,
    required this.createdAt,
    required this.updatedAt,
    this.lastLogin,
  });

  bool get hasAccessibilityNeeds =>
      visionAccessibility || hearingAccessibility || wheelchairAccessibility;

  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  bool get isAdultMayor => age >= 60;

  @override
  List<Object?> get props => [uid, ci, fullName, phone, role];
}
