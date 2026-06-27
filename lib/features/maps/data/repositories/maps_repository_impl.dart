import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../../centers/domain/entities/health_center_entity.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/maps_repository.dart';
import '../datasources/maps_datasource.dart';

class MapsRepositoryImpl implements MapsRepository {
  final MapsDataSource _dataSource;
  MapsRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<LocationEntity>> getCurrentLocation() async {
    try {
      final location = await _dataSource.getCurrentLocation();
      return Right(location);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on LocationException catch (e) {
      return Left(LocationFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener la ubicación'));
    }
  }

  @override
  Future<AppResult<LocationEntity>> reverseGeocode(double lat, double lng) async {
    try {
      final location = await _dataSource.reverseGeocode(lat, lng);
      return Right(location);
    } catch (e) {
      return Right(LocationEntity(latitude: lat, longitude: lng));
    }
  }

  @override
  Future<AppResult<RouteEntity>> calculateRoute({
    required LocationEntity origin,
    required LocationEntity destination,
  }) async {
    try {
      final result = await _dataSource.calculateRoute(
        origin: origin,
        destination: destination,
      );
      return Right(RouteEntity(
        origin: origin,
        destination: destination,
        distanceKm: result.distanceKm,
        durationMinutes: result.durationMinutes,
        summary: result.summary,
      ));
    } on LocationException catch (e) {
      return Left(LocationFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al calcular la ruta'));
    }
  }

  @override
  Future<AppResult<List<HealthCenterEntity>>> getNearbyCentersFromMaps({
    required LocationEntity location,
    required String service,
    double radiusMeters = 5000,
  }) async {
    try {
      final centers = await _dataSource.getNearbyCentersFromMaps(
        location: location,
        service: service,
        radiusMeters: radiusMeters,
      );
      return Right(centers);
    } on LocationException catch (e) {
      return Left(LocationFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al buscar centros'));
    }
  }
}
