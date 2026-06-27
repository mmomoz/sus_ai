import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../centers/domain/entities/health_center_entity.dart';
import '../../domain/entities/location_entity.dart';

abstract class MapsDataSource {
  Future<LocationEntity> getCurrentLocation();
  Future<LocationEntity> reverseGeocode(double lat, double lng);
  Future<RouteResult> calculateRoute({
    required LocationEntity origin,
    required LocationEntity destination,
  });
  Future<List<HealthCenterEntity>> getNearbyCentersFromMaps({
    required LocationEntity location,
    required String service,
    double radiusMeters,
  });
}

class MapsDataSourceImpl implements MapsDataSource {
  final Dio _dio;
  MapsDataSourceImpl(this._dio);

  @override
  Future<LocationEntity> getCurrentLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const PermissionException(message: 'Permiso de ubicación denegado permanentemente');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      return LocationEntity(latitude: pos.latitude, longitude: pos.longitude);
    } on PermissionException {
      rethrow;
    } catch (e) {
      throw LocationException(message: 'No se pudo obtener la ubicación', originalError: e);
    }
  }

  @override
  Future<LocationEntity> reverseGeocode(double lat, double lng) async {
    try {
      final response = await _dio.get(
        '/geocode/json',
        queryParameters: {
          'latlng': '$lat,$lng',
          'key': EnvConfig.googleMapsApiKey,
          'language': 'es',
        },
      );
      final results = response.data['results'] as List?;
      if (results == null || results.isEmpty) {
        return LocationEntity(latitude: lat, longitude: lng);
      }
      final address = results.first['formatted_address'] as String? ?? '';
      return LocationEntity(latitude: lat, longitude: lng, address: address);
    } catch (e) {
      AppLogger.w('Reverse geocode failed', e);
      return LocationEntity(latitude: lat, longitude: lng);
    }
  }

  @override
  Future<RouteResult> calculateRoute({
    required LocationEntity origin,
    required LocationEntity destination,
  }) async {
    try {
      final response = await _dio.get(
        '/directions/json',
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': 'walking',
          'language': 'es',
          'key': EnvConfig.googleMapsApiKey,
        },
      );
      final routes = response.data['routes'] as List?;
      if (routes == null || routes.isEmpty) {
        throw const LocationException(message: 'No se encontró ruta');
      }
      final leg = routes.first['legs'].first;
      final distanceM = leg['distance']['value'] as int;
      final durationS = leg['duration']['value'] as int;
      final summary = routes.first['summary'] as String? ?? '';
      return RouteResult(
        distanceKm: distanceM / 1000,
        durationMinutes: durationS ~/ 60,
        summary: summary,
      );
    } on DioException catch (e) {
      throw LocationException(
        message: 'Error al calcular la ruta: ${e.message}',
        originalError: e,
      );
    }
  }

  @override
  Future<List<HealthCenterEntity>> getNearbyCentersFromMaps({
    required LocationEntity location,
    required String service,
    double radiusMeters = 5000,
  }) async {
    try {
      final response = await _dio.get(
        '/place/nearbysearch/json',
        queryParameters: {
          'location': '${location.latitude},${location.longitude}',
          'radius': radiusMeters.toInt(),
          'keyword': 'centro de salud $service Bolivia',
          'language': 'es',
          'key': EnvConfig.googleMapsApiKey,
        },
      );
      final results = response.data['results'] as List? ?? [];
      return results.map<HealthCenterEntity>((place) {
        final geo = place['geometry']['location'];
        return _HealthCenterFromMaps(
          id: place['place_id'] as String,
          name: place['name'] as String? ?? '',
          latitude: (geo['lat'] as num).toDouble(),
          longitude: (geo['lng'] as num).toDouble(),
          address: place['vicinity'] as String? ?? '',
          isOpen: place['opening_hours']?['open_now'] as bool? ?? true,
          rating: (place['rating'] as num?)?.toDouble(),
        );
      }).toList();
    } on DioException catch (e) {
      throw LocationException(
        message: 'Error al buscar centros en Maps: ${e.message}',
        originalError: e,
      );
    }
  }
}

class RouteResult {
  final double distanceKm;
  final int durationMinutes;
  final String summary;
  const RouteResult({
    required this.distanceKm,
    required this.durationMinutes,
    required this.summary,
  });
}

// Lightweight entity built from Google Maps Places data
class _HealthCenterFromMaps extends HealthCenterEntity {
  _HealthCenterFromMaps({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    required String address,
    required super.isOpen,
    super.rating,
  }) : super(
          municipality: '',
          zone: '',
          services: const [],
          phone: '',
          openingHours: const {},
          emergencyAvailable: false,
          level: 'Desconocido',
          type: 'Centro de salud',
          distanceKm: null,
        );
}
