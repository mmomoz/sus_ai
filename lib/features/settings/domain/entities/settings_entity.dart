import 'package:equatable/equatable.dart';

class SettingsEntity extends Equatable {
  final String userId;
  final double textScale;
  final bool voiceEnabled;
  final bool highContrastEnabled;
  final bool notificationsEnabled;
  final bool caregiverNotificationsEnabled;
  final String preferredLanguage;
  final String interfaceMode;
  final bool reducedAnimations;
  final int reminderHoursBefore;

  const SettingsEntity({
    required this.userId,
    this.textScale = 1.0,
    this.voiceEnabled = false,
    this.highContrastEnabled = false,
    this.notificationsEnabled = true,
    this.caregiverNotificationsEnabled = true,
    this.preferredLanguage = 'es',
    this.interfaceMode = 'general',
    this.reducedAnimations = false,
    this.reminderHoursBefore = 24,
  });

  bool get isAccessibleMode => interfaceMode == 'accessible';

  SettingsEntity copyWith({
    double? textScale,
    bool? voiceEnabled,
    bool? highContrastEnabled,
    bool? notificationsEnabled,
    bool? caregiverNotificationsEnabled,
    String? preferredLanguage,
    String? interfaceMode,
    bool? reducedAnimations,
    int? reminderHoursBefore,
  }) =>
      SettingsEntity(
        userId: userId,
        textScale: textScale ?? this.textScale,
        voiceEnabled: voiceEnabled ?? this.voiceEnabled,
        highContrastEnabled: highContrastEnabled ?? this.highContrastEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        caregiverNotificationsEnabled:
            caregiverNotificationsEnabled ?? this.caregiverNotificationsEnabled,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        interfaceMode: interfaceMode ?? this.interfaceMode,
        reducedAnimations: reducedAnimations ?? this.reducedAnimations,
        reminderHoursBefore: reminderHoursBefore ?? this.reminderHoursBefore,
      );

  @override
  List<Object?> get props => [userId, textScale, interfaceMode, preferredLanguage];
}
