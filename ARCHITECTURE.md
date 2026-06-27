# SUS Bolivia — Architecture Documentation

## Overview

SUS Bolivia is a Flutter mobile health appointment app for Bolivia's public health system (SUS). It enables patients to register, verify their SUS eligibility, find nearby health centers, book appointments, and interact with an AI-powered voice assistant that routes them to the correct medical service.

---

## Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter (Dart) |
| State | Riverpod (flutter_riverpod + riverpod_annotation) |
| DI | get_it (manual registration) |
| Backend | Firebase (Auth, Firestore, Storage, Messaging) |
| Cloud Functions | Firebase Functions v5 (Node 20, TypeScript) |
| AI | Google Gemini 2.0 Flash via REST (Dio) |
| Maps | Google Maps Flutter + Places/Directions REST |
| Voice | speech_to_text + flutter_tts |
| HTTP | Dio (3 named instances) |
| Persistence | FlutterSecureStorage + cloud_firestore |
| Security | SHA-256 + HMAC (CI hashing), input sanitization |

---

## Clean Architecture — Feature-First

```
lib/
├── core/
│   ├── config/            # EnvConfig (dotenv wrappers)
│   ├── constants/         # FirestoreConstants (collection & field names)
│   ├── di/                # injection_container.dart (get_it setup)
│   ├── exceptions/        # AppException hierarchy
│   ├── failures/          # Failure hierarchy (Equatable)
│   └── services/
│       ├── network/       # DioClient (3 named Dio instances)
│       ├── security/      # SecurityService (hash, sanitize, mask)
│       └── storage/       # FirebaseStorageService, LocalStorageService
├── shared/
│   └── models/
│       └── result.dart    # AppResult<T>, UseCase<R,P>, NoParams
└── features/
    ├── authentication/
    ├── users/
    ├── appointments/
    ├── centers/
    ├── voice/
    ├── emergency/
    ├── caregiver/
    ├── notifications/
    ├── maps/
    ├── ai/
    └── settings/
```

Each feature follows:
```
feature/
├── data/
│   ├── datasources/   # Firestore/REST implementation
│   ├── models/        # Firestore models (fromFirestore / toFirestore)
│   └── repositories/  # Repository implementation
├── domain/
│   ├── entities/      # Pure Dart entities (no Firebase imports)
│   ├── repositories/  # Abstract repository interface
│   └── usecases/      # UseCase<R, Params> subclasses
└── presentation/
    └── providers/     # Riverpod providers
```

---

## AppResult<T>

All repository and use case returns use `Either<Failure, T>` from dartz:

```dart
typedef AppResult<T> = Either<Failure, T>;
AppResult<T> success<T>(T value) => Right(value);
AppResult<T> failure<T>(Failure f) => Left(f);
```

Use cases:
```dart
abstract class UseCase<R, Params> {
  Future<AppResult<R>> call(Params params);
}
```

---

## Dependency Injection

`lib/core/di/injection_container.dart` registers everything in get_it. Pattern per feature:

```
DataSource → Repository → Use Cases
```

Three named Dio instances:
- `'functions'` → Cloud Functions base URL
- `'gemini'` → Gemini REST API (x-goog-api-key header)
- `'maps'` → Google Maps REST API

---

## Firestore Schema

### `users/{uid}`
```
uid, ci (masked display only), ciHash (SHA-256 + salt), fullName, phone,
email, birthDate, municipality, department, gender, role, fcmToken,
hasAccessibilityNeeds, preferredLanguage, createdAt, updatedAt, isDeleted
```

### `appointments/{id}`
```
id, patientId, healthCenterId, serviceId, date (YYYY-MM-DD), time (HH:mm),
status (pending|confirmed|cancelled|rescheduled|completed),
symptoms, notes, createdAt, updatedAt, cancelledAt
```

### `health_centers/{id}`
```
id, name, address, municipality, department, phone,
lat, lng, services[], schedule{}, isActive, photoUrl
```

### `medical_services/{id}`
```
id, name, description, centerId, durationMinutes, requiresReferral,
isActive, category
```

### `caregivers/{id}`
```
id, patientId, name, phone, relationship, notifyOnAppointment,
notifyOnEmergency, userId (if they have an account), createdAt
```

### `voice_requests/{id}`
```
id, patientId, transcribedText, intent, response, action,
actionData{}, sessionId, locale, createdAt
```

### `emergency_events/{id}`
```
id, patientId, symptoms, riskLevel (low|medium|high|critical),
isEmergency, immediateAction, calmerMessage, location{lat,lng},
caregiverId, status (active|resolved), createdAt
```

### `notifications/{id}`
```
id, userId, type (see NotificationType enum), title, body,
data{}, read, createdAt
```

### `settings/{userId}`
```
textScale, voiceEnabled, highContrastEnabled, notificationsEnabled,
caregiverNotificationsEnabled, preferredLanguage, interfaceMode,
reducedAnimations, reminderHoursBefore, updatedAt
```

### `audit_logs/{id}` / `analytics_events/{id}`
Append-only. Patients can create, nobody can update/delete (enforced in security rules).

---

## AI Architecture

### Gemini Integration

Gemini is called via REST API using Dio (not the `google_generative_ai` Dart package). This makes future migration to Vertex AI Agent Engine trivial — just change the base URL.

```
GeminiService (REST via Dio)
  └── Prompts (7 files: symptoms, emergency, service recommendation,
               genui, accessible summary, appointment summary, medical terms)
```

### 7 AI Agents (Pure Dart — ADK-ready)

| Agent | Responsibility |
|---|---|
| **OrchestratorAgent** | Pipeline: emergency check → triage → recommendation → genui |
| **TriageAgent** | Symptom interpretation, `shouldEscalateToEmergency` flag |
| **EmergencyAgent** | Risk classification, caregiver alert builder (168/118 numbers) |
| **AppointmentAgent** | Service recommendation for appointment booking |
| **AccessibilityAgent** | GenUI config (text scale, voice, contrast) — never crashes app |
| **CaregiverAgent** | WhatsApp/SMS message builder (no async, pure Dart) |
| **CentersAgent** | Nearest center finder, emergency center locator |

**Critical AI constraint:** The AI never diagnoses — it only classifies symptoms into service categories and detects urgency levels.

### GenUI (Generative UI)

The `AccessibilityAgent` uses Gemini to infer the optimal UI configuration per patient profile (elderly, disabled, etc.). If Gemini fails, it returns `GenUIConfigEntity.defaults()` (accessible-first: textScale 1.5, voice on) — the app never crashes due to AI failure.

---

## Security

### CI Hashing
Patient identity numbers (CI) are stored as `ciHash = HMAC-SHA256(ci.toLowerCase(), SALT)`. The raw CI is never stored in Firestore.

### Input Sanitization
All text sent to Gemini is sanitized with `SecurityService.sanitizeInput()`:
```dart
// Strips characters used in prompt injection
input.replaceAll(RegExp(r"""[<>"'`\\]"""), '').substring(0, 2000)
```

### Firestore Security Rules
- Users can only read/write their own documents
- CI and role fields cannot be changed after creation
- Audit logs are append-only (no update/delete for anyone)
- Notifications can only be marked read by their owner

### Storage Security Rules
- Profile photos: 5 MB limit, image/* only, owner only
- QR codes: 1 MB limit, owner only
- Health center assets: read-only for authenticated users
- Audit files: append-only, admin-read only

---

## Cloud Functions

All endpoints are Firebase Callable Functions (not HTTP endpoints), so authentication context is automatically injected.

### Function Inventory

| Export Name | Action |
|---|---|
| `createAppointmentFn` | Book appointment (checks slot availability) |
| `cancelAppointmentFn` | Cancel appointment |
| `rescheduleAppointmentFn` | Reschedule (checks new slot availability) |
| `getAvailableSlotsFn` | Return available time slots for a center/date |
| `interpretSymptomsFn` | Gemini symptom classification |
| `detectEmergencyFn` | Gemini emergency risk analysis |
| `simplifyMedicalLanguageFn` | Plain-language medical term explanation |
| `handleEmergencyFn` | Full emergency flow: Gemini + persist + notify caregiver |
| `processVoiceFn` | Voice intent detection + Gemini triage |
| `verifySusPatientFn` | SUS patient verification by CI hash + birthDate |
| `updateFcmTokenFn` | Store FCM token for notifications |
| `getUserProfileFn` | Get user profile (strips sensitive fields) |
| `deleteAccountFn` | Anonymize user data + delete Firebase Auth account |
| `markNotificationReadFn` | Mark a notification as read |
| `registerCaregiverFn` | Register a caregiver for a patient |
| `buildWhatsAppMessageFn` | Build WhatsApp deep link URL |
| `logAnalyticsFn` | Log analytics event |
| `dailyAppointmentReminders` | Scheduled: 8am La Paz → send reminders |
| `onAppointmentUpdated` | Firestore trigger: status change → FCM notification |

---

## Voice Architecture

```
SpeechService (speech_to_text)
  → transcribed text → VoiceNotifier (Riverpod)
  → OrchestratorAgent → intent + Gemini analysis
  → TtsService (flutter_tts) → spoken response
```

`SpeechService` uses the non-deprecated `SpeechListenOptions` API:
```dart
_speech.listen(
  listenOptions: SpeechListenOptions(
    localeId: 'es-BO',
    listenFor: const Duration(seconds: 30),
    pauseFor: const Duration(seconds: 3),
  ),
)
```

`TtsService.speakAccessible()` uses rate 0.35 (vs 0.45 default) for elderly users.

---

## Maps / Geolocation

Firestore does not support native geospatial queries. The solution:
1. Calculate a bounding box (lat/lng delta for a 10km radius)
2. Query Firestore with `where lat >= minLat && lat <= maxLat` etc.
3. Post-filter with Haversine formula in Dart
4. Sort by distance, return top 10

For production: use GeoFlutterFire or a Cloud Function with Google Maps Places API for accuracy.

---

## Notifications

- **FCM**: `FcmService` initializes FCM, stores token in Firestore, handles foreground/background messages
- **Background handler**: Top-level `firebaseMessagingBackgroundHandler` with `@pragma('vm:entry-point')`
- **Caregiver alerts**: WhatsApp deep link (`https://wa.me/591{phone}?text=`) with SMS fallback via `url_launcher`
- **Scheduled reminders**: Cloud Function runs daily at 8am La Paz time

---

## Environment Variables

Copy `.env.example` to `.env` and fill all values before running. Never commit `.env`.

Required before first run:
1. Run `flutterfire configure` to generate `lib/firebase_options.dart`
2. Update `main.dart` to pass `options: DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp()`

---

## Local Development with Emulators

```bash
# Start all emulators
firebase emulators:start

# Emulator ports:
# Auth:      9099
# Firestore: 8080
# Functions: 5001
# Storage:   9199
# UI:        4000
```

Build and deploy functions:
```bash
cd functions
npm install
npm run build
firebase deploy --only functions
```

---

## Composite Firestore Indexes

Required indexes (defined in `firestore.indexes.json`):

| Collection | Fields |
|---|---|
| appointments | patientId ASC, date ASC |
| appointments | patientId ASC, status ASC, date ASC |
| appointments | healthCenterId ASC, date ASC, time ASC |
| health_centers | municipality ASC, isActive ASC |
| health_centers | lat ASC, lng ASC |
| emergency_events | patientId ASC, createdAt DESC |
| notifications | userId ASC, createdAt DESC |
| audit_logs | userId ASC, timestamp DESC |

---

## Roadmap — Production Considerations

| Item | Recommendation |
|---|---|
| Geospatial queries | Migrate to GeoFlutterFire or Firestore Extensions |
| AI agents | Migrate to Google ADK / Vertex AI Agent Engine (agents are ADK-ready) |
| Gemini endpoint | Switch to Vertex AI for enterprise SLA (`VERTEX_AI_PROJECT_ID` is in .env.example) |
| QR codes | Implement `QrCodeService` using `qr_flutter` + `FirebaseStorageService.uploadQR()` |
| Offline support | Add Firestore `PersistenceSettings` + `connectivity_plus` offline queue |
| Analytics | Connect `logAnalyticsFn` to BigQuery export for usage dashboards |
| Rate limiting | Add Firebase App Check + Cloud Armor on Functions |
| Admin panel | Flutter Web or Firebase Console custom claims for `role: admin` |
