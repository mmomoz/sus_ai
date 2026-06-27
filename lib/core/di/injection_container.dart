import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';

import '../services/network/dio_client.dart';
import '../services/storage/firebase_storage_service.dart';
import '../services/storage/local_storage_service.dart';
import '../services/security/security_service.dart';

import '../../features/authentication/data/datasources/auth_remote_datasource.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/get_current_user.dart';
import '../../features/authentication/domain/usecases/sign_in_anonymously.dart';
import '../../features/authentication/domain/usecases/sign_in_with_phone.dart';
import '../../features/authentication/domain/usecases/sign_out.dart';

import '../../features/users/data/datasources/user_remote_datasource.dart';
import '../../features/users/data/repositories/user_repository_impl.dart';
import '../../features/users/domain/repositories/user_repository.dart';
import '../../features/users/domain/usecases/create_user_profile.dart';
import '../../features/users/domain/usecases/get_user_profile.dart';
import '../../features/users/domain/usecases/update_user_profile.dart';
import '../../features/users/domain/usecases/verify_sus_patient.dart';

import '../../features/appointments/data/datasources/appointment_remote_datasource.dart';
import '../../features/appointments/data/repositories/appointment_repository_impl.dart';
import '../../features/appointments/domain/repositories/appointment_repository.dart';
import '../../features/appointments/domain/usecases/cancel_appointment.dart';
import '../../features/appointments/domain/usecases/create_appointment.dart';
import '../../features/appointments/domain/usecases/get_appointments.dart';
import '../../features/appointments/domain/usecases/reschedule_appointment.dart';

import '../../features/centers/data/datasources/centers_remote_datasource.dart';
import '../../features/centers/data/repositories/centers_repository_impl.dart';
import '../../features/centers/domain/repositories/centers_repository.dart';
import '../../features/centers/domain/usecases/get_nearby_centers.dart';
import '../../features/centers/domain/usecases/search_centers.dart';

import '../../features/voice/data/datasources/voice_datasource.dart';
import '../../features/voice/data/repositories/voice_repository_impl.dart';
import '../../features/voice/domain/repositories/voice_repository.dart';
import '../../features/voice/domain/usecases/process_voice_input.dart';
import '../../features/voice/services/speech_service.dart';
import '../../features/voice/services/tts_service.dart';

import '../../features/emergency/data/datasources/emergency_remote_datasource.dart';
import '../../features/emergency/data/repositories/emergency_repository_impl.dart';
import '../../features/emergency/domain/repositories/emergency_repository.dart';
import '../../features/emergency/domain/usecases/create_emergency_event.dart';
import '../../features/emergency/domain/usecases/detect_emergency.dart';

import '../../features/caregiver/data/datasources/caregiver_remote_datasource.dart';
import '../../features/caregiver/data/repositories/caregiver_repository_impl.dart';
import '../../features/caregiver/domain/repositories/caregiver_repository.dart';
import '../../features/caregiver/domain/usecases/link_caregiver.dart';
import '../../features/caregiver/domain/usecases/notify_caregiver.dart';

import '../../features/notifications/data/datasources/notifications_datasource.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/send_notification.dart';
import '../../features/notifications/services/fcm_service.dart';

import '../../features/ai/data/datasources/gemini_datasource.dart';
import '../../features/ai/data/repositories/ai_repository_impl.dart';
import '../../features/ai/domain/repositories/ai_repository.dart';
import '../../features/ai/domain/usecases/detect_emergency_ai.dart';
import '../../features/ai/domain/usecases/generate_genui.dart';
import '../../features/ai/domain/usecases/interpret_symptoms.dart';
import '../../features/ai/domain/usecases/recommend_service.dart';
import '../../features/ai/services/gemini_service.dart';
import '../../features/ai/agents/orchestrator_agent.dart';

import '../../features/maps/data/datasources/maps_datasource.dart';
import '../../features/maps/data/repositories/maps_repository_impl.dart';
import '../../features/maps/domain/repositories/maps_repository.dart';
import '../../features/maps/domain/usecases/calculate_route.dart';
import '../../features/maps/domain/usecases/get_nearby_centers_maps.dart';

import '../../features/settings/data/datasources/settings_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_settings.dart';
import '../../features/settings/domain/usecases/update_settings.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  _registerExternal();
  _registerCore();
  _registerAuth();
  _registerUsers();
  _registerAppointments();
  _registerCenters();
  _registerVoice();
  _registerEmergency();
  _registerCaregiver();
  _registerNotifications();
  _registerAI();
  _registerMaps();
  _registerSettings();
}

void _registerExternal() {
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => FirebaseMessaging.instance);
  sl.registerLazySingleton<Dio>(() => DioClient.create(), instanceName: 'functions');
  sl.registerLazySingleton<Dio>(() => DioClient.createForGemini(), instanceName: 'gemini');
  sl.registerLazySingleton<Dio>(() => DioClient.createForMaps(), instanceName: 'maps');
}

void _registerCore() {
  sl.registerLazySingleton(() => LocalStorageService());
  sl.registerLazySingleton(() => FirebaseStorageService(sl()));
}

void _registerAuth() {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SignInWithPhone(sl()));
  sl.registerLazySingleton(() => SignInAnonymously(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
}

void _registerUsers() {
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => CreateUserProfile(sl()));
  sl.registerLazySingleton(() => GetUserProfile(sl()));
  sl.registerLazySingleton(() => UpdateUserProfile(sl()));
  sl.registerLazySingleton(() => VerifySusPatient(sl()));
}

void _registerAppointments() {
  sl.registerLazySingleton<AppointmentRemoteDataSource>(
    () => AppointmentRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => CreateAppointment(sl()));
  sl.registerLazySingleton(() => GetAppointments(sl()));
  sl.registerLazySingleton(() => CancelAppointment(sl()));
  sl.registerLazySingleton(() => RescheduleAppointment(sl()));
}

void _registerCenters() {
  sl.registerLazySingleton<CentersRemoteDataSource>(
    () => CentersRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<CentersRepository>(
    () => CentersRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetNearbyCenters(sl()));
  sl.registerLazySingleton(() => SearchCenters(sl()));
}

void _registerVoice() {
  sl.registerLazySingleton(() => SpeechService());
  sl.registerLazySingleton(() => TtsService());
  sl.registerLazySingleton<VoiceDataSource>(
    () => VoiceDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<VoiceRepository>(
    () => VoiceRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => ProcessVoiceInput(sl()));
}

void _registerEmergency() {
  sl.registerLazySingleton<EmergencyRemoteDataSource>(
    () => EmergencyRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<EmergencyRepository>(
    () => EmergencyRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => CreateEmergencyEvent(sl()));
  sl.registerLazySingleton(() => DetectEmergency(sl()));
}

void _registerCaregiver() {
  sl.registerLazySingleton<CaregiverRemoteDataSource>(
    () => CaregiverRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<CaregiverRepository>(
    () => CaregiverRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => LinkCaregiver(sl()));
  sl.registerLazySingleton(() => NotifyCaregiver(sl()));
}

void _registerNotifications() {
  sl.registerLazySingleton(() => FcmService(sl()));
  sl.registerLazySingleton<NotificationsDataSource>(
    () => NotificationsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SendNotification(sl()));
}

void _registerAI() {
  sl.registerLazySingleton(() => GeminiService(sl(instanceName: 'gemini')));
  sl.registerLazySingleton<GeminiDataSource>(
    () => GeminiDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AiRepository>(
    () => AiRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => InterpretSymptoms(sl()));
  sl.registerLazySingleton(() => DetectEmergencyAI(sl()));
  sl.registerLazySingleton(() => RecommendService(sl()));
  sl.registerLazySingleton(() => GenerateGenUI(sl()));
  sl.registerLazySingleton(() => OrchestratorAgent(
        triageUseCase: sl(),
        emergencyUseCase: sl(),
        recommendUseCase: sl(),
        genUIUseCase: sl(),
      ));
}

void _registerMaps() {
  sl.registerLazySingleton<MapsDataSource>(
    () => MapsDataSourceImpl(sl(instanceName: 'maps')),
  );
  sl.registerLazySingleton<MapsRepository>(
    () => MapsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetNearbyCentersMaps(sl()));
  sl.registerLazySingleton(() => CalculateRoute(sl()));
}

void _registerSettings() {
  sl.registerLazySingleton<SettingsDataSource>(
    () => SettingsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetSettings(sl()));
  sl.registerLazySingleton(() => UpdateSettings(sl()));
}
