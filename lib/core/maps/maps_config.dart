/// Google Maps & Gemini API configuration.
///
/// HOW TO SET UP API KEYS
/// ──────────────────────
/// 1. Go to https://console.cloud.google.com → APIs & Services → Credentials
/// 2. Create an API key (or reuse an existing one).
/// 3. Enable the following APIs in the project:
///      - Maps SDK for Android
///      - Maps SDK for iOS
///      - Maps JavaScript API  (web)
///      - Directions API       (route calculation)
///      - Places API (new)     (autocomplete, geocoding, nearby search)
///      - Distance Matrix API  (multi-point distance)
///      - Geocoding API        (address ↔ coordinates)
///      - Gemini API           (voice → service classification)
///
/// ANDROID — add inside `application` in android/app/src/main/AndroidManifest.xml:
///   `meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_KEY"`
///
/// iOS — add to ios/Runner/AppDelegate.swift:
///   GMSServices.provideAPIKey("YOUR_MAPS_API_KEY_HERE")
///   and to ios/Runner/Info.plist add key `GMSApiKey` with your key string.
///
/// GEMINI — add to .env file at project root:
///   GEMINI_API_KEY=your_gemini_key_here
///   Then read with flutter_dotenv: dotenv.env['GEMINI_API_KEY']
///
/// NEVER commit real API keys to source control.
/// Use separate restricted keys per platform (Android, iOS, Web).
class MapsConfig {
  MapsConfig._();

  /// Bolivia center — used as the initial camera position on the map.
  static const double boliviaCenterLat = -16.5000;
  static const double boliviaCenterLng = -64.0000;
  static const double boliviaDefaultZoom = 5.5;

  /// La Paz city center — default when no GPS is available.
  static const double laPazLat = -16.4956;
  static const double laPazLng = -68.1335;
  static const double cityDefaultZoom = 13.0;

  /// Zoom levels for the map
  static const double markerClusterZoom = 10.0;
  static const double nearbyZoom = 14.0;
  static const double streetZoom = 16.0;

  /// Maximum centers to load at once (Firestore limit)
  static const int maxCentersPerQuery = 200;

  /// Default search radius in km
  static const double defaultRadiusKm = 10.0;

  /// Directions API base URL (replace API key in AndroidManifest / .env)
  static const String directionsBaseUrl =
      'https://maps.googleapis.com/maps/api/directions/json';

  /// Places API base URL
  static const String placesBaseUrl =
      'https://maps.googleapis.com/maps/api/place';

  /// Emergency number Bolivia
  static const String emergencyPhone = '168';

  /// SUS Bolivia hotline
  static const String susHotline = '800100558';
}
