import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  // Firebase
  static String get firebaseApiKey => _require('FIREBASE_API_KEY');
  static String get firebaseAuthDomain => _require('FIREBASE_AUTH_DOMAIN');
  static String get firebaseProjectId => _require('FIREBASE_PROJECT_ID');
  static String get firebaseStorageBucket => _require('FIREBASE_STORAGE_BUCKET');
  static String get firebaseMessagingSenderId => _require('FIREBASE_MESSAGING_SENDER_ID');
  static String get firebaseAppId => _require('FIREBASE_APP_ID');

  // Gemini AI
  static String get geminiApiKey => _require('GEMINI_API_KEY');
  static String get geminiModel => dotenv.env['GEMINI_MODEL'] ?? 'gemini-2.0-flash';
  static String get vertexAiProjectId => dotenv.env['VERTEX_AI_PROJECT_ID'] ?? '';
  static String get vertexAiLocation => dotenv.env['VERTEX_AI_LOCATION'] ?? 'us-central1';

  // Google Maps
  static String get googleMapsApiKey => _require('GOOGLE_MAPS_API_KEY');

  // Cloud Functions
  static String get cloudFunctionsBaseUrl => _require('CLOUD_FUNCTIONS_BASE_URL');

  // Security
  static String get encryptionSalt => _require('ENCRYPTION_SALT');

  // App Environment
  static String get environment => dotenv.env['ENVIRONMENT'] ?? 'development';
  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
  static bool get isStaging => environment == 'staging';

  static String _require(String key) {
    final value = dotenv.env[key];
    assert(value != null && value.isNotEmpty, 'Missing required env var: $key');
    return value ?? '';
  }
}
