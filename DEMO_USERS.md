# Usuarios Demo — SUS Bolivia MVP

Credenciales para el hackathon. Login: CI + Fecha de nacimiento (DD/MM/AAAA).

## Modo Público (pantalla normal)

| CI | Nombre | Fecha nacimiento | Celular | Modo sugerido |
|----|--------|-----------------|---------|---------------|
| `12345678` | María Elena Quispe Mamani | `15/03/1990` | 76543210 | Público — flujo estándar |
| `98765432` | Roberto Choque Condori | `20/07/1985` | 77654321 | Público — agenda cita |
| `55667788` | Rosa Ticona Huanca | `05/11/1972` | 78765432 | Público — paciente crónica |
| `33445566` | Alejandro Vargas Mendoza | `18/02/2000` | 79876543 | Público — paciente joven |

## Modo Accesible (pantalla de letras grandes + voz)

| CI | Nombre | Fecha nacimiento | Celular | Modo sugerido |
|----|--------|-----------------|---------|---------------|
| `14426615` | Don Carlos Mamani Flores | `12/05/1948` | 71234567 | Accesible — adulto mayor |

## Cómo hacer login en la demo

1. En la pantalla de bienvenida, seleccionar **"Modo público"** o **"Modo accesible"**
2. Ingresar el **CI** del usuario
3. Ingresar la **fecha de nacimiento** en formato `DD/MM/AAAA`
4. Pulsar **"Verificar"**

> **Tip demo:** En el modo público usar CI `12345678` y fecha `15/03/1990`.  
> En el modo accesible usar CI `14426615` y fecha `12/05/1948`.

## Colecciones Firestore — seed_main.dart (citas, usuarios)

| Colección | Documentos | Descripción |
|-----------|-----------|-------------|
| `users` | 5 | Pacientes demo con CI, nombre, birthDate como Timestamp |
| `health_centers` | 10 | Centros de salud base de La Paz y Cochabamba |
| `specialties` | 10 | Especialidades médicas SUS |
| `doctors` | 5 | Médicos asignados a centros |
| `agendas` | ~30 | Slots disponibles por centro/doctor para los próximos 7 días hábiles |
| `appointments` | dinámico | Citas creadas por los usuarios durante la demo |

## Colecciones Firestore — seed_gis_main.dart (mapa GIS)

| Colección | Documentos | Descripción |
|-----------|-----------|-------------|
| `health_centers` | **117** | Centros reales de Bolivia con coordenadas GPS (merge con colección existente) |
| `medical_services` | 12 | Servicios médicos con keywords para clasificación de voz |

### Distribución geográfica de los 117 centros

| Departamento | Centros | Hospitales 3er Nivel |
|-------------|---------|---------------------|
| La Paz | 30 | Hospital de Clínicas |
| Santa Cruz | 25 | Hospital Japonés, Hospital Oncológico |
| Cochabamba | 20 | Hospital Viedma |
| Oruro | 8 | Hospital San Juan de Dios |
| Potosí | 8 | Hospital Daniel Bracamonte |
| Tarija | 8 | Hospital San Juan de Dios Tarija |
| Chuquisaca | 8 | Hospital Santa Bárbara |
| Beni | 6 | Hospital Germán Busch |
| Pando | 4 | Hospital Roberto Galindo |
| **Total** | **117** | **8 hospitales de referencia** |

## Cómo sembrar la base de datos

### Paso 1 — Datos base (usuarios, citas, especialidades)
```bash
flutter run -t lib/seed_main.dart
```
Tocar **"Sembrar datos en Firestore"**. Ejecutar **una sola vez**.

### Paso 2 — Centros de salud GIS (117 establecimientos)
```bash
flutter run -t lib/seed_gis_main.dart
```
Tocar **"Sembrar centros GIS"**. Ejecutar **una sola vez**.

> Los dos seeders son independientes. seed_gis_main.dart usa `merge: true`
> para no duplicar si se ejecuta más de una vez.

## Módulo Smart Medical GIS — Archivos creados

### Dominio
- `lib/features/medical_map/domain/entities/gis_center_entity.dart` — Entidad con todos los campos GIS
- `lib/features/medical_map/domain/entities/medical_service_entity.dart` — Servicio médico
- `lib/features/medical_map/domain/entities/map_filter_entity.dart` — Estado de filtros del mapa
- `lib/features/medical_map/domain/repositories/medical_map_repository.dart` — Interfaz abstracta

### Datos
- `lib/features/medical_map/data/models/gis_center_model.dart` — Modelo Firestore
- `lib/features/medical_map/data/datasources/medical_map_datasource.dart` — Consultas Firestore
- `lib/features/medical_map/data/repositories/medical_map_repository_impl.dart` — Implementación con Haversine

### Servicios core
- `lib/core/services/location_service.dart` — GPS, permisos, distancia, tiempo estimado
- `lib/core/services/gemini_map_service.dart` — Voz → clasificación de servicio → filtro mapa
- `lib/core/maps/maps_config.dart` — Constantes y documentación de API Keys

### Presentación
- `lib/features/medical_map/presentation/providers/medical_map_provider.dart` — Riverpod state
- `lib/features/medical_map/presentation/screens/medical_map_screen.dart` — Pantalla mapa principal
- `lib/features/medical_map/presentation/screens/accessible_map_screen.dart` — Vista simplificada adulto mayor
- `lib/features/medical_map/presentation/widgets/center_bottom_sheet.dart` — Ficha del centro (bottom sheet)
- `lib/features/medical_map/presentation/widgets/map_filter_bar.dart` — Barra de filtros deslizable
- `lib/features/medical_map/presentation/widgets/emergency_map_overlay.dart` — Overlay modo emergencia

## APIs de Google Maps a habilitar

En https://console.cloud.google.com → APIs & Services → Enable APIs:

| API | Para qué se usa |
|-----|----------------|
| **Maps SDK for Android** | Mapa en Android (obligatorio) |
| **Maps SDK for iOS** | Mapa en iOS (obligatorio) |
| **Maps JavaScript API** | Mapa en Web |
| **Directions API** | Rutas desde ubicación del usuario al centro |
| **Places API (New)** | Autocompletado de dirección, búsqueda de lugares cercanos |
| **Distance Matrix API** | Tiempo y distancia a múltiples centros |
| **Geocoding API** | Dirección ↔ coordenadas |
| **Gemini API** | Clasificación de voz a servicio médico (opcional — hay fallback local) |

## Dónde colocar las API Keys

### Android
En `android/app/src/main/AndroidManifest.xml` (ya está el placeholder):
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_CLAVE_AQUI"/>
```

### iOS
En `ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("TU_CLAVE_AQUI")
```
En `ios/Runner/Info.plist` agregar clave `GMSApiKey`.

### Gemini
En `.env` en la raíz del proyecto:
```
GEMINI_API_KEY=tu_clave_gemini_aqui
```
Luego leer con `flutter_dotenv`: `dotenv.env['GEMINI_API_KEY']`

## Índices Firestore requeridos

Crear en Firebase Console → Firestore → Índices compuestos:

| Colección | Campo 1 | Campo 2 | Campo 3 | Orden |
|-----------|---------|---------|---------|-------|
| `users` | `ci` (ASC) | `birthDate` (ASC) | — | — |
| `appointments` | `patientId` (ASC) | `date` (ASC) | — | — |
| `health_centers` | `active` (ASC) | `emergencyAvailable` (ASC) | — | — |
| `health_centers` | `active` (ASC) | `department` (ASC) | — | — |
| `health_centers` | `active` (ASC) | `municipality` (ASC) | — | — |
| `health_centers` | `active` (ASC) | `healthNetwork` (ASC) | — | — |
| `health_centers` | `active` (ASC) | `services` (array) | — | — |
| `health_centers` | `active` (ASC) | `wheelchairAccessible` (ASC) | — | — |

## Qué falta para funcionar al 100%

| Item | Estado | Acción requerida |
|------|--------|-----------------|
| Google Maps API Key Android | Placeholder | Reemplazar `YOUR_MAPS_API_KEY_HERE` en AndroidManifest.xml |
| Google Maps API Key iOS | No configurado | Agregar en AppDelegate.swift e Info.plist |
| Gemini API Key | Opcional | Agregar `GEMINI_API_KEY` en `.env` |
| Firestore índices | Pendiente | Crear índices compuestos listados arriba |
| Ejecutar seed_gis_main.dart | Pendiente | Sembrar los 117 centros de salud |
| Clustering de marcadores | No implementado | Agregar `google_maps_cluster_manager` |
| Directions en mapa | Parcial | Usar Directions API + dibujar Polyline en el mapa |
| Favoritos y Historial UI | Backend listo | Crear pantalla de lista de favoritos |
| Notificaciones push | No implementado | Usar firebase_messaging para recordatorios |
