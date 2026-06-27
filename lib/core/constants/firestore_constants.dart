class FirestoreConstants {
  FirestoreConstants._();

  // ── Collections ────────────────────────────────────────────────────────────
  static const String users = 'users';
  static const String appointments = 'appointments';
  static const String healthCenters = 'health_centers';
  static const String medicalServices = 'medical_services';
  static const String caregivers = 'caregivers';
  static const String voiceRequests = 'voice_requests';
  static const String emergencyEvents = 'emergency_events';
  static const String notifications = 'notifications';
  static const String settings = 'settings';
  static const String userPreferences = 'user_preferences';
  static const String auditLogs = 'audit_logs';
  static const String analyticsEvents = 'analytics_events';

  static const String specialties = 'specialties';
  static const String doctors = 'doctors';
  static const String agendas = 'agendas';

  // ── Subcollections ─────────────────────────────────────────────────────────
  static const String timeSlots = 'timeSlots';
  static const String reviews = 'reviews';

  // ── User document fields ───────────────────────────────────────────────────
  static const String fieldUid = 'uid';
  static const String fieldCi = 'ci';
  static const String fieldFullName = 'fullName';
  static const String fieldBirthDate = 'birthDate';
  static const String fieldPhone = 'phone';
  static const String fieldGender = 'gender';
  static const String fieldRole = 'role';
  static const String fieldMunicipality = 'municipality';
  static const String fieldZone = 'zone';
  static const String fieldPreferredCenter = 'preferredCenter';
  static const String fieldPreferredLanguage = 'preferredLanguage';
  static const String fieldVisionAccessibility = 'visionAccessibility';
  static const String fieldHearingAccessibility = 'hearingAccessibility';
  static const String fieldWheelchairAccessibility = 'wheelchairAccessibility';
  static const String fieldChronicDiseases = 'chronicDiseases';
  static const String fieldEmergencyContact = 'emergencyContact';
  static const String fieldCaregiverId = 'caregiverId';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
  static const String fieldLastLogin = 'lastLogin';

  // ── Appointment fields ─────────────────────────────────────────────────────
  static const String fieldAppointmentId = 'appointmentId';
  static const String fieldPatientId = 'patientId';
  static const String fieldHealthCenterId = 'healthCenterId';
  static const String fieldServiceId = 'serviceId';
  static const String fieldDoctorId = 'doctorId';
  static const String fieldDate = 'date';
  static const String fieldTime = 'time';
  static const String fieldStatus = 'status';
  static const String fieldPriority = 'priority';
  static const String fieldSymptomSummary = 'symptomSummary';
  static const String fieldGeneratedByAI = 'generatedByAI';
  static const String fieldQrCode = 'qrCode';

  // ── Health center fields ───────────────────────────────────────────────────
  static const String fieldName = 'name';
  static const String fieldLatitude = 'latitude';
  static const String fieldLongitude = 'longitude';
  static const String fieldServices = 'services';
  static const String fieldEmergencyAvailable = 'emergencyAvailable';
  static const String fieldOpeningHours = 'openingHours';

  // ── Required Firestore Composite Indexes (create in Firebase Console) ──────
  // appointments: patientId ASC + date DESC
  // appointments: healthCenterId ASC + date ASC + status ASC
  // health_centers: municipality ASC + services ARRAY_CONTAINS
  // health_centers: latitude ASC + longitude ASC
  // voice_requests: patientId ASC + createdAt DESC
  // emergency_events: patientId ASC + timestamp DESC
  // notifications: userId ASC + createdAt DESC + read ASC
}
