import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/health_center_entity.dart';
import '../../domain/repositories/centers_repository.dart';
import '../datasources/centers_remote_datasource.dart';

class CentersRepositoryImpl implements CentersRepository {
  final CentersRemoteDataSource _dataSource;
  CentersRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<List<HealthCenterEntity>>> getNearbyCenters({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    String? serviceFilter,
  }) async {
    try {
      final models = await _dataSource.getNearbyCenters(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        serviceFilter: serviceFilter,
      );
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al buscar centros cercanos'));
    }
  }

  @override
  Future<AppResult<List<HealthCenterEntity>>> searchCenters({
    String? query,
    String? municipality,
    String? service,
    bool? emergencyOnly,
  }) async {
    try {
      final models = await _dataSource.searchCenters(
        query: query,
        municipality: municipality,
        service: service,
        emergencyOnly: emergencyOnly,
      );
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error en la búsqueda de centros'));
    }
  }

  @override
  Future<AppResult<HealthCenterEntity>> getCenterById(String id) async {
    try {
      final model = await _dataSource.getCenterById(id);
      return Right(model);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener el centro'));
    }
  }

  @override
  Future<AppResult<List<String>>> getAvailableServices() async {
    try {
      final services = await _dataSource.getAvailableServices();
      return Right(services);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener servicios'));
    }
  }
}
