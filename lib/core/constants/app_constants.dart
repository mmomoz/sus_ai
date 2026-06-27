class AppConstants {
  AppConstants._();

  static const String appName = 'SUS Bolivia';
  static const String appVersion = '1.0.0';

  // Bolivia emergency numbers
  static const String emergencyNumber = '168';
  static const String ambulanceNumber = '118';
  static const String policeNumber = '110';
  static const String fireNumber = '119';
  static const String susBoliviaPhone = '800-10-4551';

  // Timeouts
  static const int networkTimeoutSeconds = 30;
  static const int geminiTimeoutSeconds = 60;
  static const int locationTimeoutSeconds = 15;
  static const int voiceListeningTimeoutSeconds = 30;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxCentersNearby = 10;
  static const double defaultSearchRadiusKm = 5.0;

  // AI confidence thresholds
  static const double emergencyConfidenceThreshold = 0.80;
  static const double serviceConfidenceThreshold = 0.60;
  static const double voiceConfidenceThreshold = 0.50;

  // Appointments
  static const int maxAppointmentsPerDay = 1;
  static const int appointmentAdvanceHours = 1;
  static const int maxRescheduleDays = 30;

  // QR
  static const double qrCodeSize = 200.0;
  static const String qrCodePrefix = 'SUS-BOL';

  // Roles
  static const String rolePatient = 'patient';
  static const String roleCaregiver = 'caregiver';
  static const String roleAdmin = 'admin';

  // Priority levels
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityEmergency = 'emergency';

  // Bolivia departments
  static const List<String> departments = [
    'La Paz',
    'Cochabamba',
    'Santa Cruz',
    'Oruro',
    'Potosí',
    'Tarija',
    'Chuquisaca',
    'Beni',
    'Pando',
  ];

  // Supported languages
  static const String langSpanish = 'es';
  static const String langAymara = 'ay';
  static const String langQuechua = 'qu';

  // Storage paths
  static const String storageAudioPath = 'audio/voice_requests';
  static const String storageQrPath = 'qr/appointments';
  static const String storageProfilePath = 'profile/photos';
  static const String storageDocumentsPath = 'documents/patients';
}
